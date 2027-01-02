import 'package:material_ui/material_ui.dart';

/// 手机端代码编辑专用虚拟符号栏（紧贴暗底编写区底部，配合系统键盘使用）：
/// - 支持 `Tab` 智能缩进（Python 4 空格，其他 2 空格）；
/// - 支持成对括号/引号自动补全与选中包裹（`()` / `[]` / `{}` / `""` / `''`）；
/// - 支持常用运算/分隔符号与一键退格/换行，点击后保持编辑区焦点不收起键盘。
class CodeSymbolBar extends StatelessWidget {
  const CodeSymbolBar({
    super.key,
    required this.controller,
    this.focusNode,
    this.onChanged,
    this.indent = '    ',
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final String indent;

  /// 纯函数：应用单个虚拟按键，便于单元测试覆盖边界情况。
  static TextEditingValue applyKey(
    TextEditingValue value,
    String insert, {
    String? closing,
    String indent = '    ',
  }) {
    final text = value.text;
    final sel = value.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final lo = start <= end ? start : end;
    final hi = start <= end ? end : start;

    if (insert == '\b') {
      if (lo != hi) {
        final next = text.replaceRange(lo, hi, '');
        return TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: lo),
        );
      }
      if (lo <= 0) return value;
      final next = text.replaceRange(lo - 1, lo, '');
      return TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: lo - 1),
      );
    }

    if (insert == '\n') {
      final prevNewline = lo > 0 ? text.lastIndexOf('\n', lo - 1) : -1;
      final currentLine = text.substring(prevNewline + 1, lo);
      final wsMatch = RegExp(r'^\s*').firstMatch(currentLine);
      final leadWs = wsMatch?.group(0) ?? '';
      final inserted = '\n$leadWs';
      final next = text.replaceRange(lo, hi, inserted);
      return TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: lo + inserted.length),
      );
    }

    if (insert == '\t') {
      final next = text.replaceRange(lo, hi, indent);
      return TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: lo + indent.length),
      );
    }

    if (closing != null && closing.isNotEmpty) {
      final selected = text.substring(lo, hi);
      final wrapped = '$insert$selected$closing';
      final next = text.replaceRange(lo, hi, wrapped);
      final caret = lo + insert.length + selected.length;
      return TextEditingValue(
        text: next,
        selection: selected.isEmpty
            ? TextSelection.collapsed(offset: lo + insert.length)
            : TextSelection.collapsed(offset: caret + closing.length),
      );
    }

    final next = text.replaceRange(lo, hi, insert);
    return TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: lo + insert.length),
    );
  }

  static const List<({String label, String insert, String? closing, String semantics})>
      _keys = [
    (label: 'Tab', insert: '\t', closing: null, semantics: '缩进'),
    (label: '()', insert: '(', closing: ')', semantics: '圆括号'),
    (label: '{}', insert: '{', closing: '}', semantics: '花括号'),
    (label: '[]', insert: '[', closing: ']', semantics: '方括号'),
    (label: '""', insert: '"', closing: '"', semantics: '双引号'),
    (label: "''", insert: "'", closing: "'", semantics: '单引号'),
    (label: ':', insert: ':', closing: null, semantics: '冒号'),
    (label: '=', insert: '=', closing: null, semantics: '等号'),
    (label: '==', insert: ' == ', closing: null, semantics: '等于比较'),
    (label: '!=', insert: ' != ', closing: null, semantics: '不等于'),
    (label: '_', insert: '_', closing: null, semantics: '下划线'),
    (label: ',', insert: ', ', closing: null, semantics: '逗号'),
    (label: '.', insert: '.', closing: null, semantics: '点号'),
    (label: ';', insert: ';', closing: null, semantics: '分号'),
    (label: '->', insert: ' -> ', closing: null, semantics: '箭头'),
    (label: '=>', insert: ' => ', closing: null, semantics: '胖箭头'),
    (label: '<', insert: '<', closing: null, semantics: '小于'),
    (label: '>', insert: '>', closing: null, semantics: '大于'),
    (label: '#', insert: '# ', closing: null, semantics: '注释'),
    (label: '↵', insert: '\n', closing: null, semantics: '换行'),
    (label: '⌫', insert: '\b', closing: null, semantics: '退格'),
  ];

  void _press(String insert, String? closing) {
    final next = applyKey(
      controller.value,
      insert,
      closing: closing,
      indent: indent,
    );
    controller.value = next;
    onChanged?.call(next.text);
    focusNode?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.only(top: 6),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFF262B33), width: 0.75),
        ),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _keys.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final k = _keys[index];
          return Semantics(
            button: true,
            label: '插入${k.semantics}',
            child: Material(
              color: const Color(0xFF21262D),
              borderRadius: BorderRadius.circular(7),
              child: InkWell(
                borderRadius: BorderRadius.circular(7),
                onTap: () => _press(k.insert, k.closing),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: const Color(0xFF30363D),
                      width: 0.75,
                    ),
                  ),
                  child: Text(
                    k.label,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE6EDF3),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
