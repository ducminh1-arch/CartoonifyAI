import SwiftUI
import CartoonifyCore

public enum ExploreCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case trending = "Trending"
    case anime = "Anime"
    case threeDAndToy = "3D & Toy"
    case comicAndArt = "Comic & Art"

    public var id: String { rawValue }
}

public enum ExploreCatalog {
    public static func styles(for category: ExploreCategory) -> [CartoonStyle] {
        switch category {
        case .all:
            return Styles.all
        case .trending:
            return Styles.all.filter {
                $0.tag == "Trending" || $0.tag == "Popular" || $0.tag == "Featured" || $0.tag == "Signature"
            }
        case .anime:
            return Styles.all.filter { $0.id == "anime" || $0.id == "shinkai" }
        case .threeDAndToy:
            return Styles.all.filter { $0.id == "pixar3d" || $0.id == "action_figure" || $0.id == "claymation" }
        case .comicAndArt:
            return Styles.all.filter {
                $0.id == "cartoon_avatar" ||
                $0.id == "caricature" ||
                $0.id == "game_poster" ||
                $0.id == "street_art" ||
                $0.id == "comic_book" ||
                $0.id == "cyberpunk"
            }
        }
    }

    public static func isProStyle(_ style: CartoonStyle) -> Bool {
        style.tag == "Signature" || style.tag == "Trending" || style.tag == "Featured" || style.tag == "Cinematic"
    }

    public static func previewAssetName(for styleId: String) -> String {
        switch styleId {
        case "cartoon_avatar": return "cartoon_yourself_girl.jpg"
        case "anime": return "girl_selfie_anime.jpg"
        case "caricature": return "man_suit_caricature.jpg"
        case "pixar3d": return "couple_pixar3d.jpg"
        case "game_poster": return "woman_cafe_cartoon.jpg"
        case "street_art": return "man_suit_cartoon.jpg"
        case "action_figure": return "riviera_rush_poster.jpg"
        case "comic_book": return "girl_selfie_cartoon.jpg"
        case "cyberpunk": return "anime_cartoon_girl.jpg"
        case "claymation": return "woman_croissant_cartoon.jpg"
        case "shinkai": return "girl_selfie_anime.jpg"
        default: return "girl_selfie_cartoon.jpg"
        }
    }

    public static func targetSample(for styleId: String) -> SamplePortrait {
        switch styleId {
        case "caricature", "street_art":
            return SamplePortraits.find(id: "man_suit") ?? SamplePortraits.all[0]
        case "game_poster", "claymation":
            return SamplePortraits.find(id: "woman_croissant") ?? SamplePortraits.all[0]
        case "pixar3d":
            return SamplePortraits.find(id: "couple") ?? SamplePortraits.all[0]
        default:
            return SamplePortraits.find(id: "girl_selfie") ?? SamplePortraits.all[0]
        }
    }
}

public struct ExploreView: View {
    @ObservedObject public var viewModel: StudioViewModel
    @State private var selectedCategory: ExploreCategory = .all

    private let gridColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    public init(viewModel: StudioViewModel) {
        self.viewModel = viewModel
    }

    private var filteredStyles: [CartoonStyle] {
        ExploreCatalog.styles(for: selectedCategory)
    }

    public var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                featuredHeroBanner

                // Section Header
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("100+ Cartoon Styles")
                            .font(.system(size: 19, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("Transform portraits into Anime, Caricature, Riviera Poster & 3D Pixar")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    Spacer()
                    Text("100% AI")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundColor(AppTheme.accentCyan)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(AppTheme.accentCyan.opacity(0.14))
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 16)

                // Category Filter Pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ExploreCategory.allCases) { category in
                            let isActive = selectedCategory == category
                            Button {
                                selectedCategory = category
                            } label: {
                                Text(category.rawValue)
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
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }

                // 2-Column Showcase Grid
                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(filteredStyles) { style in
                        ExploreStyleCard(
                            style: style,
                            previewImage: ImageUtils.loadSampleImage(
                                fileName: ExploreCatalog.previewAssetName(for: style.id)
                            ),
                            onTryInStudio: {
                                let sample = ExploreCatalog.targetSample(for: style.id)
                                let customBench = style.id == "cartoon_avatar" ? "girl_bench_real.jpg" : nil
                                viewModel.openStudioWithPreset(
                                    sample: sample,
                                    style: style,
                                    customImageFileName: customBench
                                )
                            }
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .padding(.top, 10)
        }
    }

    private var featuredHeroBanner: some View {
        Button {
            if let sample = SamplePortraits.find(id: "woman_croissant"),
               let style = Styles.find(id: "game_poster") {
                viewModel.openStudioWithPreset(sample: sample, style: style)
            }
        } label: {
            ZStack(alignment: .bottomLeading) {
                if let heroImg = ImageUtils.loadSampleImage(fileName: "woman_cafe_cartoon.jpg") {
                    Image(uiImage: heroImg)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 215)
                        .clipped()
                } else {
                    AppTheme.bgTertiary.frame(height: 215)
                }

                LinearGradient(
                    colors: [.clear, Color(hex: 0x0A0C14, alpha: 0.94)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text("FEATURED GAME POSTER")
                            .font(.system(size: 10, weight: .black))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(AppTheme.brandGradient)
                    .clipShape(Capsule())

                    Text("Riviera Rush Poster")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(.white)

                    Text("Grand Theft Auto & Riviera Rush cover art with bold cel-shading")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                        .lineLimit(2)

                    HStack(spacing: 6) {
                        Text("Try in Studio")
                            .font(.system(size: 13, weight: .bold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(AppTheme.accentCyan)
                    .padding(.top, 2)
                }
                .padding(16)
            }
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppTheme.borderGlassBright, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.45), radius: 14, x: 0, y: 8)
            .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
    }
}

private struct ExploreStyleCard: View {
    let style: CartoonStyle
    let previewImage: UIImage?
    let onTryInStudio: () -> Void

    var body: some View {
        Button(action: onTryInStudio) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topLeading) {
                    if let previewImage {
                        Image(uiImage: previewImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 155)
                            .clipped()
                    } else {
                        LinearGradient(
                            colors: [Color(hex: style.gradientStartHex), Color(hex: style.gradientEndHex)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(height: 155)
                    }

                    LinearGradient(
                        colors: [Color.black.opacity(0.35), .clear, Color(hex: 0x0A0C14, alpha: 0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    // Top Tag & AI Badges
                    HStack {
                        if ExploreCatalog.isProStyle(style) {
                            HStack(spacing: 3) {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 8))
                                Text("PRO")
                                    .font(.system(size: 9, weight: .black))
                            }
                            .foregroundColor(AppTheme.bgPrimary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(AppTheme.goldGradient)
                            .clipShape(Capsule())
                        } else if !style.tag.isEmpty {
                            Text(style.tag.uppercased())
                                .font(.system(size: 9, weight: .heavy))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(AppTheme.brandGradient)
                                .clipShape(Capsule())
                        }

                        Spacer()

                        if style.usesAi {
                            Text("🧠 AI")
                                .font(.system(size: 9, weight: .heavy))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(AppTheme.aiBadgeGradient)
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        }
                    }
                    .padding(8)
                }
                .frame(height: 155)

                VStack(alignment: .leading, spacing: 6) {
                    Text(style.name)
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundColor(.white)
                        .lineLimit(1)

                    Text(style.description)
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textSecondary)
                        .lineLimit(2)
                        .frame(height: 30, alignment: .topLeading)

                    HStack(spacing: 5) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 10, weight: .bold))
                        Text("Try in Studio")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundColor(AppTheme.bgPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background(AppTheme.cyanBlueGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .padding(.top, 2)
                }
                .padding(10)
            }
            .background(AppTheme.bgGlass)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppTheme.borderGlass, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
