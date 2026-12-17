import SwiftUI
import AVFoundation
import UIKit

public struct CameraSheetView: View {
    public let onCapturePhoto: (UIImage) -> Void
    public let onFallbackPickLibrary: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @StateObject private var controller = CameraSessionController()

    public init(
        onCapturePhoto: @escaping (UIImage) -> Void,
        onFallbackPickLibrary: (() -> Void)? = nil
    ) {
        self.onCapturePhoto = onCapturePhoto
        self.onFallbackPickLibrary = onFallbackPickLibrary
    }

    public var body: some View {
        ZStack {
            Color.black.opacity(0.95).ignoresSafeArea()

            VStack(spacing: 18) {
                // Top Header
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(AppTheme.accentCyan)
                        Text("Take Portrait Selfie")
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.14))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close camera")
                    .accessibilityHint("Dismisses the camera capture sheet")
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)

                // Viewfinder Container (3:4)
                ZStack {
                    AppTheme.bgPrimary

                    switch controller.state {
                    case .ready:
                        CameraPreviewView(session: controller.session)
                        faceAlignmentOverlay

                    case .requesting:
                        VStack(spacing: 12) {
                            ProgressView()
                                .tint(AppTheme.accentCyan)
                            Text("Starting camera...")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(AppTheme.textSecondary)
                        }

                    case .permissionDenied:
                        permissionDeniedView

                    case .unavailable(let reason):
                        simulatorFallbackView(reason: reason)
                    }
                }
                .aspectRatio(0.75, contentMode: .fit)
                .frame(maxWidth: 420)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(AppTheme.accentCyan.opacity(0.35), lineWidth: 2)
                )
                .padding(.horizontal, 16)

                // Bottom Controls
                HStack {
                    Button {
                        controller.toggleCamera()
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath.camera")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 48, height: 48)
                            .background(Color.white.opacity(0.14))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!controller.canCapture)
                    .opacity(controller.canCapture ? 1.0 : 0.4)
                    .accessibilityLabel("Switch camera")
                    .accessibilityHint("Toggles between front and back camera")

                    Spacer()

                    // Shutter Button
                    Button {
                        controller.capturePhoto { captured in
                            if let captured {
                                onCapturePhoto(captured)
                                dismiss()
                            }
                        }
                    } label: {
                        ZStack {
                            Circle()
                                .fill(AppTheme.cyanBlueGradient)
                                .frame(width: 72, height: 72)
                                .overlay(Circle().stroke(Color.white, lineWidth: 4))
                                .shadow(color: AppTheme.accentCyan.opacity(0.6), radius: 14, x: 0, y: 0)

                            Circle()
                                .fill(Color.white)
                                .frame(width: 52, height: 52)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(!controller.canCapture || controller.isCapturing)
                    .opacity(controller.canCapture ? 1.0 : 0.4)
                    .accessibilityLabel("Take photo")
                    .accessibilityHint("Captures a portrait photo for cartoonification")

                    Spacer()

                    Color.clear
                        .frame(width: 48, height: 48)
                }
                .frame(maxWidth: 360)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            controller.start()
        }
        .onDisappear {
            controller.stop()
        }
    }

    private var faceAlignmentOverlay: some View {
        GeometryReader { geo in
            let w = geo.size.width * 0.68
            let h = geo.size.height * 0.62
            ZStack {
                Ellipse()
                    .stroke(AppTheme.accentCyan.opacity(0.75), style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                    .frame(width: w, height: h)

                Text("ALIGN FACE HERE")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundColor(AppTheme.bgPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(AppTheme.accentCyan.opacity(0.92))
                    .clipShape(Capsule())
                    .offset(y: -h / 2.0 - 14)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .allowsHitTesting(false)
    }

    private var permissionDeniedView: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 36))
                .foregroundColor(Color(hex: 0xFF4E50))
            Text("Camera Access Required")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
            Text("Please allow Camera access in iOS Settings to capture selfies offline.")
                .font(.system(size: 12))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                Button("Open Settings") {
                    UIApplication.shared.open(settingsURL)
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(AppTheme.bgPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(AppTheme.cyanBlueGradient)
                .clipShape(Capsule())
            }
        }
        .padding(20)
    }

    @ViewBuilder
    private func simulatorFallbackView(reason: String) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 40))
                .foregroundColor(AppTheme.accentCyan)

            Text("Camera Unavailable")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)

            Text(reason)
                .font(.system(size: 12))
                .foregroundColor(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)

            if let onFallbackPickLibrary {
                Button {
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        onFallbackPickLibrary()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "photo.on.rectangle")
                        Text("Pick from Photo Library")
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppTheme.bgPrimary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(AppTheme.cyanBlueGradient)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            if let sample = SamplePortraits.all.first,
               let sampleImg = ImageUtils.loadSampleImage(fileName: sample.imageFileName) {
                Button {
                    onCapturePhoto(sampleImg)
                    dismiss()
                } label: {
                    Text("Use Demo Selfie")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(AppTheme.bgTertiary)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(AppTheme.borderGlassBright, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
    }
}

// MARK: - AVFoundation Session Controller

private final class CameraSessionController: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    enum CameraState: Equatable {
        case requesting
        case ready
        case permissionDenied
        case unavailable(String)
    }

    @Published var state: CameraState = .requesting
    @Published var isCapturing: Bool = false

    let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "com.cartoonify.camera.session")
    private let photoOutput = AVCapturePhotoOutput()
    private var currentPosition: AVCaptureDevice.Position = .front
    private var captureCompletion: ((UIImage?) -> Void)?
    private var isConfigured: Bool = false

    var canCapture: Bool {
        state == .ready
    }

    func start() {
        #if targetEnvironment(simulator)
        DispatchQueue.main.async {
            self.state = .unavailable("iOS Simulator does not have hardware camera access. Pick a photo from your library or use a demo portrait.")
        }
        return
        #else
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            configureAndRun(position: currentPosition)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                guard let self else { return }
                if granted {
                    self.configureAndRun(position: self.currentPosition)
                } else {
                    DispatchQueue.main.async {
                        self.state = .permissionDenied
                    }
                }
            }
        case .denied, .restricted:
            DispatchQueue.main.async {
                self.state = .permissionDenied
            }
        @unknown default:
            DispatchQueue.main.async {
                self.state = .unavailable("Camera permission status unknown.")
            }
        }
        #endif
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }

    func toggleCamera() {
        currentPosition = (currentPosition == .front) ? .back : .front
        configureAndRun(position: currentPosition)
    }

    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        guard state == .ready, !isCapturing else {
            completion(nil)
            return
        }
        isCapturing = true
        captureCompletion = completion

        let settings = AVCapturePhotoSettings()
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    private func configureAndRun(position: AVCaptureDevice.Position) {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position)
                    ?? AVCaptureDevice.default(for: .video) else {
                DispatchQueue.main.async {
                    self.state = .unavailable("No camera device found on this device.")
                }
                return
            }

            do {
                self.session.beginConfiguration()
                self.session.sessionPreset = .photo

                for input in self.session.inputs {
                    self.session.removeInput(input)
                }
                let input = try AVCaptureDeviceInput(device: device)
                if self.session.canAddInput(input) {
                    self.session.addInput(input)
                }

                if !self.isConfigured, self.session.canAddOutput(self.photoOutput) {
                    self.session.addOutput(self.photoOutput)
                    self.isConfigured = true
                }
                self.session.commitConfiguration()

                if !self.session.isRunning {
                    self.session.startRunning()
                }
                DispatchQueue.main.async {
                    self.state = .ready
                }
            } catch {
                self.session.commitConfiguration()
                DispatchQueue.main.async {
                    self.state = .unavailable("Could not configure camera: \(error.localizedDescription)")
                }
            }
        }
    }

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        let handler = captureCompletion
        captureCompletion = nil

        guard error == nil,
              let data = photo.fileDataRepresentation(),
              let rawImage = UIImage(data: data) else {
            DispatchQueue.main.async {
                self.isCapturing = false
                handler?(nil)
            }
            return
        }

        let upright = rawImage.normalizedOrientation()
        let finalImage = (currentPosition == .front) ? mirrorHorizontally(upright) : upright

        DispatchQueue.main.async {
            self.isCapturing = false
            handler?(finalImage)
        }
    }

    private func mirrorHorizontally(_ image: UIImage) -> UIImage {
        autoreleasepool {
            let size = image.size
            let format = UIGraphicsImageRendererFormat.default()
            format.scale = 1.0
            let renderer = UIGraphicsImageRenderer(size: size, format: format)
            return renderer.image { ctx in
                ctx.cgContext.translateBy(x: size.width, y: 0)
                ctx.cgContext.scaleBy(x: -1, y: 1)
                image.draw(in: CGRect(origin: .zero, size: size))
            }
        }
    }
}

// MARK: - AVCaptureVideoPreviewLayer UIViewRepresentable

private struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewContainerView {
        let view = PreviewContainerView()
        view.previewLayer?.session = session
        view.previewLayer?.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewContainerView, context: Context) {
        uiView.previewLayer?.session = session
    }

    final class PreviewContainerView: UIView {
        override class var layerClass: AnyClass {
            AVCaptureVideoPreviewLayer.self
        }

        var previewLayer: AVCaptureVideoPreviewLayer? {
            layer as? AVCaptureVideoPreviewLayer
        }
    }
}
