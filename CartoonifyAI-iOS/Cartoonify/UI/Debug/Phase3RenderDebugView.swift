import SwiftUI
import CartoonifyCore

public struct Phase3RenderDebugView: View {
    @State private var sampleImage: UIImage?
    @State private var overlayPosterBadge: Bool = true
    @State private var overlayActionBox: Bool = true
    @State private var bgPreviews: [(id: String, name: String, image: UIImage)] = []
    @State private var overlayPreviews: [(id: String, name: String, image: UIImage)] = []

    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Phase 3 — Backgrounds & Overlays Debug")
                    .font(.headline)
                    .foregroundColor(.white)

                Toggle("Poster Badge (game_poster)", isOn: $overlayPosterBadge)
                    .font(.caption)
                    .foregroundColor(.gray)
                Toggle("Action Box (action_figure)", isOn: $overlayActionBox)
                    .font(.caption)
                    .foregroundColor(.gray)

                Text("Backgrounds (8):")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0, green: 0.95, blue: 1.0))

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(bgPreviews, id: \.id) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Image(uiImage: item.image)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .aspectRatio(0.8, contentMode: .fit)
                                .clipped()
                                .cornerRadius(10)
                            Text("\(item.name) (\(item.id))")
                                .font(.caption2)
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                    }
                }

                Text("Style Overlays (11):")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0, green: 0.95, blue: 1.0))

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(overlayPreviews, id: \.id) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Image(uiImage: item.image)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .aspectRatio(0.8, contentMode: .fit)
                                .clipped()
                                .cornerRadius(10)
                            Text("\(item.name) (\(item.id))")
                                .font(.caption2)
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color(red: 0.04, green: 0.05, blue: 0.08).ignoresSafeArea())
        .onAppear {
            if sampleImage == nil {
                if let raw = ImageUtils.loadSampleImage(fileName: "girl_selfie_anime.jpg") {
                    sampleImage = ImageUtils.scaleToMaxDimension(raw, maxDimension: 512)
                }
            }
            regenerate()
        }
        .onChange(of: overlayPosterBadge) { _ in
            regenerate()
        }
        .onChange(of: overlayActionBox) { _ in
            regenerate()
        }
    }

    private func regenerate() {
        guard let base = sampleImage else { return }
        let poster = overlayPosterBadge
        let action = overlayActionBox

        DispatchQueue.global(qos: .userInitiated).async {
            let bgs = BackgroundTemplates.all.map { tpl -> (id: String, name: String, image: UIImage) in
                let img = (tpl.id == "none") ? base : BackgroundRenderer.compositeWithBackground(foreground: base, templateId: tpl.id)
                return (tpl.id, tpl.name, img)
            }
            let overlays = Styles.all.map { style -> (id: String, name: String, image: UIImage) in
                let img = OverlayRenderer.applyStyleOverlay(
                    source: base,
                    styleId: style.id,
                    overlayPosterBadge: poster,
                    overlayActionBox: action
                )
                return (style.id, style.name, img)
            }
            DispatchQueue.main.async {
                bgPreviews = bgs
                overlayPreviews = overlays
            }
        }
    }
}

