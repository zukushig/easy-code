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
}
