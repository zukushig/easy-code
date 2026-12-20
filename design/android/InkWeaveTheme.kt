// Jetpack Compose 主题、排版、圆角与 680ms 极简开屏 Composable，对应 core:designsystem。
package ink.inkweave.codetree.core.designsystem

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

val LocalReduceMotion = staticCompositionLocalOf { false }

private val InkLightColors = lightColorScheme(
    primary = Color(InkWeaveTokens.LightColor.TextPrimary),
    onPrimary = Color(InkWeaveTokens.LightColor.Surface),
    primaryContainer = Color(InkWeaveTokens.LightColor.SurfaceTertiary),
    onPrimaryContainer = Color(InkWeaveTokens.LightColor.TextPrimary),
    secondary = Color(InkWeaveTokens.LightColor.TextSecondary),
    onSecondary = Color(InkWeaveTokens.LightColor.Surface),
    // 显式覆盖 secondaryContainer，避免 NavigationBar / FilterChip 回退至 Material 3 默认淡紫色。
    secondaryContainer = Color(InkWeaveTokens.LightColor.SurfaceSecondary),
    onSecondaryContainer = Color(InkWeaveTokens.LightColor.TextPrimary),
    tertiary = Color(InkWeaveTokens.LightColor.Focus),
    onTertiary = Color(InkWeaveTokens.LightColor.Surface),
    background = Color(InkWeaveTokens.LightColor.Background),
    onBackground = Color(InkWeaveTokens.LightColor.TextPrimary),
    surface = Color(InkWeaveTokens.LightColor.Surface),
    onSurface = Color(InkWeaveTokens.LightColor.TextPrimary),
    surfaceVariant = Color(InkWeaveTokens.LightColor.SurfaceSecondary),
    onSurfaceVariant = Color(InkWeaveTokens.LightColor.TextSecondary),
    outline = Color(InkWeaveTokens.LightColor.Border),
    outlineVariant = Color(InkWeaveTokens.LightColor.SurfaceTertiary),
)

private val InkDarkColors = darkColorScheme(
    primary = Color(InkWeaveTokens.DarkColor.TextPrimary),
    onPrimary = Color(InkWeaveTokens.DarkColor.Background),
    primaryContainer = Color(InkWeaveTokens.DarkColor.SurfaceTertiary),
    onPrimaryContainer = Color(InkWeaveTokens.DarkColor.TextPrimary),
    secondary = Color(InkWeaveTokens.DarkColor.TextSecondary),
    onSecondary = Color(InkWeaveTokens.DarkColor.Background),
    secondaryContainer = Color(InkWeaveTokens.DarkColor.SurfaceTertiary),
    onSecondaryContainer = Color(InkWeaveTokens.DarkColor.TextPrimary),
    tertiary = Color(InkWeaveTokens.DarkColor.Focus),
    onTertiary = Color(InkWeaveTokens.DarkColor.Background),
    background = Color(InkWeaveTokens.DarkColor.Background),
    onBackground = Color(InkWeaveTokens.DarkColor.TextPrimary),
    surface = Color(InkWeaveTokens.DarkColor.Surface),
    onSurface = Color(InkWeaveTokens.DarkColor.TextPrimary),
    surfaceVariant = Color(InkWeaveTokens.DarkColor.SurfaceSecondary),
    onSurfaceVariant = Color(InkWeaveTokens.DarkColor.TextSecondary),
    outline = Color(InkWeaveTokens.DarkColor.Border),
    outlineVariant = Color(InkWeaveTokens.DarkColor.SurfaceSecondary),
)

val InkWeaveTypography = Typography(
    headlineMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.SemiBold,
        fontSize = 24.sp,
        lineHeight = 32.sp,
        letterSpacing = (-0.2).sp,
    ),
    titleLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.SemiBold,
        fontSize = 18.sp,
        lineHeight = 25.sp,
    ),
    titleMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Medium,
        fontSize = 15.sp,
        lineHeight = 22.sp,
    ),
    bodyLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Normal,
        fontSize = 15.sp,
        lineHeight = 22.sp,
    ),
    bodyMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Normal,
        fontSize = 14.sp,
        lineHeight = 20.sp,
    ),
    bodySmall = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Normal,
        fontSize = 12.sp,
        lineHeight = 18.sp,
    ),
    labelLarge = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Medium,
        fontSize = 14.sp,
        lineHeight = 20.sp,
    ),
    labelMedium = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Medium,
        fontSize = 12.sp,
        lineHeight = 16.sp,
    ),
    labelSmall = TextStyle(
        fontFamily = FontFamily.SansSerif,
        fontWeight = FontWeight.Medium,
        fontSize = 11.sp,
        lineHeight = 14.sp,
    ),
)

val InkWeaveShapes = Shapes(
    small = RoundedCornerShape(8.dp),
    medium = RoundedCornerShape(12.dp),
    large = RoundedCornerShape(16.dp),
    extraLarge = RoundedCornerShape(20.dp),
)

@Composable
fun InkWeaveTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    reduceMotion: Boolean = false,
    content: @Composable () -> Unit,
) {
    CompositionLocalProvider(LocalReduceMotion provides reduceMotion) {
        MaterialTheme(
            colorScheme = if (darkTheme) InkDarkColors else InkLightColors,
            typography = InkWeaveTypography,
            shapes = InkWeaveShapes,
            content = content,
        )
    }
}

@Composable
fun rememberSplashAlphaProgress(): Float {
    val reduceMotion = LocalReduceMotion.current
    val alpha = remember { Animatable(0f) }
    val duration = if (reduceMotion) {
        InkWeaveTokens.Motion.REDUCED_MOTION_MS
    } else {
        InkWeaveTokens.Motion.SPLASH_TOTAL_MS
    }
    LaunchedEffect(reduceMotion) {
        alpha.animateTo(1f, animationSpec = tween(durationMillis = duration))
    }
    return alpha.value
}
