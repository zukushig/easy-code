import 'package:material_ui/material_ui.dart';
import '../data/review_scheduler.dart';
import '../models/lesson_v2_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_code_block.dart';
import '../widgets/ink_motion.dart';

/// 5 步微课播放器：直觉引入 -> 先猜后讲 -> 常见陷阱 -> 动手微练 -> 间隔复习自测。
class LessonPlayerScreen extends StatefulWidget {
  const LessonPlayerScreen({
    super.key,
    required this.lesson,
    this.onRateReview,
    this.onOpenWorkbench,
    this.reduceMotion = false,
  });

  final LessonV2 lesson;
  final void Function(String topicId, ReviewGrade grade)? onRateReview;
  final VoidCallback? onOpenWorkbench;
  final bool reduceMotion;

  @override
  State<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends State<LessonPlayerScreen> {
  static const _stepLabels = ['引入', '猜输出', '陷阱', '微练', '自测'];

  int _step = 0;
  int _prevStep = 0;
  int? _selectedOption;
  int _revealedHints = 0;
  bool _showAnswer = false;

  void _goTo(int next) {
    final clamped = next.clamp(0, _stepLabels.length - 1);
    if (clamped == _step) return;
    setState(() {
      _prevStep = _step;
      _step = clamped;
    });
  }

  String _previewInterval(ReviewGrade grade) {
    final preview = ReviewScheduler.schedule(
      topicId: widget.lesson.id,
      grade: grade,
    );
    final minutes = preview.dueAt.difference(preview.lastReviewedAt).inMinutes;
    if (minutes < 1440) {
      final hours = (minutes / 60).round();
      return '${hours}h';
    }
    final days = minutes / 1440;
    return days == days.roundToDouble()
        ? '${days.toInt()}d'
        : '${days.toStringAsFixed(1)}d';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final lesson = widget.lesson;
    final progress = (_step + 1) / _stepLabels.length;
    final noMotion = widget.reduceMotion ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final movingForward = _step >= _prevStep;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title, overflow: TextOverflow.ellipsis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Semantics(
            label: '微课进度',
            value:
                '第 ${_step + 1} 步，共 ${_stepLabels.length} 步：${_stepLabels[_step]}',
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 3,
              color: scheme.primary,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ),
      ),
      body: ListView(
        physics: inkBounceScrollPhysics,
        padding: const EdgeInsets.all(InkWeaveTokens.groupedInset),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < _stepLabels.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      selected: i == _step,
                      label: Text(
                        _stepLabels[i],
                        style: const TextStyle(fontSize: 12),
                      ),
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => _goTo(i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: noMotion
                ? InkWeaveTokens.reducedDuration
                : InkWeaveTokens.snappyDuration,
            transitionBuilder: (child, animation) {
              if (noMotion) {
                return FadeTransition(opacity: animation, child: child);
              }
              final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              );
              final beginX = movingForward ? 0.05 : -0.05;
              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(beginX, 0),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<int>(_step),
              child: switch (_step) {
                0 => _buildHookCard(textTheme, lesson),
                1 => _buildPredictCard(scheme, textTheme, lesson),
                2 => _buildPitfallCard(textTheme, lesson),
                3 => _buildDrillCard(scheme, textTheme, lesson),
                _ => _buildReviewCard(scheme, textTheme, lesson),
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _step > 0 ? () => _goTo(_step - 1) : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, InkWeaveTokens.minTouch),
                  shape: const StadiumBorder(),
                ),
                child: const Text('上一步'),
              ),
              if (_step < _stepLabels.length - 1)
                FilledButton(
                  onPressed: () => _goTo(_step + 1),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, InkWeaveTokens.minTouch),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('下一步'),
                )
              else
                FilledButton(
                  onPressed: () => Navigator.maybePop(context),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, InkWeaveTokens.minTouch),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('完成本课'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHookCard(TextTheme textTheme, LessonV2 lesson) => GroupedCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('直觉引入', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Text(lesson.hook, style: textTheme.bodyLarge),
          ],
        ),
      );

  Widget _buildPredictCard(
    ColorScheme scheme,
    TextTheme textTheme,
    LessonV2 lesson,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final successColor =
        isDark ? InkWeaveTokens.darkSuccess : InkWeaveTokens.lightSuccess;
    final errorColor =
        isDark ? InkWeaveTokens.darkError : InkWeaveTokens.lightError;
    final chosen = (_selectedOption != null &&
            _selectedOption! >= 0 &&
            _selectedOption! < lesson.predict.options.length)
        ? lesson.predict.options[_selectedOption!]
        : null;
    return GroupedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('先猜后讲：这段代码会输出什么？', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          InkCodeBlock(
            code: lesson.predict.code,
            language: lesson.drill.language,
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < lesson.predict.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                button: true,
                selected: _selectedOption == i,
                label: '选项 ${i + 1}：${lesson.predict.options[i].label}',
                child: BouncyPressable(
                  reduceMotion: widget.reduceMotion,
                  onTap: () => setState(() => _selectedOption = i),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(
                      minHeight: InkWeaveTokens.minTouch,
                    ),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _selectedOption == i
                          ? scheme.surfaceContainerHighest
                          : scheme.surface,
                      borderRadius: BorderRadius.circular(
                        InkWeaveTokens.radiusSmall,
                      ),
                      border: Border.all(
                        color: _selectedOption == i
                            ? (lesson.predict.options[i].isCorrect
                                ? successColor
                                : errorColor)
                            : scheme.outline.withValues(alpha: 0.4),
                        width: _selectedOption == i ? 1.2 : 0.6,
                      ),
                    ),
                    child: Text(
                      lesson.predict.options[i].label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (chosen != null) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  chosen.isCorrect
                      ? Icons.check_circle_outline_rounded
                      : Icons.error_outline_rounded,
                  size: 18,
                  color: chosen.isCorrect ? successColor : errorColor,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    chosen.isCorrect
                        ? '答对了：${chosen.feedback}'
                        : '再想想：${chosen.feedback}',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPitfallCard(TextTheme textTheme, LessonV2 lesson) => GroupedCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('常见陷阱', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Text(lesson.pitfall, style: textTheme.bodyLarge),
          ],
        ),
      );

  Widget _buildDrillCard(
    ColorScheme scheme,
    TextTheme textTheme,
    LessonV2 lesson,
  ) {
    final hints = lesson.drill.hints;
    return GroupedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('动手微练', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(lesson.drill.prompt, style: textTheme.bodyMedium),
          const SizedBox(height: 10),
          InkCodeBlock(
            code: lesson.drill.starterCode,
            language: lesson.drill.language,
            onOpenInWorkbench: widget.onOpenWorkbench,
          ),
          const SizedBox(height: 8),
          Text(
            '期望输出：${lesson.drill.expectedOutput.trim()}',
            style: textTheme.bodySmall,
          ),
          for (int i = 0; i < _revealedHints && i < hints.length; i++) ...[
            const SizedBox(height: 6),
            Text('提示 ${i + 1}：${hints[i]}', style: textTheme.bodySmall),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_revealedHints < hints.length)
                OutlinedButton(
                  onPressed: () => setState(() => _revealedHints += 1),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, InkWeaveTokens.minTouch),
                    shape: const StadiumBorder(),
                  ),
                  child: Text('解锁提示 ${_revealedHints + 1}'),
                ),
              if (widget.onOpenWorkbench != null)
                FilledButton(
                  onPressed: widget.onOpenWorkbench,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, InkWeaveTokens.minTouch),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('去工作台练手'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(
    ColorScheme scheme,
    TextTheme textTheme,
    LessonV2 lesson,
  ) =>
      GroupedCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('复习自测卡', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Text(lesson.review.question, style: textTheme.bodyLarge),
            const SizedBox(height: 12),
            if (!_showAnswer)
              OutlinedButton(
                onPressed: () => setState(() => _showAnswer = true),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, InkWeaveTokens.minTouch),
                  shape: const StadiumBorder(),
                ),
                child: const Text('显示参考答案'),
              )
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius:
                      BorderRadius.circular(InkWeaveTokens.radiusSmall),
                ),
                child: Text(lesson.review.answer, style: textTheme.bodyMedium),
              ),
              if (widget.onRateReview != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final g in const [
                      (ReviewGrade.again, '重学'),
                      (ReviewGrade.hard, '困难'),
                      (ReviewGrade.good, '良好'),
                      (ReviewGrade.easy, '简单'),
                    ])
                      OutlinedButton(
                        onPressed: () => widget.onRateReview!(lesson.id, g.$1),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(
                            InkWeaveTokens.minTouch,
                            InkWeaveTokens.minTouch,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              InkWeaveTokens.radiusTag,
                            ),
                          ),
                        ),
                        child: Text(
                          '${g.$2} · ${_previewInterval(g.$1)}',
                          style: textTheme.labelMedium,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      );
}
