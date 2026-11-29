// Jetpack Compose 主题与 680ms 极简开屏 Composable 骨架，可直接移入 core:designsystem。
package ink.inkweave.codetree.core.designsystem

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.graphics.Color

val LocalReduceMotion = staticCompositionLocalOf { false }

private val InkLightColors = lightColorScheme(
    primary = Color(InkWeaveTokens.LightColor.TextPrimary),
    onPrimary = Color(InkWeaveTokens.LightColor.Background),
    background = Color(InkWeaveTokens.LightColor.Background),
    surface = Color(InkWeaveTokens.LightColor.Surface),
    surfaceVariant = Color(InkWeaveTokens.LightColor.SurfaceSecondary),
    onBackground = Color(InkWeaveTokens.LightColor.TextPrimary),
    onSurface = Color(InkWeaveTokens.LightColor.TextPrimary),
    onSurfaceVariant = Color(InkWeaveTokens.LightColor.TextSecondary),
    outline = Color(InkWeaveTokens.LightColor.Border),
    tertiary = Color(InkWeaveTokens.LightColor.Focus),
)

private val InkDarkColors = darkColorScheme(
    primary = Color(InkWeaveTokens.DarkColor.TextPrimary),
    onPrimary = Color(InkWeaveTokens.DarkColor.Background),
    background = Color(InkWeaveTokens.DarkColor.Background),
    surface = Color(InkWeaveTokens.DarkColor.Surface),
    surfaceVariant = Color(InkWeaveTokens.DarkColor.SurfaceSecondary),
    onBackground = Color(InkWeaveTokens.DarkColor.TextPrimary),
    onSurface = Color(InkWeaveTokens.DarkColor.TextPrimary),
    onSurfaceVariant = Color(InkWeaveTokens.DarkColor.TextSecondary),
    outline = Color(InkWeaveTokens.DarkColor.Border),
    tertiary = Color(InkWeaveTokens.DarkColor.Focus),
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
