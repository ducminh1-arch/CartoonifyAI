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

# 4. Build for iOS Simulator
xcodebuild -workspace Cartoonify.xcworkspace -scheme Cartoonify -destination 'generic/platform=iOS Simulator' build CODE_SIGNING_ALLOWED=NO
```

