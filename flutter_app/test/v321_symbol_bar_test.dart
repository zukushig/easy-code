import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inkweave_codetree/widgets/code_symbol_bar.dart';

void main() {
  test('CodeSymbolBar.applyKey inserts paired brackets with caret inside', () {
    const start = TextEditingValue(
      text: 'print',
      selection: TextSelection.collapsed(offset: 5),
    );
    final res = CodeSymbolBar.applyKey(start, '(', closing: ')');
    expect(res.text, 'print()');
    expect(res.selection.baseOffset, 6);
  });

  test('CodeSymbolBar.applyKey wraps selected text in quotes', () {
    const start = TextEditingValue(
      text: 'print(hello)',
      selection: TextSelection(baseOffset: 6, extentOffset: 11),
    );
    final res = CodeSymbolBar.applyKey(start, '"', closing: '"');
    expect(res.text, 'print("hello")');
    expect(res.selection.baseOffset, 13);
  });

  test('CodeSymbolBar.applyKey handles Tab indent and backspace', () {
    const empty = TextEditingValue(
      text: '',
      selection: TextSelection.collapsed(offset: 0),
    );
    final indented = CodeSymbolBar.applyKey(empty, '\t', indent: '  ');
    expect(indented.text, '  ');
    expect(indented.selection.baseOffset, 2);

    final erased = CodeSymbolBar.applyKey(indented, '\b');
    expect(erased.text, ' ');
    expect(erased.selection.baseOffset, 1);
  });

  test('CodeSymbolBar.applyKey preserves leading indent on newline', () {
    const start = TextEditingValue(
      text: 'if True:\n    x = 1',
      selection: TextSelection.collapsed(offset: 18),
    );
    final res = CodeSymbolBar.applyKey(start, '\n');
    expect(res.text, 'if True:\n    x = 1\n    ');
    expect(res.selection.baseOffset, 23);
  });

  testWidgets('CodeSymbolBar tapping key inserts text and meets 48dp height',
      (tester) async {
    final ctrl = TextEditingController(text: 'fn');
    final focus = FocusNode();
    addTearDown(ctrl.dispose);
    addTearDown(focus.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CodeSymbolBar(
            controller: ctrl,
            focusNode: focus,
          ),
        ),
      ),
    );

    final pairFinder = find.text('()');
    expect(pairFinder, findsOneWidget);
    final barSize = tester.getSize(find.byType(CodeSymbolBar));
    expect(barSize.height, greaterThanOrEqualTo(48.0));

    await tester.tap(pairFinder);
    await tester.pump();
    expect(ctrl.text, 'fn()');
    expect(ctrl.selection.baseOffset, 3);
  });

  test('CodeSymbolBar.applyKey handles newline at offset 0 when text starts with newline', () {
    const start = TextEditingValue(
      text: '\nabc',
      selection: TextSelection.collapsed(offset: 0),
    );
    final res = CodeSymbolBar.applyKey(start, '\n');
    expect(res.text, '\n\nabc');
    expect(res.selection.baseOffset, 1);
  });
}
