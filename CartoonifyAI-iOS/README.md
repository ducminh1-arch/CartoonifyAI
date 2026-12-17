# Cartoonify AI — Native iOS (Swift + SwiftUI + ONNX Runtime + Vision)

100% offline photo-to-cartoon iOS app (`com.cartoonify.ai`, iOS 15.0+).

## Setup & Build (macOS)

Because `download.onnxruntime.ai` is decommissioned, ONNX Runtime iOS archives (`1.20.0`) are fetched from official GitHub Releases into `Vendor/` before running `pod install`:

```bash
# 1. Run pure-Swift core golden tests
cd Packages/CartoonifyCore && swift test && cd ../..

# 2. Fetch ONNX Runtime iOS archives into Vendor/
bash scripts/fetch_ort_ios.sh

# 3. Generate Xcode project and install CocoaPods
xcodegen generate
pod install

# 4. Build for iOS Simulator (matches CI)
xcodebuild -workspace Cartoonify.xcworkspace \
  -scheme Cartoonify \
  -destination 'generic/platform=iOS Simulator' \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=YES \
  build CODE_SIGNING_ALLOWED=NO

# 5. Run iOS app unit tests on Simulator
xcodebuild -workspace Cartoonify.xcworkspace \
  -scheme Cartoonify \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test CODE_SIGNING_ALLOWED=NO
```

## Running on Simulator & Physical Device

- **iOS Simulator:** Open `Cartoonify.xcworkspace` in Xcode, pick an iOS 15.0+ Simulator, and press `Cmd+R`. Camera capture automatically falls back to a simulator-safe picker for Photo Library or demo portraits.
- **Physical iPhone / iPad:** Select your Development Team under `Signing & Capabilities` in Xcode (bundle ID `com.cartoonify.ai`), connect your device, and run on `Cartoonify` scheme to test `AVFoundation` live camera capture, Core ML acceleration, and `PHPhotoLibrary` saving.

## Architecture Overview

- `Packages/CartoonifyCore`: Pure-Swift deterministic image-processing core (`Kuwahara`, `InkEdges`, `CaricatureWarp`, `ColorBoost`, `ColorGrading`, `StyleFilter`, `TensorIO`, `Landmarks`, `Styles`, `TuningParams`).
- `Cartoonify/Face & Inference`: `VisionFaceDetector` (Apple Vision + YCbCr fallback), `OnnxEngine` (ONNX Runtime Mobile + Core ML EP), `CartoonProcessor`, `ImageUtils`.
- `Cartoonify/Rendering`: CoreGraphics `BackgroundRenderer` (8 templates) and `OverlayRenderer` (11 style overlays).
- `Cartoonify/Data & ViewModels`: `CreationsStore`, `SettingsStore`, `PhotoLibraryService`, `SamplePortraits`, and `StudioViewModel` (300 ms debounced rendering + generation-guarded cancellation).
- `Cartoonify/UI`: `AppShellView`, `StudioView`, `ExploreView`, `CreationsView`, `SettingsView`, `SplitSliderView`, `CameraSheetView`, `ProModalView`, `LaunchScreenView`.

## Release Checklist

- [ ] Verify `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` in `project.yml`.
- [ ] Confirm `ITSAppUsesNonExemptEncryption = false`, `NSCameraUsageDescription`, `NSPhotoLibraryAddUsageDescription`, and `NSPhotoLibraryUsageDescription` in `Cartoonify/Info.plist`.
- [ ] Verify `Assets.xcassets/AppIcon.appiconset/AppIcon-512@2x.png` is `1024x1024` RGB without alpha.
- [ ] Run `cd Packages/CartoonifyCore && swift test` and `CartoonifyTests` before archiving.
- [ ] Verify `Explore`, `Studio` (Split/Cartoon/PiP + Camera + Tuning), `Creations`, and `Settings` in VoiceOver and on SE + Dynamic Island screen sizes.
