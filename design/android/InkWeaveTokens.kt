// 由 scripts/export_android_tokens.py 从 design/tokens.json 自动生成，请勿手工修改。
package ink.inkweave.codetree.core.designsystem

import androidx.compose.ui.graphics.Color

object InkWeaveTokens {
    const val DOCUMENT_VERSION = "v2.3.24"
    const val BRAND_NAME = "玄猫格致 InkWeave"
    const val PACK_COUNT = 550

    object LightColor {
        val Background = 0xFFF5F5F7
        val Surface = 0xFFFFFFFF
        val SurfaceSecondary = 0xFFECECEF
        val TextPrimary = 0xFF1D1D1F
        val TextSecondary = 0xFF636366
        val Accent = 0xFF1D1D1F
        val SemanticSuccess = 0xFF248A3D
        val SemanticError = 0xFFD70015
        val Border = 0xFFD2D2D7
        val Focus = 0xFF0A84FF
        val BackgroundElevated = 0xFFFFFFFF
        val SurfaceTertiary = 0xFFE3E3E8
        val TextTertiary = 0xFF8E8E93
        val Info = 0xFF0A84FF
        val LevelBeginner = 0xFF248A3D
        val LevelIntermediate = 0xFF9A6700
        val LevelAdvanced = 0xFFD70015
    }

    object DarkColor {
        val Background = 0xFF0B0B0D
        val Surface = 0xFF1C1C1E
        val SurfaceSecondary = 0xFF2C2C2E
        val TextPrimary = 0xFFF5F5F7
        val TextSecondary = 0xFFAEAEB2
        val Accent = 0xFFF5F5F7
        val SemanticSuccess = 0xFF30D158
        val SemanticError = 0xFFFF6961
        val Border = 0xFF48484A
        val Focus = 0xFF64D2FF
        val BackgroundElevated = 0xFF161618
        val SurfaceTertiary = 0xFF3A3A3C
        val TextTertiary = 0xFF8E8E93
        val Info = 0xFF64D2FF
        val LevelBeginner = 0xFF30D158
        val LevelIntermediate = 0xFFFFD60A
        val LevelAdvanced = 0xFFFF6961
    }

    object Motion {
        const val MICRO_MS = 160
        const val STANDARD_MS = 320
        const val NODE_STAGGER_MS = 40
        const val EXPANSION_MAX_MS = 480
        const val REDUCED_MOTION_MS = 120
        const val SPLASH_TOTAL_MS = 680
        const val SPRING_STIFFNESS = 320f
        const val SPRING_DAMPING = 0.85f
    }

    object Cloud {
        const val MIN_TOUCH_DP = 48
        const val DEFAULT_VISIBLE_LIMIT = 19
        const val DEFAULT_PRIMARY_LIMIT = 6
        const val DEFAULT_SECONDARY_LIMIT = 12
        const val PRIMARY_RADIUS_FACTOR = 0.26f
        const val SECONDARY_RADIUS_FACTOR = 0.43f
        const val MIN_ZOOM = 0.65f
        const val MAX_ZOOM = 2.5f
    }

    // 供 Compose 组件直接消费的浅色主题语义色与常量。
    val ColorTextPrimary = Color(LightColor.TextPrimary)
    val ColorTextSecondary = Color(LightColor.TextSecondary)
    val ColorSurfaceCard = Color(LightColor.Surface)
    val ColorAccentPrimary = Color(LightColor.Accent)
    val ColorSemanticSuccess = Color(LightColor.SemanticSuccess)
    val ColorSemanticError = Color(LightColor.SemanticError)
}
