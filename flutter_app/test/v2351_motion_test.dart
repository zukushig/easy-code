import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inkweave_codetree/widgets/floating_tab_bar.dart';
import 'package:inkweave_codetree/widgets/ink_motion.dart';

void main() {
  testWidgets('BouncyPressable supports interrupted press/cancel and tap',
      (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BouncyPressable(
            onTap: () => tapped += 1,
            child: const SizedBox(width: 100, height: 48, child: Text('点我')),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(tester.getCenter(find.text('点我')));
    await tester.pump(const Duration(milliseconds: 40));
    // Interrupt mid-flight with cancel
    await gesture.cancel();
    await tester.pumpAndSettle();

    await tester.tap(find.text('点我'));
    await tester.pumpAndSettle();
    expect(tapped, 1);
  });

  testWidgets('InkShimmerList renders animated skeleton placeholders',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: InkShimmerList(itemCount: 3)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(InkShimmerList), findsOneWidget);
  });

  testWidgets('FloatingTabBar uses bundled Material Icons instead of Cupertino',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: FloatingTabBar(
            selectedIndex: 0,
            onSelect: (_) {},
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
    expect(find.byIcon(Icons.translate_rounded), findsOneWidget);
    expect(find.byIcon(Icons.terminal_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
  });
}
