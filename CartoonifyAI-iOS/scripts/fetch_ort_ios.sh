#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
VENDOR_DIR="$ROOT_DIR/Vendor"

ORT_VERSION="1.20.0"
ORT_C_URL="https://github.com/microsoft/onnxruntime/releases/download/v${ORT_VERSION}/pod-archive-onnxruntime-c-${ORT_VERSION}.zip"
ORT_OBJC_URL="https://github.com/microsoft/onnxruntime/releases/download/v${ORT_VERSION}/pod-archive-onnxruntime-objc-${ORT_VERSION}.zip"

ORT_C_DIR="$VENDOR_DIR/onnxruntime-c"
ORT_OBJC_DIR="$VENDOR_DIR/onnxruntime-objc"

mkdir -p "$VENDOR_DIR"

if [ ! -f "$ORT_C_DIR/onnxruntime-c.podspec" ]; then
  echo "==> Downloading onnxruntime-c ${ORT_VERSION}..."
  rm -rf "$ORT_C_DIR"
  mkdir -p "$ORT_C_DIR"
  TMP_C="$VENDOR_DIR/ort-c.zip"
  curl -fL --retry 3 "$ORT_C_URL" -o "$TMP_C"
  unzip -q "$TMP_C" -d "$ORT_C_DIR"
  rm -f "$TMP_C"

  XCFW_PATH="$(cd "$ORT_C_DIR" && find . -name "onnxruntime.xcframework" -type d | head -n 1 | sed 's|^\./||')"
  if [ -z "$XCFW_PATH" ]; then
    echo "ERROR: onnxruntime.xcframework not found in $ORT_C_DIR"
    find "$ORT_C_DIR" -maxdepth 4
    exit 1
  fi

  cat > "$ORT_C_DIR/onnxruntime-c.podspec" <<EOF
Pod::Spec.new do |s|
  s.name             = 'onnxruntime-c'
  s.version          = '${ORT_VERSION}'
  s.summary          = 'ONNX Runtime C/C++ iOS XCFramework (vendored from GitHub Releases)'
  s.homepage         = 'https://onnxruntime.ai'
  s.license          = { :type => 'MIT' }
  s.author           = { 'Microsoft' => 'onnxruntime@microsoft.com' }
  s.source           = { :http => '${ORT_C_URL}' }
  s.platform         = :ios, '15.0'
  s.ios.deployment_target = '15.0'
  s.vendored_frameworks = '${XCFW_PATH}'
  s.libraries        = 'c++'
end
EOF
  echo "==> Ready: $ORT_C_DIR ($XCFW_PATH)"
else
  echo "==> Using cached $ORT_C_DIR"
fi

if [ ! -f "$ORT_OBJC_DIR/onnxruntime-objc.podspec" ]; then
  echo "==> Downloading onnxruntime-objc ${ORT_VERSION}..."
  rm -rf "$ORT_OBJC_DIR"
  mkdir -p "$ORT_OBJC_DIR"
  TMP_OBJC="$VENDOR_DIR/ort-objc.zip"
  curl -fL --retry 3 "$ORT_OBJC_URL" -o "$TMP_OBJC"
  unzip -q "$TMP_OBJC" -d "$ORT_OBJC_DIR"
  rm -f "$TMP_OBJC"

  echo "==> Extracted onnxruntime-objc structure:"
  find "$ORT_OBJC_DIR" -maxdepth 4

  # Locate public headers (ort_env.h / onnxruntime.h)
  HEADER_SAMPLE="$(cd "$ORT_OBJC_DIR" && find . \( -name "ort_env.h" -o -name "onnxruntime.h" \) | head -n 1 | sed 's|^\./||')"
  if [ -z "$HEADER_SAMPLE" ]; then
    HEADER_DIR="."
  else
    HEADER_DIR="$(dirname "$HEADER_SAMPLE")"
  fi

  # Remove any test files if present in archive
  find "$ORT_OBJC_DIR" -type d -name "test" -exec rm -rf {} + 2>/dev/null || true

  if [ "$HEADER_DIR" = "." ]; then
    PUBLIC_HEADERS="*.h"
    SOURCE_GLOB="**/*.{h,m,mm}"
  else
    PUBLIC_HEADERS="${HEADER_DIR}/*.h"
    SOURCE_GLOB="**/*.{h,m,mm}"
  fi

  cat > "$ORT_OBJC_DIR/onnxruntime-objc.podspec" <<EOF
Pod::Spec.new do |s|
  s.name                = 'onnxruntime-objc'
  s.version             = '${ORT_VERSION}'
  s.summary             = 'ONNX Runtime Objective-C iOS API (vendored from GitHub Releases)'
  s.homepage            = 'https://onnxruntime.ai'
  s.license             = { :type => 'MIT' }
  s.author              = { 'Microsoft' => 'onnxruntime@microsoft.com' }
  s.source              = { :http => '${ORT_OBJC_URL}' }
  s.platform            = :ios, '15.0'
  s.ios.deployment_target = '15.0'
  s.module_name         = 'onnxruntime_objc'
  s.requires_arc        = true
  s.source_files        = '${SOURCE_GLOB}'
  s.public_header_files = '${PUBLIC_HEADERS}'
  s.dependency          'onnxruntime-c', '${ORT_VERSION}'
  s.pod_target_xcconfig = {
    'CLANG_CXX_LANGUAGE_STANDARD' => 'c++17',
    'CLANG_CXX_LIBRARY' => 'libc++',
    'HEADER_SEARCH_PATHS' => '"\${PODS_TARGET_SRCROOT}" "\${PODS_TARGET_SRCROOT}/${HEADER_DIR}"'
  }
end
EOF
  echo "==> Ready: $ORT_OBJC_DIR (public_header_files=${PUBLIC_HEADERS})"
else
  echo "==> Using cached $ORT_OBJC_DIR"
fi

