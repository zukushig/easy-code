import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:val_highlight/languages/bash.dart';
import 'package:val_highlight/languages/dart.dart';
import 'package:val_highlight/languages/go.dart';
import 'package:val_highlight/languages/java.dart';
import 'package:val_highlight/languages/javascript.dart';
import 'package:val_highlight/languages/json.dart';
import 'package:val_highlight/languages/kotlin.dart';
import 'package:val_highlight/languages/python.dart';
import 'package:val_highlight/languages/rust.dart';
import 'package:val_highlight/languages/sql.dart';
import 'package:val_highlight/languages/typescript.dart';
import 'package:val_highlight/themes/dark.dart';
import 'package:val_highlight_flutter/val_highlight_flutter.dart';
import '../theme/ink_weave_tokens.dart';

/// 统一深色代码块组件（AI 回答、词典示例与微课共用）。
/// 使用 `InkWeaveTokens.terminalBg` 与 `val_highlight_flutter` 语法高亮，
/// 提供语言标签、一键复制与可选「去工作台」动作，避免硬编码色值。
class InkCodeBlock extends StatefulWidget {
  const InkCodeBlock({
    super.key,
    required this.code,
    this.language = '',
    this.highlight = true,
    this.onOpenInWorkbench,
    this.onCopied,
  });

  final String code;
  final String language;
  final bool highlight;
  final VoidCallback? onOpenInWorkbench;
  final VoidCallback? onCopied;

  static Grammar? resolveGrammar(String rawLang) {
    return switch (rawLang.trim().toLowerCase()) {
      'python' || 'py' => pythonLanguage,
      'javascript' || 'js' => javascriptLanguage,
      'typescript' || 'ts' => typescriptLanguage,
      'kotlin' || 'kt' => kotlinLanguage,
      'dart' => dartLanguage,
      'go' || 'golang' => goLanguage,
      'rust' || 'rs' => rustLanguage,
      'sql' => sqlLanguage,
      'bash' || 'sh' || 'shell' || 'zsh' => bashLanguage,
      'java' => javaLanguage,
      'json' => jsonLanguage,
      _ => null,
    };
  }

  @override
  State<InkCodeBlock> createState() => _InkCodeBlockState();
}

class _InkCodeBlockState extends State<InkCodeBlock> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    widget.onCopied?.call();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final langLabel = widget.language.trim().isEmpty
        ? 'code'
        : widget.language.trim().toLowerCase();
    final grammar = InkCodeBlock.resolveGrammar(widget.language);
    final trimmedCode = widget.code.replaceFirst(RegExp(r'\n+$'), '');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: InkWeaveTokens.terminalBg,
        borderRadius: BorderRadius.circular(InkWeaveTokens.radiusSmall),
        border: Border.all(
          color: InkWeaveTokens.terminalLine,
          width: InkWeaveTokens.separatorWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: const BoxDecoration(
              color: InkWeaveTokens.terminalBgSecondary,
              border: Border(
                bottom: BorderSide(
                  color: InkWeaveTokens.terminalLine,
                  width: InkWeaveTokens.separatorWidth,
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  langLabel,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: InkWeaveTokens.terminalDim,
                  ),
                ),
                const Spacer(),
                if (widget.onOpenInWorkbench != null)
                  _HeaderActionButton(
                    icon: Icons.play_arrow_rounded,
                    label: '工作台',
                    onTap: widget.onOpenInWorkbench!,
                  ),
                _HeaderActionButton(
                  icon: _copied ? Icons.check_rounded : Icons.content_copy_rounded,
                  label: _copied ? '已复制' : '复制',
                  onTap: _copy,
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: widget.highlight && grammar != null
                ? SelectionArea(
                    child: CodeView(
                      trimmedCode,
                      language: grammar,
                      theme: darkTheme,
                      padding: EdgeInsets.zero,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        height: 1.55,
                      ),
                    ),
                  )
                : SelectableText(
                    trimmedCode,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      height: 1.55,
                      color: InkWeaveTokens.terminalFg,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: InkWeaveTokens.terminalDim),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: InkWeaveTokens.terminalFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
