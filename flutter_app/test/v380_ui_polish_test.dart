import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inkweave_codetree/screens/dict_screen.dart';
import 'package:inkweave_codetree/screens/profile_screen.dart';
import 'package:inkweave_codetree/theme/ink_weave_theme.dart';
import 'package:inkweave_codetree/theme/ink_weave_tokens.dart';
import 'package:inkweave_codetree/widgets/floating_tab_bar.dart';
import 'package:inkweave_codetree/widgets/ink_inline_text.dart';

void main() {
  test('InkWeaveTheme uses Paper-Ink-Seal palette with explicit containers', () {
    final light = InkWeaveTheme.light();
    final dark = InkWeaveTheme.dark();

    expect(light.scaffoldBackgroundColor, InkWeaveTokens.lightBackground);
    expect(light.colorScheme.primaryContainer, isNot(light.colorScheme.primary));
    expect(
      light.colorScheme.onPrimaryContainer,
      isNot(light.colorScheme.primaryContainer),
    );
    expect(dark.scaffoldBackgroundColor, InkWeaveTokens.darkBackground);
    expect(
      dark.colorScheme.onPrimaryContainer,
      isNot(dark.colorScheme.primaryContainer),
    );
    expect(light.textTheme.displayLarge?.letterSpacing, 0);
    expect(light.textTheme.displayLarge?.fontFamily, InkWeaveTokens.serifFontFamily);
  });

  testWidgets('InkInlineText strips raw backticks and renders inline code',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: InkWeaveTheme.light(),
        home: const Scaffold(
          body: InkInlineText('动作放 `Tools`，只读数据放 `Resources`。'),
        ),
      ),
    );
    expect(find.text('Tools'), findsOneWidget);
    expect(find.text('Resources'), findsOneWidget);
    expect(find.textContaining('`'), findsNothing);
  });

  testWidgets('FloatingTabBar renders 5 tabs with 12px labels', (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: InkWeaveTheme.light(),
        home: Scaffold(
          bottomNavigationBar: FloatingTabBar(
            selectedIndex: selected,
            onSelect: (i) => selected = i,
          ),
        ),
      ),
    );
    final learnLabel = tester.widget<Text>(find.text('学习'));
    expect(learnLabel.style?.fontSize, 12);
    expect(find.text('词典'), findsOneWidget);
    expect(find.text('终端'), findsOneWidget);
    expect(find.text('AI'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);
  });

  testWidgets('ProfileScreen has no overflow at 360x640 with 1.6x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: InkWeaveTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.6),
          ),
          child: Scaffold(
            body: ProfileScreen(
              darkTheme: false,
              reduceMotion: true,
              masteredCount: 1,
              bookmarkedTopicCount: 0,
              bookmarkedTermCount: 0,
              dailyGoal: 12,
              dailyStudiedCount: 2,
              onSetDailyGoal: (_) {},
              onToggleDarkTheme: (_) {},
              onToggleReduceMotion: (_) {},
              onOpenHotspots: () {},
              onOpenCatalog: () {},
              onResetProgress: () {},
              onCheckUpdate: () {},
              onToggleAutoCheckUpdate: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('DictScreen.displayDefinition filters tautological template text', () {
    expect(
      DictScreen.displayDefinition('工具 Schema 设计与确定性校验相关核心概念：Tool Calling'),
      '暂无正式释义，可查看所属知识点或让 AI 讲透。',
    );
    expect(
      DictScreen.displayDefinition('模型按 JSON Schema 发起外部函数调用的机制。'),
      '模型按 JSON Schema 发起外部函数调用的机制。',
    );
  });
}
