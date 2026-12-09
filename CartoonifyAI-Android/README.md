# Cartoonify AI — Native Android (Kotlin + Jetpack Compose + ONNX Runtime Mobile)

100% offline photo-to-cartoon Android app (`com.cartoonify.ai`, `minSdk 24`, `compileSdk/targetSdk 36`, `versionName 1.0`). No WebView, no Capacitor, no JavaScript, and no network permissions.

## Architecture

- `com.cartoonify.core` — Pure Kotlin image processing on raw RGBA `ByteArray` (no `android.*` imports): 11 styles (`Styles`), `TuningParams`, `ColorBoost`, `Kuwahara`, `InkEdges`, `ColorGrading`, `StyleFilter`, `CaricatureWarp`, `Landmarks` (rules, alignment transform, YCbCr heuristic fallback), and `TensorIO` (NHWC/NCHW pre/post-processing).
- `com.cartoonify.inference` — `OnnxInferenceEngine` (lazy per-model `OrtSession` cache, 4-thread CPU XNNPACK + optional NNAPI fallback, aspect-preserving 8-multiple input size with 512×512 retry), `ImageUtils` (EXIF-aware downsampled decoding, RGBA conversion), and `CartoonProcessor` (7-step pipeline).
- `com.cartoonify.face` — `FaceDetectorEngine` using bundled ML Kit Face Detection (largest face, landmarks, eye-order normalization, heuristic fallback) and `alignAndCropFace`.
- `com.cartoonify.draw` — `BackgroundRenderer` (7 procedural backgrounds + cutout compositing) and `OverlayRenderer` (10 style overlays).
- `com.cartoonify.camera` — `CameraSheet` (CameraX preview + capture, front default, flip, horizontal mirroring for front selfies, permission/settings fallback).
- `com.cartoonify.data` — `SamplePortraits`, `CreationsRepository` (private JPEG files + `index.json`), `SettingsStore` (persisted export resolution), and `MediaHelper` (`MediaStore` + `FileProvider` share).
- `com.cartoonify.ui` — Jetpack Compose UI (`Header`, `BottomNav`, `ExploreScreen`, `StudioScreen`, `CreationsScreen`, `SettingsScreen`, `SplitSlider`, `StyleSelector`, `BackgroundSelector`, `TuningPanel`, `ConfettiOverlay`, `ProModal`).

## Build, Run & Test

```powershell
# Run core golden unit tests
.\gradlew.bat testDebugUnitTest

# Build & install debug APK on a connected phone
.\gradlew.bat assembleDebug
.\gradlew.bat installDebug

# Build R8-minified release APK and ABI-split AAB
.\gradlew.bat assembleRelease bundleRelease
```

### Release Signing

Release signing reads credentials from `local.properties` or environment variables (never commit a keystore):

- `signing.storeFile` / `KEYSTORE_FILE`
- `signing.storePassword` / `KEYSTORE_PASSWORD`
- `signing.keyAlias` / `KEY_ALIAS`
- `signing.keyPassword` / `KEY_PASSWORD`

If none are provided, `release` falls back to the debug signing config for local verification.

## A13 Definition of Done Checklist

- [x] All 11 styles and 8 backgrounds implemented on gallery photos, camera selfies, and bundled samples.
- [x] Split slider (`Split` / `Cartoon` / `PiP`), tuning panel (300 ms debounce), diagnostics, landmark visualiser, Save (`MediaStore` + Creations), Share (`FileProvider`), confetti, and toasts.
- [x] Explore, Creations (persistent files + JSON index), Settings (persisted resolution wired to `maxDimension`), and static PRO modal.
- [x] 100% offline; no WebView/Capacitor/JS; merged manifest verified with zero `INTERNET` and zero storage permissions.
- [x] Core golden unit tests (`CoreGoldenTest`) pass; R8 release APK and ABI-split AAB build from a clean checkout.
- [ ] Manual on-device visual parity & performance check across all 11 styles × 8 backgrounds on a physical phone.

