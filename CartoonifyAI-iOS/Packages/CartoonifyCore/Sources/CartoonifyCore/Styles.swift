import Foundation

public enum AiModel: String, Sendable, CaseIterable {
    case none
    case hayao
    case paprika
    case shinkai

    public var fileName: String? {
        switch self {
        case .none: return nil
        case .hayao: return "AnimeGANv2_Hayao.onnx"
        case .paprika: return "AnimeGANv2_Paprika.onnx"
        case .shinkai: return "AnimeGANv2_Shinkai.onnx"
        }
    }
}

public struct StyleParams: Equatable, Sendable {
    public let lineStrength: Double
    public let saturation: Double
    public let brightness: Double
    public let warpFactor: Double
    public let eyeMagnify: Double
    public let chinTaper: Double?

    public init(
        lineStrength: Double,
        saturation: Double,
        brightness: Double,
        warpFactor: Double,
        eyeMagnify: Double,
        chinTaper: Double? = nil
    ) {
        self.lineStrength = lineStrength
        self.saturation = saturation
        self.brightness = brightness
        self.warpFactor = warpFactor
        self.eyeMagnify = eyeMagnify
        self.chinTaper = chinTaper
    }
}

public struct CartoonStyle: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let category: String
    public let description: String
    public let tag: String
    public let iconName: String
    public let gradientStartHex: UInt32
    public let gradientEndHex: UInt32
    public let aiModel: AiModel
    public let params: StyleParams

    public var usesAi: Bool {
        aiModel != .none
    }

    public init(
        id: String,
        name: String,
        category: String,
        description: String,
        tag: String,
        iconName: String,
        gradientStartHex: UInt32,
        gradientEndHex: UInt32,
        aiModel: AiModel,
        params: StyleParams
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.description = description
        self.tag = tag
        self.iconName = iconName
        self.gradientStartHex = gradientStartHex
        self.gradientEndHex = gradientEndHex
        self.aiModel = aiModel
        self.params = params
    }
}

public enum Styles {
    public static let all: [CartoonStyle] = [
        CartoonStyle(
            id: "cartoon_avatar",
            name: "Cartoon Yourself",
            category: "Cartoon",
            description: "Charming 2D modern cartoon illustration character with expressive eyes, sweet smile, and clean outlines.",
            tag: "Signature",
            iconName: "Sparkles",
            gradientStartHex: 0x10B981,
            gradientEndHex: 0x3B82F6,
            aiModel: .none,
            params: StyleParams(lineStrength: 0.85, saturation: 1.35, brightness: 1.05, warpFactor: 0.25, eyeMagnify: 0.35)
        ),
        CartoonStyle(
            id: "anime",
            name: "Photo to Anime",
            category: "Anime",
            description: "AnimeGANv2 aesthetic with silky skin, expressive eyes, and vibrant Japanese animation colors.",
            tag: "Popular",
            iconName: "Sparkles",
            gradientStartHex: 0xFF6B8B,
            gradientEndHex: 0xFF8E53,
            aiModel: .hayao,
            params: StyleParams(lineStrength: 0.7, saturation: 1.35, brightness: 1.08, warpFactor: 0.15, eyeMagnify: 0.3)
        ),
        CartoonStyle(
            id: "caricature",
            name: "Caricature Artist",
            category: "Caricature",
            description: "Signature big-head street caricature with ink hatching and expressive humor.",
            tag: "Signature",
            iconName: "Smile",
            gradientStartHex: 0xF9D423,
            gradientEndHex: 0xFF4E50,
            aiModel: .paprika,
            params: StyleParams(lineStrength: 0.9, saturation: 1.2, brightness: 1.02, warpFactor: 0.65, eyeMagnify: 0.35, chinTaper: 0.45)
        ),
        CartoonStyle(
            id: "pixar3d",
            name: "3D Pixar Avatar",
            category: "3D Avatar",
            description: "Warm, glossy Disney/Pixar 3D animated film character with ambient lighting.",
            tag: "Trending",
            iconName: "User",
            gradientStartHex: 0x4E65FF,
            gradientEndHex: 0x92EFFD,
            aiModel: .hayao,
            params: StyleParams(lineStrength: 0.35, saturation: 1.25, brightness: 1.12, warpFactor: 0.25, eyeMagnify: 0.3)
        ),
        CartoonStyle(
            id: "game_poster",
            name: "Game Poster (Riviera)",
            category: "Game Poster",
            description: "GTA & Riviera Rush style video game cover art with bold cel-shading & comic badges.",
            tag: "Featured",
            iconName: "Gamepad2",
            gradientStartHex: 0x8E2DE2,
            gradientEndHex: 0x4A00E0,
            aiModel: .hayao,
            params: StyleParams(lineStrength: 0.85, saturation: 1.45, brightness: 1.0, warpFactor: 0.1, eyeMagnify: 0.15)
        ),
        CartoonStyle(
            id: "street_art",
            name: "Street Art AI",
            category: "Street Art",
            description: "Urban graffiti stencil spray, bold neon pop contours, and vibrant street mural mood.",
            tag: "New",
            iconName: "Palette",
            gradientStartHex: 0x00F2FE,
            gradientEndHex: 0x4FACFE,
            aiModel: .paprika,
            params: StyleParams(lineStrength: 0.95, saturation: 1.5, brightness: 1.05, warpFactor: 0.3, eyeMagnify: 0.2)
        ),
        CartoonStyle(
            id: "action_figure",
            name: "Action Figure Box",
            category: "Collectible",
            description: "Your photo turned into a 90s vintage action figure packaged inside a collectible blister card.",
            tag: "Fun",
            iconName: "Box",
            gradientStartHex: 0x11998E,
            gradientEndHex: 0x38EF7D,
            aiModel: .hayao,
            params: StyleParams(lineStrength: 0.6, saturation: 1.3, brightness: 1.06, warpFactor: 0.2, eyeMagnify: 0.2)
        ),
        CartoonStyle(
            id: "comic_book",
            name: "Retro Comic Book",
            category: "Comics",
            description: "Classic Pop-Art with Ben-Day halftone screen dots and sharp comic ink lines.",
            tag: "Classic",
            iconName: "BookOpen",
            gradientStartHex: 0xED213A,
            gradientEndHex: 0x93291E,
            aiModel: .paprika,
            params: StyleParams(lineStrength: 0.95, saturation: 1.4, brightness: 1.0, warpFactor: 0.2, eyeMagnify: 0.2)
        ),
        CartoonStyle(
            id: "cyberpunk",
            name: "Neon Cyberpunk",
            category: "Sci-Fi",
            description: "Synthwave neon luminescence, cyan & magenta glowing contours, futuristic aesthetic.",
            tag: "Cool",
            iconName: "Zap",
            gradientStartHex: 0xF107A3,
            gradientEndHex: 0x7B2CBF,
            aiModel: .shinkai,
            params: StyleParams(lineStrength: 0.8, saturation: 1.6, brightness: 0.95, warpFactor: 0.15, eyeMagnify: 0.2)
        ),
        CartoonStyle(
            id: "claymation",
            name: "Clay Avatar",
            category: "Clay",
            description: "Soft plasticine stop-motion claymation texture with tactile highlights.",
            tag: "Cute",
            iconName: "Shapes",
            gradientStartHex: 0xF857A6,
            gradientEndHex: 0xFF5858,
            aiModel: .hayao,
            params: StyleParams(lineStrength: 0.3, saturation: 1.15, brightness: 1.1, warpFactor: 0.35, eyeMagnify: 0.3)
        ),
        CartoonStyle(
            id: "shinkai",
            name: "Shinkai Cinema AI",
            category: "Anime",
            description: "Makoto Shinkai (Your Name) cinematic anime aesthetic with crystalline light and rich skies.",
            tag: "Cinematic",
            iconName: "Sparkles",
            gradientStartHex: 0x2B5876,
            gradientEndHex: 0x4E4376,
            aiModel: .shinkai,
            params: StyleParams(lineStrength: 0.7, saturation: 1.4, brightness: 1.06, warpFactor: 0.15, eyeMagnify: 0.25)
        )
    ]

    public static let categories: [String] = [
        "All",
        "Trending",
        "Anime",
        "Caricature",
        "3D Avatar",
        "Game Poster",
        "Street Art",
        "Comics",
        "Collectible"
    ]

    public static func filter(byCategory category: String) -> [CartoonStyle] {
        switch category {
        case "All":
            return all
        case "Trending":
            return all.filter { $0.tag == "Trending" || $0.tag == "Popular" }
        default:
            return all.filter { $0.category == category }
        }
    }

    public static func find(id: String) -> CartoonStyle? {
        all.first { $0.id == id }
    }
}

