import Foundation

public struct SamplePortrait: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let imageFileName: String
    public let resultFileName: String
    public let defaultStyleId: String
    public let featuredBadge: String
    public let styleArtworks: [String: String]

    public init(
        id: String,
        title: String,
        subtitle: String,
        imageFileName: String,
        resultFileName: String,
        defaultStyleId: String,
        featuredBadge: String,
        styleArtworks: [String: String]
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.imageFileName = imageFileName
        self.resultFileName = resultFileName
        self.defaultStyleId = defaultStyleId
        self.featuredBadge = featuredBadge
        self.styleArtworks = styleArtworks
    }
}

public enum SamplePortraits {
    public static let all: [SamplePortrait] = [
        SamplePortrait(
            id: "girl_selfie",
            title: "Casual Selfie (Anime & Cartoon)",
            subtitle: "100% Aligned 2D Cartoon / Anime look",
            imageFileName: "girl_selfie.jpg",
            resultFileName: "girl_selfie_cartoon.jpg",
            defaultStyleId: "anime",
            featuredBadge: "Photo to Anime",
            styleArtworks: [
                "anime": "girl_selfie_cartoon.jpg",
                "cartoon_avatar": "girl_selfie_cartoon.jpg",
                "shinkai": "girl_selfie_cartoon.jpg"
            ]
        ),
        SamplePortrait(
            id: "man_suit",
            title: "Executive Portrait (3D Pixar & Caricature)",
            subtitle: "100% Aligned 3D Pixar & Street Art Caricature",
            imageFileName: "man_suit.jpg",
            resultFileName: "man_suit_cartoon.jpg",
            defaultStyleId: "pixar3d",
            featuredBadge: "3D Cartoon Man",
            styleArtworks: [
                "pixar3d": "man_suit_cartoon.jpg",
                "cartoon_avatar": "man_suit_cartoon.jpg",
                "street_art": "man_suit_caricature.jpg",
                "caricature": "man_suit_caricature.jpg"
            ]
        ),
        SamplePortrait(
            id: "woman_croissant",
            title: "Parisian Cafe (Croissant Cartoon)",
            subtitle: "100% Aligned Cafe Cartoon holding croissant",
            imageFileName: "woman_croissant.jpg",
            resultFileName: "woman_croissant_cartoon.jpg",
            defaultStyleId: "cartoon_avatar",
            featuredBadge: "Cafe Cartoon",
            styleArtworks: [
                "cartoon_avatar": "woman_croissant_cartoon.jpg",
                "anime": "woman_croissant_cartoon.jpg",
                "pixar3d": "woman_croissant_cartoon.jpg",
                "game_poster": "riviera_rush_poster.jpg"
            ]
        ),
        SamplePortrait(
            id: "couple",
            title: "Lovely Couple (3D Pixar Avatar)",
            subtitle: "Create Viral Couple Avatars in Polaroid",
            imageFileName: "couple.jpg",
            resultFileName: "couple_pixar3d.jpg",
            defaultStyleId: "pixar3d",
            featuredBadge: "3D Pixar Couple",
            styleArtworks: [
                "pixar3d": "couple_pixar3d.jpg",
                "cartoon_avatar": "couple_pixar3d.jpg"
            ]
        )
    ]

    public static func find(id: String) -> SamplePortrait? {
        all.first { $0.id == id }
    }
}
