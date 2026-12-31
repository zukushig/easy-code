import 'package:flutter/material.dart';
import '../data/bundled_assets.dart';
import '../data/github_easy_code_repo.dart';
import '../data/seed_data.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.darkTheme,
    required this.reduceMotion,
    required this.masteredCount,
    required this.bookmarkedTopicCount,
    required this.bookmarkedTermCount,
    required this.dailyGoal,
    required this.onSetDailyGoal,
    required this.onToggleDarkTheme,
    required this.onToggleReduceMotion,
    required this.onOpenHotspots,
    required this.onOpenCatalog,
    required this.onResetProgress,
    this.activePackTitle,
    this.totalTopicCount,
  });

  final bool darkTheme;
  final bool reduceMotion;
  final int masteredCount;
  final int bookmarkedTopicCount;
  final int bookmarkedTermCount;
  final int dailyGoal;
  final ValueChanged<int> onSetDailyGoal;
  final ValueChanged<bool> onToggleDarkTheme;
  final ValueChanged<bool> onToggleReduceMotion;
  final VoidCallback onOpenHotspots;
  final VoidCallback onOpenCatalog;
  final VoidCallback onResetProgress;
  final String? activePackTitle;
  final int? totalTopicCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final destructive =
        darkTheme ? InkWeaveTokens.darkError : InkWeaveTokens.lightError;
    final goalProgress =
        (masteredCount / dailyGoal.clamp(1, 99)).clamp(0.0, 1.0);
    final packTitle = activePackTitle ?? SeedData.activePackTitle;
    final topicTotal = totalTopicCount ?? SeedData.topics.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        InkWeaveTokens.groupedInset,
        16,
        InkWeaveTokens.groupedInset,
        InkWeaveTokens.scrollBottomClearance,
      ),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    BundledAssets.icon192,
                    width: InkWeaveTokens.minTouch,
                    height: InkWeaveTokens.minTouch,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: InkWeaveTokens.minTouch,
                      height: InkWeaveTokens.minTouch,
                      color: scheme.primary,
                      alignment: Alignment.center,
                      child: Text(
                        '墨',
                        style: textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('我的', style: textTheme.displayLarge),
                    Text(InkWeaveTokens.brandName, style: textTheme.bodySmall),
                  ],
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(InkWeaveTokens.radiusPill),
              ),
              child: Text(
                InkWeaveTokens.documentVersion,
                style: textTheme.labelSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GroupedCard(
          child: Column(
            children: [
              _MetricRow(
                label: '已掌握节点',
                value: '$masteredCount / $topicTotal',
              ),
              const GroupedSeparator(),
              _MetricRow(
                label: '当前知识包',
                value: packTitle,
              ),
              const GroupedSeparator(),
              _MetricRow(
                label: '收藏统计',
                value: '$bookmarkedTopicCount 节点 · $bookmarkedTermCount 术语',
              ),
              const GroupedSeparator(),
              const _MetricRow(
                label: '上游仓库',
                value: 'zukushig/easy-code',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GroupedCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('每日学习目标', style: textTheme.titleMedium),
                  Text(
                    masteredCount >= dailyGoal
                        ? '已达成'
                        : '$masteredCount / $dailyGoal 节点',
                    style: textTheme.labelSmall,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(InkWeaveTokens.radiusPill),
                child: LinearProgressIndicator(
                  value: goalProgress,
                  minHeight: 6,
                  color: scheme.primary,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final g in const [3, 5, 8, 12])
                    FilterChip(
                      selected: dailyGoal == g,
                      label: Text('$g 节点'),
                      shape: const StadiumBorder(),
                      onSelected: (_) => onSetDailyGoal(g),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GroupedCard(
          child: Column(
            children: [
              SwitchListTile(
                title: Text('玄墨深色主题', style: textTheme.bodyLarge),
                subtitle: Text('切换浅色分组底色与 OLED 纯黑', style: textTheme.bodySmall),
                value: darkTheme,
                onChanged: onToggleDarkTheme,
              ),
              const GroupedSeparator(),
              SwitchListTile(
                title: Text('减弱动效', style: textTheme.bodyLarge),
                subtitle: Text('降低页面与悬浮栏切换动画', style: textTheme.bodySmall),
                value: reduceMotion,
                onChanged: onToggleReduceMotion,
              ),
              const GroupedSeparator(),
              ListTile(
                title: Text('离线知识包目录', style: textTheme.bodyLarge),
                subtitle: Text(
                  '从 GitHub 拉取并切换学习包（当前：$packTitle）',
                  style: textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: onOpenCatalog,
              ),
              const GroupedSeparator(),
              ListTile(
                title: Text('联网科技热点', style: textTheme.bodyLarge),
                subtitle: Text(
                  GitHubEasyCodeRepo.techHotspotsUrl,
                  style: textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: onOpenHotspots,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GroupedCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('关于', style: textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                '${InkWeaveTokens.brandName} ${InkWeaveTokens.documentVersion}（Flutter 跨端重构版）',
                style: textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 4),
              Text(
                '知识库与热点统一从 ${GitHubEasyCodeRepo.repoUrl} 拉取，支持 ETag 增量更新与离线兜底。',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('重置进度？'),
                      content: const Text('这会将已掌握节点清零，收藏记录会保留。'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('取消'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            onResetProgress();
                          },
                          child: Text('确认重置', style: TextStyle(color: destructive)),
                        ),
                      ],
                    ),
                  );
                },
                child: Text('重置已掌握进度', style: TextStyle(color: destructive)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textTheme.bodyMedium),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
