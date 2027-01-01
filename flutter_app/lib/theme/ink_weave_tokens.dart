import 'package:material_ui/material_ui.dart';

/// 与仓库 design/tokens.json (v3.0.0 / v2.4.3) 与 content/catalog-index.json 同步的唯一视觉令牌。
class InkWeaveTokens {
  const InkWeaveTokens._();

  static const String documentVersion = 'v2.5.0';
  static const String designVersion = '3.0.0';
  static const String brandName = '玄猫格致 InkWeave';
  static const String mascotName = '墨迹 Inky';
  static const int packCount = 563;

  // 浅色（经典 iOS 17/18 分组列表）
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSecondary = Color(0xFFE5E5EA);
  static const Color lightSurfaceTertiary = Color(0xFFD1D1D6);
  static const Color lightTextPrimary = Color(0xFF1D1D1F);
  static const Color lightTextSecondary = Color(0xFF636366);
  static const Color lightTextTertiary = Color(0xFF6E6E73);
  static const Color lightBorder = Color(0xFFC6C6C8);
  static const Color lightHairline = Color(0x243C3C43);
  static const Color lightSeparator = Color(0x1F3C3C43);
  static const Color lightFocus = Color(0xFF0A84FF);
  static const Color lightSuccess = Color(0xFF248A3D);
  static const Color lightWarning = Color(0xFF9A6700);
  static const Color lightError = Color(0xFFD70015);
  static const Color lightBarGlass = Color(0xC7FFFFFF);
  static const Color lightCardShadow = Color(0x0A1D1D1F);
  static const Color lightRimTop = Color(0xCCFFFFFF);
  static const Color lightSearchHighlight = Color(0x240A84FF);

  // 深色（OLED 纯黑分组底色）
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceSecondary = Color(0xFF2C2C2E);
  static const Color darkSurfaceTertiary = Color(0xFF3A3A3C);
  static const Color darkTextPrimary = Color(0xFFF5F5F7);
  static const Color darkTextSecondary = Color(0xFFAEAEB2);
  static const Color darkTextTertiary = Color(0xFF98989D);
  static const Color darkBorder = Color(0xFF38383A);
  static const Color darkHairline = Color(0x29EBEBF5);
  static const Color darkSeparator = Color(0x1FEBEBF5);
  static const Color darkFocus = Color(0xFF64D2FF);
  static const Color darkSuccess = Color(0xFF30D158);
  static const Color darkWarning = Color(0xFFFFD60A);
  static const Color darkError = Color(0xFFFF6961);
  static const Color darkBarGlass = Color(0xC71C1C1E);
  static const Color darkRimTop = Color(0x1FFFFFFF);
  static const Color darkRimBottom = Color(0x08FFFFFF);
  static const Color darkSearchHighlight = Color(0x3864D2FF);

  // 独立深色终端表面（不随浅色模式反相）
  static const Color terminalBg = Color(0xFF121214);
  static const Color terminalBgSecondary = Color(0xFF19191C);
  static const Color terminalFg = Color(0xFFE8E8ED);
  static const Color terminalDim = Color(0xFF8A8A90);
  static const Color terminalLine = Color(0xFF2A2A2E);
  static const Color terminalGreen = Color(0xFF30D158);
  static const Color terminalBlue = Color(0xFF64D2FF);

  // 圆角与布局
  static const double radiusTag = 8.0;
  static const double radiusSmall = 10.0;
  static const double radiusMedium = 16.0;
  static const double radiusLarge = 24.0;
  static const double radiusPill = 999.0;

  static const double minTouch = 48.0;
  static const double groupedInset = 16.0;
  static const double separatorWidth = 0.5;
  static const double floatingTabBarHeight = 60.0;
  static const double floatingTabBarMargin = 16.0;
  static const double scrollBottomClearance = 96.0;

  // 动效
  static const Duration microDuration = Duration(milliseconds: 160);
  static const Duration snappyDuration = Duration(milliseconds: 280);
  static const Duration sheetDuration = Duration(milliseconds: 300);
  static const Duration standardDuration = Duration(milliseconds: 320);
  static const Duration reducedDuration = Duration(milliseconds: 120);
}
