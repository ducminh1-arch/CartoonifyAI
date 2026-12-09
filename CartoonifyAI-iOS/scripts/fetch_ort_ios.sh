#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
VENDOR_DIR="$ROOT_DIR/Vendor"

ORT_VERSION="1.20.0"
NUPKG_URL="https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/${ORT_VERSION}/microsoft.ml.onnxruntime.${ORT_VERSION}.nupkg"
TARBALL_URL="https://github.com/microsoft/onnxruntime/archive/refs/tags/v${ORT_VERSION}.tar.gz"

ORT_C_DIR="$VENDOR_DIR/onnxruntime-c"
ORT_OBJC_DIR="$VENDOR_DIR/onnxruntime-objc"

mkdir -p "$VENDOR_DIR"

if [ ! -f "$ORT_C_DIR/onnxruntime-c.podspec" ] || [ ! -d "$ORT_C_DIR/onnxruntime.xcframework" ] || [ ! -d "$ORT_C_DIR/Headers" ]; then
  echo "==> Downloading microsoft.ml.onnxruntime ${ORT_VERSION} from NuGet..."
  rm -rf "$ORT_C_DIR"
  mkdir -p "$ORT_C_DIR/Headers"
  TMP_NUPKG="$VENDOR_DIR/ort.nupkg.zip"
  curl -fL --retry 3 "$NUPKG_URL" -o "$TMP_NUPKG"
  unzip -q -o "$TMP_NUPKG" "runtimes/ios/native/onnxruntime.xcframework.zip" -d "$ORT_C_DIR"
  unzip -q -o "$ORT_C_DIR/runtimes/ios/native/onnxruntime.xcframework.zip" -d "$ORT_C_DIR"
  rm -rf "$ORT_C_DIR/runtimes" "$TMP_NUPKG"

  if [ ! -d "$ORT_C_DIR/onnxruntime.xcframework" ]; then
    echo "ERROR: onnxruntime.xcframework not found after extraction"
    find "$ORT_C_DIR" -maxdepth 3
    exit 1
  fi

  find "$ORT_C_DIR/onnxruntime.xcframework" -path "*/onnxruntime.framework/Headers/*.h" -exec cp -f {} "$ORT_C_DIR/Headers/" \;
  echo "==> Copied headers to $ORT_C_DIR/Headers: $(ls "$ORT_C_DIR/Headers" | wc -l) files"

  cat > "$ORT_C_DIR/onnxruntime-c.podspec" <<'EOF'
Pod::Spec.new do |s|
  s.name                  = 'onnxruntime-c'
  s.version               = '1.20.0'
  s.summary               = 'ONNX Runtime C/C++ iOS XCFramework (from NuGet)'
  s.homepage              = 'https://onnxruntime.ai'
  s.license               = { :type => 'MIT' }
  s.author                = { 'Microsoft' => 'onnxruntime@microsoft.com' }
  s.source                = { :http => 'https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/1.20.0/microsoft.ml.onnxruntime.1.20.0.nupkg' }
  s.platform              = :ios, '15.0'
  s.ios.deployment_target = '15.0'
  s.vendored_frameworks   = 'onnxruntime.xcframework'
  s.libraries             = 'c++'
end
EOF
  echo "==> Ready: $ORT_C_DIR/onnxruntime.xcframework"
else
  echo "==> Using cached $ORT_C_DIR"
fi

if [ ! -f "$ORT_OBJC_DIR/onnxruntime-objc.podspec" ] || [ ! -d "$ORT_OBJC_DIR/objectivec" ]; then
  echo "==> Downloading onnxruntime ${ORT_VERSION} Objective-C sources from GitHub..."
  rm -rf "$ORT_OBJC_DIR"
  mkdir -p "$ORT_OBJC_DIR"
  TMP_TAR="$VENDOR_DIR/ort-src.tar.gz"
  curl -fL --retry 3 "$TARBALL_URL" -o "$TMP_TAR"
  tar -xzf "$TMP_TAR" -C "$ORT_OBJC_DIR" --strip-components=1 "onnxruntime-${ORT_VERSION}/objectivec"
  rm -f "$TMP_TAR"

  cat > "$ORT_OBJC_DIR/onnxruntime-objc.podspec" <<'EOF'
Pod::Spec.new do |s|
  s.name                  = 'onnxruntime-objc'
  s.version               = '1.20.0'
  s.summary               = 'ONNX Runtime Objective-C iOS API'
  s.homepage              = 'https://onnxruntime.ai'
  s.license               = { :type => 'MIT' }
  s.author                = { 'Microsoft' => 'onnxruntime@microsoft.com' }
  s.source                = { :http => 'https://github.com/microsoft/onnxruntime/archive/refs/tags/v1.20.0.tar.gz' }
  s.platform              = :ios, '15.0'
  s.ios.deployment_target = '15.0'
  s.module_name           = 'onnxruntime_objc'
  s.static_framework      = true
  s.requires_arc          = true
  s.dependency            'onnxruntime-c', '1.20.0'
  s.source_files          = 'objectivec/*.{h,m,mm}', 'objectivec/include/*.h'
  s.public_header_files   = 'objectivec/include/*.h'
  s.exclude_files         = 'objectivec/*training*', 'objectivec/*checkpoint*'
  s.libraries             = 'c++'
  s.pod_target_xcconfig   = {
    'CLANG_CXX_LANGUAGE_STANDARD' => 'c++17',
    'CLANG_CXX_LIBRARY' => 'libc++',
    'GCC_PREPROCESSOR_DEFINITIONS' => '$(inherited) ORT_OBJC_BUILD_AS_POD=1',
    'HEADER_SEARCH_PATHS' => '"$(PODS_TARGET_SRCROOT)/objectivec" "$(PODS_TARGET_SRCROOT)/objectivec/include" "$(PODS_TARGET_SRCROOT)/../onnxruntime-c/Headers"'
  }
end
EOF
  echo "==> Ready: $ORT_OBJC_DIR/objectivec"
else
  echo "==> Using cached $ORT_OBJC_DIR"
fi
