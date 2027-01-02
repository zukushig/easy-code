import 'package:material_ui/material_ui.dart';
import '../theme/ink_weave_tokens.dart';

/// 由弹窗自身生命周期持有 `TextEditingController` 的文本输入对话框。
/// 避免 `showDialog` 返回后立刻 `dispose()` 与关闭动画冲突（"used after being disposed"）。
class TextInputDialog extends StatefulWidget {
  const TextInputDialog({
    super.key,
    required this.title,
    required this.hintText,
    this.helperText,
    this.confirmLabel = '确定',
    this.initialValue = '',
    this.maxLines = 1,
    this.keyboardType,
  });

  final String title;
  final String hintText;
  final String? helperText;
  final String confirmLabel;
  final String initialValue;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  State<TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<TextInputDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(InkWeaveTokens.radiusSmall);
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: TextField(
          controller: _controller,
          maxLines: widget.maxLines,
          keyboardType: widget.keyboardType,
          cursorColor: scheme.primary,
          decoration: InputDecoration(
            hintText: widget.hintText,
            helperText: widget.helperText,
            helperMaxLines: 2,
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: scheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: scheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: scheme.primary, width: 1.5),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
