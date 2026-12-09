package com.cartoonify.core

enum class AiModel(val fileName: String?) {
    NONE(null),
    HAYAO("AnimeGANv2_Hayao.onnx"),
    PAPRIKA("AnimeGANv2_Paprika.onnx"),
    SHINKAI("AnimeGANv2_Shinkai.onnx")
}

data class StyleParams(
    val lineStrength: Float,
    val saturation: Float,
    val brightness: Float,
    val warpFactor: Float,
    val eyeMagnify: Float,
    val chinTaper: Float? = null
)

data class CartoonStyle(
    val id: String,
    val name: String,
    val category: String,
    val description: String,
    val tag: String,
    val iconName: String,
    val gradientStartHex: Long,
    val gradientEndHex: Long,
    val aiModel: AiModel,
    val params: StyleParams
) {
    val usesAi: Boolean get() = aiModel != AiModel.NONE
}

object Styles {
    val ALL: List<CartoonStyle> = listOf(
        CartoonStyle(
            id = "cartoon_avatar",
            name = "Cartoon Yourself",
            category = "Cartoon",
            description = "Charming 2D modern cartoon illustration character with expressive eyes, sweet smile, and clean outlines.",
            tag = "Signature",
            iconName = "Sparkles",
            gradientStartHex = 0xFF10B981,
            gradientEndHex = 0xFF3B82F6,
            aiModel = AiModel.NONE,
            params = StyleParams(
                lineStrength = 0.85f,
                saturation = 1.35f,
                brightness = 1.05f,
                warpFactor = 0.25f,
                eyeMagnify = 0.35f
            )
        ),
        CartoonStyle(
            id = "anime",
            name = "Photo to Anime",
            category = "Anime",
            description = "AnimeGANv2 aesthetic with silky skin, expressive eyes, and vibrant Japanese animation colors.",
            tag = "Popular",
            iconName = "Sparkles",
            gradientStartHex = 0xFFFF6B8B,
            gradientEndHex = 0xFFFF8E53,
            aiModel = AiModel.HAYAO,
            params = StyleParams(
                lineStrength = 0.7f,
                saturation = 1.35f,
                brightness = 1.08f,
                warpFactor = 0.15f,
                eyeMagnify = 0.3f
            )
        ),
        CartoonStyle(
            id = "caricature",
            name = "Caricature Artist",
            category = "Caricature",
            description = "Signature big-head street caricature with ink hatching and expressive humor.",
            tag = "Signature",
            iconName = "Smile",
            gradientStartHex = 0xFFF9D423,
            gradientEndHex = 0xFFFF4E50,
            aiModel = AiModel.PAPRIKA,
            params = StyleParams(
                lineStrength = 0.9f,
                saturation = 1.2f,
                brightness = 1.02f,
                warpFactor = 0.65f,
                eyeMagnify = 0.35f,
                chinTaper = 0.45f
            )
        ),
        CartoonStyle(
            id = "pixar3d",
            name = "3D Pixar Avatar",
            category = "3D Avatar",
            description = "Warm, glossy Disney/Pixar 3D animated film character with ambient lighting.",
            tag = "Trending",
            iconName = "User",
            gradientStartHex = 0xFF4E65FF,
            gradientEndHex = 0xFF92EFFD,
            aiModel = AiModel.HAYAO,
            params = StyleParams(
                lineStrength = 0.35f,
                saturation = 1.25f,
                brightness = 1.12f,
                warpFactor = 0.25f,
                eyeMagnify = 0.3f
            )
        ),
        CartoonStyle(
            id = "game_poster",
            name = "Game Poster (Riviera)",
            category = "Game Poster",
            description = "GTA & Riviera Rush style video game cover art with bold cel-shading & comic badges.",
            tag = "Featured",
            iconName = "Gamepad2",
            gradientStartHex = 0xFF8E2DE2,
            gradientEndHex = 0xFF4A00E0,
            aiModel = AiModel.HAYAO,
            params = StyleParams(
                lineStrength = 0.85f,
                saturation = 1.45f,
                brightness = 1.0f,
                warpFactor = 0.1f,
                eyeMagnify = 0.15f
            )
        ),
        CartoonStyle(
            id = "street_art",
            name = "Street Art AI",
            category = "Street Art",
            description = "Urban graffiti stencil spray, bold neon pop contours, and vibrant street mural mood.",
            tag = "New",
            iconName = "Palette",
            gradientStartHex = 0xFF00F2FE,
            gradientEndHex = 0xFF4FACFE,
            aiModel = AiModel.PAPRIKA,
            params = StyleParams(
                lineStrength = 0.95f,
                saturation = 1.5f,
                brightness = 1.05f,
                warpFactor = 0.3f,
                eyeMagnify = 0.2f
            )
        ),
        CartoonStyle(
            id = "action_figure",
            name = "Action Figure Box",
            category = "Collectible",
            description = "Your photo turned into a 90s vintage action figure packaged inside a collectible blister card.",
            tag = "Fun",
            iconName = "Box",
            gradientStartHex = 0xFF11998E,
            gradientEndHex = 0xFF38EF7D,
            aiModel = AiModel.HAYAO,
            params = StyleParams(
                lineStrength = 0.6f,
                saturation = 1.3f,
                brightness = 1.06f,
                warpFactor = 0.2f,
                eyeMagnify = 0.2f
            )
        ),
        CartoonStyle(
            id = "comic_book",
            name = "Retro Comic Book",
            category = "Comics",
            description = "Classic Pop-Art with Ben-Day halftone screen dots and sharp comic ink lines.",
            tag = "Classic",
            iconName = "BookOpen",
            gradientStartHex = 0xFFED213A,
            gradientEndHex = 0xFF93291E,
            aiModel = AiModel.PAPRIKA,
            params = StyleParams(
                lineStrength = 0.95f,
                saturation = 1.4f,
                brightness = 1.0f,
                warpFactor = 0.2f,
                eyeMagnify = 0.2f
            )
        ),
        CartoonStyle(
            id = "cyberpunk",
            name = "Neon Cyberpunk",
            category = "Sci-Fi",
            description = "Synthwave neon luminescence, cyan & magenta glowing contours, futuristic aesthetic.",
            tag = "Cool",
            iconName = "Zap",
            gradientStartHex = 0xFFF107A3,
            gradientEndHex = 0xFF7B2CBF,
            aiModel = AiModel.SHINKAI,
            params = StyleParams(
                lineStrength = 0.8f,
                saturation = 1.6f,
                brightness = 0.95f,
                warpFactor = 0.15f,
                eyeMagnify = 0.2f
            )
        ),
        CartoonStyle(
            id = "claymation",
            name = "Clay Avatar",
            category = "Clay",
            description = "Soft plasticine stop-motion claymation texture with tactile highlights.",
            tag = "Cute",
            iconName = "Shapes",
            gradientStartHex = 0xFFF857A6,
            gradientEndHex = 0xFFFF5858,
            aiModel = AiModel.HAYAO,
            params = StyleParams(
                lineStrength = 0.3f,
                saturation = 1.15f,
                brightness = 1.1f,
                warpFactor = 0.35f,
                eyeMagnify = 0.3f
            )
        ),
        CartoonStyle(
            id = "shinkai",
            name = "Shinkai Cinema AI",
            category = "Anime",
            description = "Makoto Shinkai (Your Name) cinematic anime aesthetic with crystalline light and rich skies.",
            tag = "Cinematic",
            iconName = "Sparkles",
            gradientStartHex = 0xFF2B5876,
            gradientEndHex = 0xFF4E4376,
            aiModel = AiModel.SHINKAI,
            params = StyleParams(
                lineStrength = 0.7f,
                saturation = 1.4f,
                brightness = 1.06f,
                warpFactor = 0.15f,
                eyeMagnify = 0.25f
            )
        )
    )

    val CATEGORIES: List<String> = listOf(
        "All",
        "Trending",
        "Anime",
        "Caricature",
        "3D Avatar",
        "Game Poster",
        "Street Art",
        "Comics",
        "Collectible"
    )

    fun filterByCategory(category: String): List<CartoonStyle> = when (category) {
        "All" -> ALL
        "Trending" -> ALL.filter { it.tag == "Trending" || it.tag == "Popular" }
        else -> ALL.filter { it.category == category }
    }

    fun findById(id: String): CartoonStyle? = ALL.firstOrNull { it.id == id }
}

