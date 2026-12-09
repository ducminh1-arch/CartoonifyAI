import SwiftUI
import CartoonifyCore

@main
struct CartoonifyApp: App {
    @State private var selectedTab: Int = 0

    var body: some Scene {
        WindowGroup {
            VStack(spacing: 0) {
                Picker("Phase View", selection: $selectedTab) {
                    Text("Pipeline Test").tag(0)
                    Text("BG & Overlays").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(red: 0.07, green: 0.08, blue: 0.15))

                if selectedTab == 0 {
                    Phase2TestView()
                } else {
                    Phase3RenderDebugView()
                }
            }
            .background(Color(red: 0.04, green: 0.05, blue: 0.08).ignoresSafeArea())
            .preferredColorScheme(.dark)
        }
    }
}

private struct Phase2TestView: View {
    @State private var onnxEngine = OnnxEngine()
    @State private var originalImage: UIImage? = ImageUtils.loadSampleImage(fileName: "girl_selfie.jpg")
    @State private var selectedStyle: CartoonStyle?
    @State private var selectedBgId: String = "none"
    @State private var useCoreML: Bool = false
    @State private var isProcessing: Bool = false
    @State private var progressMessage: String = ""
    @State private var progressPercent: Int = 0
    @State private var result: CartoonifyResult?
    @State private var errorMessage: String?
    @State private var showPicker: Bool = false

    private let sampleFiles = [
        "girl_selfie.jpg",
        "man_suit.jpg",
        "woman_croissant.jpg",
        "couple.jpg",
        "girl_bench_real.jpg"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Cartoonify AI — iOS Phase 2 Pipeline")
                    .font(.headline)
                    .foregroundColor(.white)

                HStack {
                    Button("Pick Photo") {
                        showPicker = true
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color(red: 0, green: 0.95, blue: 1.0))
                    .foregroundColor(.black)
                    .cornerRadius(10)

                    Toggle("Core ML", isOn: $useCoreML)
                        .labelsHidden()
                    Text("Core ML")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(sampleFiles, id: \.self) { file in
                            Button(file.replacingOccurrences(of: ".jpg", with: "")) {
                                if let img = ImageUtils.loadSampleImage(fileName: file) {
                                    originalImage = img
                                    result = nil
                                    if let style = selectedStyle {
                                        runStyle(style, on: img)
                                    }
                                }
                            }
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color(red: 0.11, green: 0.13, blue: 0.22))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                    }
                }

                Text("Select Style (11):")
                    .font(.caption)
                    .foregroundColor(.gray)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Styles.all) { style in
                            let isSelected = selectedStyle?.id == style.id
                            Button {
                                if let img = originalImage {
                                    runStyle(style, on: img)
                                }
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(style.name)
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                    Text(style.aiModel.fileName ?? "Classic Filter")
                                        .font(.caption2)
                                        .foregroundColor(Color(red: 0, green: 0.95, blue: 1.0))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(Color(red: 0.07, green: 0.08, blue: 0.15))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(isSelected ? Color(red: 0, green: 0.95, blue: 1.0) : Color.white.opacity(0.15), lineWidth: isSelected ? 2 : 1)
                                )
                                .cornerRadius(10)
                            }
                        }
                    }
                }

                Text("Background Template:")
                    .font(.caption)
                    .foregroundColor(.gray)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(BackgroundTemplates.all) { bg in
                            let active = selectedBgId == bg.id
                            Button(bg.name) {
                                selectedBgId = bg.id
                                if let style = selectedStyle, let img = originalImage {
                                    runStyle(style, on: img)
                                }
                            }
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color(red: 0.11, green: 0.13, blue: 0.22))
                            .foregroundColor(active ? Color(red: 0, green: 0.95, blue: 1.0) : .white)
                            .cornerRadius(8)
                        }
                    }
                }

                if isProcessing {
                    ProgressView(value: Double(progressPercent), total: 100.0)
                        .tint(Color(red: 0, green: 0.95, blue: 1.0))
                    Text("\(progressMessage) (\(progressPercent)%)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                if let err = errorMessage {
                    Text(err)
                        .font(.caption)
                        .foregroundColor(.red)
                }

                if let res = result {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Time: \(res.processingTimeMs) ms | Size: \(Int(res.resultImage.size.width))×\(Int(res.resultImage.size.height))")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 0.02, green: 0.84, blue: 0.63))
                        Text("Model: \(res.modelUsed)")
                            .font(.caption2)
                            .foregroundColor(.white)
                        Text("Delegate: \(res.delegateUsed)")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        Text("Face: \(res.diagnostics.detected ? "Yes" : "No") | Tilt: \(res.diagnostics.angleDeg)° | \(res.diagnostics.detectorName)")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 0.07, green: 0.08, blue: 0.15))
                    .cornerRadius(10)
                }

                HStack(spacing: 8) {
                    imageBox(image: originalImage, placeholder: "Original")
                    imageBox(image: result?.resultImage, placeholder: "Tap a style")
                }
            }
            .padding(16)
        }
        .background(Color(red: 0.04, green: 0.05, blue: 0.08).ignoresSafeArea())
        .sheet(isPresented: $showPicker) {
            PhotoPicker { picked in
                originalImage = picked
                result = nil
                if let style = selectedStyle {
                    runStyle(style, on: picked)
                }
            }
        }
    }

    @ViewBuilder
    private func imageBox(image: UIImage?, placeholder: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(red: 0.11, green: 0.13, blue: 0.22))
            if let img = image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .clipped()
            } else {
                Text(placeholder)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(0.8, contentMode: .fit)
        .cornerRadius(12)
    }

    private func runStyle(_ style: CartoonStyle, on image: UIImage) {
        selectedStyle = style
        isProcessing = true
        errorMessage = nil
        progressMessage = "Starting..."
        progressPercent = 5

        let tuning = TuningParams().applyingStyle(style)
        let options = CartoonifyOptions(
            styleId: style.id,
            warpFactor: tuning.warpFactor,
            chinTaper: tuning.chinTaper,
            eyeMagnify: tuning.eyeMagnify,
            enableFaceAlign: tuning.enableFaceAlign,
            backgroundTemplate: selectedBgId,
            lineStrength: tuning.lineStrength,
            saturation: tuning.saturation,
            brightness: tuning.brightness,
            maxDimension: 1080,
            useCoreML: useCoreML
        )

        let engine = onnxEngine
        DispatchQueue.global(qos: .userInitiated).async {
            let processor = CartoonProcessor(onnxEngine: engine)
            do {
                let res = try processor.processCartoonify(sourceImage: image, options: options) { msg, pct in
                    DispatchQueue.main.async {
                        progressMessage = msg
                        progressPercent = pct
                    }
                }
                DispatchQueue.main.async {
                    result = res
                    isProcessing = false
                }
            } catch {
                DispatchQueue.main.async {
                    errorMessage = "Failed to process image: \(error.localizedDescription)"
                    isProcessing = false
                }
            }
        }
    }
}
