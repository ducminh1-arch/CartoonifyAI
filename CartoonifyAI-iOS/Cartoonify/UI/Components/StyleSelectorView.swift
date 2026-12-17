import SwiftUI
import CartoonifyCore

public struct StyleSelectorView: View {
    public let currentStyleId: String?
    public let onSelectStyle: (CartoonStyle) -> Void

    @State private var activeCategory: String = "All"

    private var filteredStyles: [CartoonStyle] {
        Styles.filter(byCategory: activeCategory)
    }

    public init(currentStyleId: String?, onSelectStyle: @escaping (CartoonStyle) -> Void) {
        self.currentStyleId = currentStyleId
        self.onSelectStyle = onSelectStyle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Category Pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Styles.categories, id: \.self) { category in
                        let isActive = activeCategory == category
                        Button {
                            activeCategory = category
                        } label: {
                            Text(category)
                                .font(.system(size: 12, weight: isActive ? .heavy : .semibold))
                                .foregroundColor(isActive ? AppTheme.bgPrimary : AppTheme.textSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(
                                    Group {
                                        if isActive {
                                            AppTheme.cyanBlueGradient
                                        } else {
                                            AppTheme.bgTertiary
                                        }
                                    }
                                )
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(isActive ? Color.clear : AppTheme.borderGlass, lineWidth: 1)
                                )
                                .shadow(color: isActive ? AppTheme.accentCyan.opacity(0.35) : .clear, radius: 6, x: 0, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }

            // Styles Horizontal Carousel (all 11 styles)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(filteredStyles) { style in
                        StyleCardView(
                            style: style,
                            isActive: currentStyleId == style.id,
                            onTap: { onSelectStyle(style) }
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
            }
        }
    }
}

private struct StyleCardView: View {
    let style: CartoonStyle
    let isActive: Bool
    let onTap: () -> Void

    private var isProFeatured: Bool {
        style.tag == "Signature" || style.tag == "Trending" || style.tag == "Featured" || style.tag == "Cinematic"
    }

    private var previewSampleFile: String? {
        switch style.id {
        case "cartoon_avatar": return "cartoon_yourself_girl.jpg"
        case "anime": return "girl_selfie_anime.jpg"
        case "caricature": return "man_suit_caricature.jpg"
        case "pixar3d": return "couple_pixar3d.jpg"
        case "game_poster": return "riviera_rush_poster.jpg"
        case "street_art": return "man_suit_caricature.jpg"
        case "shinkai": return "anime_cartoon_girl.jpg"
        default: return nil
        }
    }

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 7) {
                    // Thumbnail Circle with sample artwork preview + gradient icon badge
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: style.gradientStartHex), Color(hex: style.gradientEndHex)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 52, height: 52)

                        if let sampleFile = previewSampleFile,
                           let thumb = ImageUtils.loadSampleImage(fileName: sampleFile) {
                            Image(uiImage: thumb)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 46, height: 46)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color(hex: style.gradientStartHex).opacity(0.22),
                                                    Color(hex: style.gradientEndHex).opacity(0.22)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                )
                        } else {
                            Image(systemName: sfSymbol(for: style.iconName))
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .shadow(color: Color(hex: style.gradientStartHex).opacity(0.35), radius: 6, x: 0, y: 3)

                    Text(style.name)
                        .font(.system(size: 11, weight: isActive ? .bold : .semibold))
                        .foregroundColor(isActive ? .white : AppTheme.textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .frame(height: 28)
                }
                .frame(width: 96)
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
                .background(isActive ? AppTheme.accentCyan.opacity(0.12) : AppTheme.bgGlass)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(
                            isActive ? AppTheme.accentCyan : AppTheme.borderGlass,
                            lineWidth: isActive ? 2 : 1
                        )
                )
                .shadow(color: isActive ? AppTheme.accentCyan.opacity(0.35) : .clear, radius: 10, x: 0, y: 0)

                // Top-right tag / PRO badge
                HStack(spacing: 3) {
                    if isProFeatured {
                        HStack(spacing: 2) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 7))
                            Text("PRO")
                                .font(.system(size: 8, weight: .black))
                        }
                        .foregroundColor(AppTheme.bgPrimary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(AppTheme.goldGradient)
                        .clipShape(Capsule())
                    } else if !style.tag.isEmpty {
                        Text(style.tag.uppercased())
                            .font(.system(size: 8, weight: .heavy))
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(AppTheme.brandGradient)
                            .clipShape(Capsule())
                    }
                }
                .offset(x: 4, y: -5)

                // AI Badge for AnimeGANv2 ONNX styles
                if style.usesAi {
                    Text("🧠 AI")
                        .font(.system(size: 8, weight: .heavy))
                        .foregroundColor(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(AppTheme.aiBadgeGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                        .offset(x: -4, y: 46)
                }
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isActive ? 1.02 : 1.0)
        .animation(.easeOut(duration: 0.18), value: isActive)
    }

    private func sfSymbol(for iconName: String) -> String {
        switch iconName {
        case "Smile": return "face.smiling.inverse"
        case "User": return "person.crop.circle.fill"
        case "Gamepad2": return "gamecontroller.fill"
        case "Palette": return "paintpalette.fill"
        case "Box": return "shippingbox.fill"
        case "BookOpen": return "book.fill"
        case "Zap": return "bolt.fill"
        case "Shapes": return "cube.fill"
        default: return "sparkles"
        }
    }
}
