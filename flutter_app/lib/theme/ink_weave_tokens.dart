import 'package:material_ui/material_ui.dart';

/// 纸上墨迹 · 视觉令牌（v3.5.0：宣纸暖白 / 墨分五色 / 单点朱砂）。
class InkWeaveTokens {
  const InkWeaveTokens._();

  static const String documentVersion = 'v3.11.2';
  static const String designVersion = '3.5.0';
  static const String brandName = '玄猫格致 InkWeave';
  static const String mascotName = '墨迹 Inky';
  static const String serifFontFamily = 'InkWeaveSerif';
  static const int packCount = 550;

  // 浅色（宣纸暖白 + 墨分五色 + 单点朱砂）
  static const Color lightBackground = Color(0xFFF6F3EC); // 宣纸底
  static const Color lightSurface = Color(0xFFFFFEFA); // 卡片纸面
  static const Color lightSurfaceSecondary = Color(0xFFEFEAE0); // 浅墨/次级块
  static const Color lightSurfaceTertiary = Color(0xFFE2DCCF); // 暖灰分隔/关闭轨道
  static const Color lightTextPrimary = Color(0xFF171614); // 焦墨主字
  static const Color lightTextSecondary = Color(0xFF5E5A52); // 重墨副字
  static const Color lightTextTertiary = Color(0xFF746F65); // 淡墨说明（>=4.5:1）
  static const Color lightBorder = Color(0xFFD6CEBE);
  static const Color lightHairline = Color(0xFFE2DCCF);
  static const Color lightSeparator = Color(0xFFE2DCCF);
  static const Color lightSeal = Color(0xFFB23A2C); // 朱砂印章（每屏<=1处）
  static const Color lightFocus = Color(0xFF2F5C78); // 黛蓝焦点/链接
  static const Color lightSuccess = Color(0xFF2E6B4F); // 松烟绿
  static const Color lightWarning = Color(0xFF8A5A00);
  static const Color lightError = Color(0xFFB3261E);
  static const Color lightBarGlass = Color(0xDEFFFEFA);
  static const Color lightCardShadow = Color(0x0A171614);
  static const Color lightRimTop = Color(0xCCFFFEFA);
  static const Color lightSearchHighlight = Color(0x242F5C78);

  // 深色（OLED 纯黑 + 暖墨卡片）
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF161513);
  static const Color darkSurfaceSecondary = Color(0xFF1E1C19);
  static const Color darkSurfaceTertiary = Color(0xFF2A2723);
  static const Color darkTextPrimary = Color(0xFFF2EDE3);
  static const Color darkTextSecondary = Color(0xFFB5AEA2);
  static const Color darkTextTertiary = Color(0xFF9A9386);
  static const Color darkBorder = Color(0xFF332F2A);
  static const Color darkHairline = Color(0xFF2A2723);
  static const Color darkSeparator = Color(0xFF2A2723);
  static const Color darkSeal = Color(0xFFD95743);
  static const Color darkFocus = Color(0xFF7FC3E8);
  static const Color darkSuccess = Color(0xFF5CC08A);
  static const Color darkWarning = Color(0xFFE5B45A);
  static const Color darkError = Color(0xFFFF7A70);
  static const Color darkBarGlass = Color(0xD9161513);
  static const Color darkRimTop = Color(0x1FF2EDE3);
  static const Color darkRimBottom = Color(0x08F2EDE3);
  static const Color darkSearchHighlight = Color(0x387FC3E8);

  // 独立深色终端表面（不随浅色模式反相）
  static const Color terminalBg = Color(0xFF121214);
  static const Color terminalBgSecondary = Color(0xFF19191C);
  static const Color terminalFg = Color(0xFFE8E8ED);
  static const Color terminalDim = Color(0xFF8A8A90);
  static const Color terminalLine = Color(0xFF2A2A2E);
  static const Color terminalGreen = Color(0xFF5CC08A);
  static const Color terminalBlue = Color(0xFF7FC3E8);

  // 圆角与布局
  static const double radiusTag = 8.0; // 与 tokens.json 断言绑定
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 14.0;
  static const double radiusLarge = 20.0;
  static const double radiusSheet = 28.0;
  static const double radiusPill = 999.0;

  static const double minTouch = 48.0;
  static const double groupedInset = 18.0;
  static const double separatorWidth = 0.5;
  static const double floatingTabBarHeight = 60.0;
  static const double floatingTabBarMargin = 16.0;
  static const double scrollBottomClearance = 96.0;

  // 动效
  static const Duration microDuration = Duration(milliseconds: 140);
  static const Duration snappyDuration = Duration(milliseconds: 260);
  static const Duration sheetDuration = Duration(milliseconds: 300);
  static const Duration standardDuration = Duration(milliseconds: 300);
  static const Duration reducedDuration = Duration(milliseconds: 100);
}
