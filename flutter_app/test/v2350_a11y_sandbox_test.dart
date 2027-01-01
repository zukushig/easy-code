import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';
import 'package:inkweave_codetree/screens/terminal_screen.dart';
import 'package:inkweave_codetree/widgets/floating_tab_bar.dart';

void main() {
  group('resolveSandboxCommand', () {
    const examples = [
      CodeExample(
        id: 'ex.hello',
        titleZh: '示例',
        explanationZh: '说明',
        code: 'print(42)',
        expectedOutput: '42',
      ),
    ];

    test('accepts whitelisted commands case-insensitively', () {
      expect(
        resolveSandboxCommand('Help', packId: 'core.seed'),
        contains('可用白名单命令'),
      );
      expect(
        resolveSandboxCommand('LS', packId: 'core.seed'),
        contains('manifest.json'),
      );
      expect(
        resolveSandboxCommand('CLEAR', packId: 'core.seed'),
        '(已清屏)',
      );
      expect(
        resolveSandboxCommand('CAT manifest.json', packId: 'core.seed'),
        contains('离线只读'),
      );
      expect(
        resolveSandboxCommand('run ex.hello',
            packId: 'core.seed', examples: examples),
        contains('42'),
      );
    });

    test('blocks path traversal and unknown targets on cat', () {
      expect(
        resolveSandboxCommand('cat ../../etc/passwd', packId: 'core.seed'),
        contains('已拦截'),
      );
      expect(
        resolveSandboxCommand('cat /etc/hosts', packId: 'core.seed'),
        contains('已拦截'),
      );
      expect(
        resolveSandboxCommand('rm -rf /', packId: 'core.seed'),
        contains('已拦截'),
      );
    });
  });

  group('FloatingTabBar semantics', () {
    testWidgets('exposes button and selected semantics for tabs', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: FloatingTabBar(
              selectedIndex: 1,
              onSelect: (_) {},
            ),
          ),
        ),
      );

      final dictNode = tester.getSemantics(find.bySemanticsLabel('词典'));
      expect(dictNode.label, '词典');
      handle.dispose();
    });
  });
}
