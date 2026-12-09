package com.cartoonify.data

data class PortraitSource(
    val id: String,
    val title: String,
    val subtitle: String = "",
    val assetPath: String? = null,
    val filePath: String? = null
)

data class SamplePortrait(
    val id: String,
    val title: String,
    val subtitle: String,
    val url: String,
    val resultUrl: String,
    val defaultStyle: String,
    val featuredBadge: String,
    val styleArtworks: Map<String, String>
) {
    fun toPortraitSource(): PortraitSource = PortraitSource(
        id = id,
        title = title,
        subtitle = subtitle,
        assetPath = url
    )
}

object SamplePortraits {
    val ALL: List<SamplePortrait> = listOf(
        SamplePortrait(
            id = "girl_selfie",
            title = "Casual Selfie (Anime & Cartoon)",
            subtitle = "100% Aligned 2D Cartoon / Anime look",
            url = "samples/girl_selfie.jpg",
            resultUrl = "samples/girl_selfie_cartoon.jpg",
            defaultStyle = "anime",
            featuredBadge = "Photo to Anime",
            styleArtworks = mapOf(
                "anime" to "samples/girl_selfie_cartoon.jpg",
                "cartoon_avatar" to "samples/girl_selfie_cartoon.jpg",
                "shinkai" to "samples/girl_selfie_cartoon.jpg"
            )
        ),
        SamplePortrait(
            id = "man_suit",
            title = "Executive Portrait (3D Pixar & Caricature)",
            subtitle = "100% Aligned 3D Pixar & Street Art Caricature",
            url = "samples/man_suit.jpg",
            resultUrl = "samples/man_suit_cartoon.jpg",
            defaultStyle = "pixar3d",
            featuredBadge = "3D Cartoon Man",
            styleArtworks = mapOf(
                "pixar3d" to "samples/man_suit_cartoon.jpg",
                "cartoon_avatar" to "samples/man_suit_cartoon.jpg",
                "street_art" to "samples/man_suit_caricature.jpg",
                "caricature" to "samples/man_suit_caricature.jpg"
            )
        ),
        SamplePortrait(
            id = "woman_croissant",
            title = "Parisian Cafe (Croissant Cartoon)",
            subtitle = "100% Aligned Cafe Cartoon holding croissant",
            url = "samples/woman_croissant.jpg",
            resultUrl = "samples/woman_croissant_cartoon.jpg",
            defaultStyle = "cartoon_avatar",
            featuredBadge = "Cafe Cartoon",
            styleArtworks = mapOf(
                "cartoon_avatar" to "samples/woman_croissant_cartoon.jpg",
                "anime" to "samples/woman_croissant_cartoon.jpg",
                "pixar3d" to "samples/woman_croissant_cartoon.jpg",
                "game_poster" to "samples/riviera_rush_poster.jpg"
            )
        ),
        SamplePortrait(
            id = "couple",
            title = "Lovely Couple (3D Pixar Avatar)",
            subtitle = "Create Viral Couple Avatars in Polaroid",
            url = "samples/couple.jpg",
            resultUrl = "samples/couple_pixar3d.jpg",
            defaultStyle = "pixar3d",
            featuredBadge = "3D Pixar Couple",
            styleArtworks = mapOf(
                "pixar3d" to "samples/couple_pixar3d.jpg",
                "cartoon_avatar" to "samples/couple_pixar3d.jpg"
            )
        )
    )

    fun findById(id: String): SamplePortrait? = ALL.firstOrNull { it.id == id }
}

