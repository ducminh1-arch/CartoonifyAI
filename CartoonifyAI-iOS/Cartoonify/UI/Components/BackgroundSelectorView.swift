import SwiftUI

public struct BackgroundSelectorView: View {
    public let currentTemplateId: String
    public let onSelectTemplate: (BackgroundTemplate) -> Void

    @State private var previewThumbnails: [String: UIImage] = [:]

    public init(currentTemplateId: String, onSelectTemplate: @escaping (BackgroundTemplate) -> Void) {
        self.currentTemplateId = currentTemplateId
        self.onSelectTemplate = onSelectTemplate
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "photo.stack")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppTheme.accentNeonGreen)
                    Text("CARTOON BACKGROUND & TEMPLATES")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(AppTheme.textMuted)
                }
                Spacer()
                Text(BackgroundTemplates.find(id: currentTemplateId)?.name ?? "Default")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(AppTheme.accentNeonGreen)
                    .lineLimit(1)
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(BackgroundTemplates.all) { template in
                        let isActive = currentTemplateId == template.id
                        Button {
                            onSelectTemplate(template)
                        } label: {
                            VStack(spacing: 5) {
                                ZStack {
                                    if template.id == "none" {
                                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                                            .fill(Color(hex: template.previewColors.first ?? 0x1E2230))
                                    } else if let previewImg = previewThumbnails[template.id] {
                                        Image(uiImage: previewImg)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 78, height: 42)
                                            .clipped()
                                            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                    } else {
                                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                                            .fill(
                                                LinearGradient(
                                                    colors: template.previewColors.map { Color(hex: $0) },
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                    }

                                    Text(template.id == "none" ? "Clean" : template.category)
                                        .font(.system(size: 10, weight: .heavy))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background(Color.black.opacity(0.42))
                                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                                }
                                .frame(width: 78, height: 42)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                                )
                                .shadow(color: isActive ? AppTheme.accentNeonGreen.opacity(0.4) : .clear, radius: 6, x: 0, y: 0)

                                Text(template.name)
                                    .font(.system(size: 10, weight: isActive ? .heavy : .semibold))
                                    .foregroundColor(isActive ? .white : AppTheme.textSecondary)
                                    .lineLimit(1)
                                    .frame(width: 78)
                            }
                            .padding(5)
                            .background(isActive ? AppTheme.accentNeonGreen.opacity(0.14) : AppTheme.bgGlass)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(
                                        isActive ? AppTheme.accentNeonGreen : AppTheme.borderGlass,
                                        lineWidth: isActive ? 2 : 1
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 2)
            }
        }
        .onAppear {
            generatePreviewsIfNeeded()
        }
    }

    private func generatePreviewsIfNeeded() {
        guard previewThumbnails.isEmpty else { return }
        DispatchQueue.global(qos: .utility).async {
            var generated: [String: UIImage] = [:]
            let w = 120
            let h = 68
            let format = UIGraphicsImageRendererFormat.default()
            format.scale = 1.0
            format.opaque = true

            for template in BackgroundTemplates.all where template.id != "none" {
                let renderer = UIGraphicsImageRenderer(size: CGSize(width: w, height: h), format: format)
                let img = renderer.image { ctx in
                    BackgroundRenderer.renderTemplateBackground(
                        cg: ctx.cgContext,
                        templateId: template.id,
                        width: w,
                        height: h
                    )
                }
                generated[template.id] = img
            }

            DispatchQueue.main.async {
                previewThumbnails = generated
            }
        }
    }
}
