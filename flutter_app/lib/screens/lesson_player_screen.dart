import 'package:material_ui/material_ui.dart';
import '../data/review_scheduler.dart';
import '../models/lesson_v2_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_motion.dart';

/// 5 步微课播放器：直觉引入 -> 先猜后讲 -> 常见陷阱 -> 动手微练 -> FSRS 复习评分。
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
  int? _selectedOption;
  int _revealedHints = 0;
  bool _showAnswer = false;

  void _goTo(int next) {
    setState(() => _step = next.clamp(0, _stepLabels.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final lesson = widget.lesson;
    final progress = (_step + 1) / _stepLabels.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title, overflow: TextOverflow.ellipsis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Semantics(
            label: '微课进度',
            value: '第 ${_step + 1} 步，共 ${_stepLabels.length} 步：${_stepLabels[_step]}',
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
                      label: Text(_stepLabels[i],
                          style: const TextStyle(fontSize: 12)),
                      visualDensity: VisualDensity.compact,
                      shape: const StadiumBorder(),
                      onSelected: (_) => _goTo(i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: widget.reduceMotion
                ? InkWeaveTokens.reducedDuration
                : InkWeaveTokens.snappyDuration,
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
                style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                child: const Text('上一步'),
              ),
              if (_step < _stepLabels.length - 1)
                FilledButton(
                  onPressed: () => _goTo(_step + 1),
                  style: FilledButton.styleFrom(shape: const StadiumBorder()),
                  child: const Text('下一步'),
                )
              else
                FilledButton(
                  onPressed: () => Navigator.maybePop(context),
                  style: FilledButton.styleFrom(shape: const StadiumBorder()),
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
      ColorScheme scheme, TextTheme textTheme, LessonV2 lesson) {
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF16181D),
              borderRadius: BorderRadius.circular(InkWeaveTokens.radiusSmall),
            ),
            child: Text(
              lesson.predict.code,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: Color(0xFFF5F5F7),
              ),
            ),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: _selectedOption == i
                        ? scheme.surfaceContainerHighest
                        : scheme.surface,
                    borderRadius:
                        BorderRadius.circular(InkWeaveTokens.radiusSmall),
                    border: Border.all(
                      color: _selectedOption == i
                          ? (lesson.predict.options[i].isCorrect
                              ? const Color(0xFF248A3D)
                              : const Color(0xFFFF3B30))
                          : scheme.outline.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    lesson.predict.options[i].label,
                    style: textTheme.bodyMedium,
                  ),
                ),
              ),
              ),
            ),
          if (chosen != null) ...[
            const SizedBox(height: 6),
            Text(
              chosen.isCorrect ? '✅ 答对了！${chosen.feedback}' : '❌ 再想想：${chosen.feedback}',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurface),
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
      ColorScheme scheme, TextTheme textTheme, LessonV2 lesson) {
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF16181D),
              borderRadius: BorderRadius.circular(InkWeaveTokens.radiusSmall),
            ),
            child: Text(
              lesson.drill.starterCode,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: Color(0xFFF5F5F7),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('期望输出：${lesson.drill.expectedOutput.trim()}',
              style: textTheme.bodySmall),
          for (int i = 0; i < _revealedHints && i < hints.length; i++) ...[
            const SizedBox(height: 6),
            Text('提示 ${i + 1}：${hints[i]}', style: textTheme.bodySmall),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              if (_revealedHints < hints.length)
                OutlinedButton(
                  onPressed: () => setState(() => _revealedHints += 1),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                  child: Text('解锁提示 ${_revealedHints + 1}'),
                ),
              if (widget.onOpenWorkbench != null)
                FilledButton(
                  onPressed: widget.onOpenWorkbench,
                  style: FilledButton.styleFrom(shape: const StadiumBorder()),
                  child: const Text('去工作台练手'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(
      ColorScheme scheme, TextTheme textTheme, LessonV2 lesson) =>
      GroupedCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FSRS 最小自测卡', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            Text(lesson.review.question, style: textTheme.bodyLarge),
            const SizedBox(height: 12),
            if (!_showAnswer)
              OutlinedButton(
                onPressed: () => setState(() => _showAnswer = true),
                style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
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
                            shape: const StadiumBorder()),
                        child: Text(g.$2),
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      );
}
