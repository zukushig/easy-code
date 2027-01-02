import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../data/app_update_service.dart';
import '../data/bundled_assets.dart';
import '../data/github_easy_code_repo.dart';
import '../data/seed_data.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_motion.dart';
import '../widgets/text_input_dialog.dart';

String _formatReleaseNotes(String raw) {
  final lines = raw.replaceAll('\r\n', '\n').split('\n');
  final kept = <String>[];
  bool seenHeader = false;
  for (final line in lines) {
    final t = line.trim();
    if (t.startsWith('## ')) {
      if (seenHeader) break;
      seenHeader = true;
      continue;
    }
    if (t.isEmpty && kept.isEmpty) continue;
    final clean = t
        .replaceFirst(RegExp(r'^#{1,4}\s+'), '')
        .replaceAll('**', '')
        .replaceAll('`', '');
    kept.add(clean);
  }
  final out = kept.join('\n').trim();
  return out.isEmpty ? raw.trim() : out;
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.darkTheme,
    required this.reduceMotion,
    required this.masteredCount,
    required this.bookmarkedTopicCount,
    required this.bookmarkedTermCount,
    required this.dailyGoal,
    this.dailyStudiedCount = 0,
    required this.onSetDailyGoal,
    required this.onToggleDarkTheme,
    required this.onToggleReduceMotion,
    required this.onOpenHotspots,
    required this.onOpenCatalog,
    required this.onResetProgress,
    this.activePackTitle,
    this.totalTopicCount,
    this.onClearCaches,
    this.onExportBackup,
    this.onImportBackup,
    this.autoCheckUpdate = true,
    this.onToggleAutoCheckUpdate,
    this.latestRelease,
    this.hasUpdate = false,
    this.checkingUpdate = false,
    this.onCheckUpdate,
    this.onDownloadApk,
    this.onOpenReleasePage,
  });

  final bool darkTheme;
  final bool reduceMotion;
  final int masteredCount;
  final int bookmarkedTopicCount;
  final int bookmarkedTermCount;
  final int dailyGoal;
  final int dailyStudiedCount;
  final ValueChanged<int> onSetDailyGoal;
  final ValueChanged<bool> onToggleDarkTheme;
  final ValueChanged<bool> onToggleReduceMotion;
  final VoidCallback onOpenHotspots;
  final VoidCallback onOpenCatalog;
  final VoidCallback onResetProgress;
  final String? activePackTitle;
  final int? totalTopicCount;
  final VoidCallback? onClearCaches;
  final String Function()? onExportBackup;
  final Future<bool> Function(String raw)? onImportBackup;
  final bool autoCheckUpdate;
  final ValueChanged<bool>? onToggleAutoCheckUpdate;
  final AppReleaseInfo? latestRelease;
  final bool hasUpdate;
  final bool checkingUpdate;
  final VoidCallback? onCheckUpdate;
  final ValueChanged<AppReleaseAsset>? onDownloadApk;
  final ValueChanged<String>? onOpenReleasePage;

  /// 弹出版本更新说明与 APK 分包下载选择抽屉。
  static Future<void> showUpdateSheet(
    BuildContext context, {
    required AppReleaseInfo release,
    required ValueChanged<AppReleaseAsset> onDownloadApk,
    VoidCallback? onOpenReleasePage,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        final textTheme = Theme.of(ctx).textTheme;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.82,
          ),
          decoration: BoxDecoration(
            color: Theme.of(ctx).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(InkWeaveTokens.radiusLarge),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '发现新版本 ${release.tagName}',
                            style: textTheme.titleMedium,
                          ),
                          Text(
                            '当前 ${InkWeaveTokens.documentVersion} · 点击对应安装包拉取下载',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: '关闭',
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    if (release.body.isNotEmpty) ...[
                      GroupedCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('更新内容', style: textTheme.titleSmall),
                            const SizedBox(height: 6),
                            SelectableText(
                              _formatReleaseNotes(release.body),
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (release.apkAssets.isNotEmpty)
                      GroupedCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (var i = 0; i < release.apkAssets.length; i++) ...[
                              if (i > 0) const GroupedSeparator(),
                              ListTile(
                                title: Text(
                                  release.apkAssets[i].abiLabel,
                                  style: textTheme.bodyLarge,
                                ),
                                subtitle: Text(
                                  [
                                    release.apkAssets[i].name,
                                    if (release.apkAssets[i].sizeLabel.isNotEmpty)
                                      release.apkAssets[i].sizeLabel,
                                  ].join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall,
                                ),
                                trailing: const Icon(
                                  Icons.download_rounded,
                                  size: 20,
                                ),
                                onTap: () {
                                  Navigator.of(ctx).pop();
                                  onDownloadApk(release.apkAssets[i]);
                                },
                              ),
                            ],
                          ],
                        ),
                      )
                    else if (onOpenReleasePage != null)
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            onOpenReleasePage();
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, InkWeaveTokens.minTouch),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.open_in_new, size: 17),
                          label: const Text('前往 Release 页面下载'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final destructive =
        darkTheme ? InkWeaveTokens.darkError : InkWeaveTokens.lightError;
    final goal = dailyGoal.clamp(1, 99);
    final goalProgress = (dailyStudiedCount / goal).clamp(0.0, 1.0);
    final packTitle = activePackTitle ?? SeedData.activePackTitle;
    final topicTotal = totalTopicCount ?? SeedData.topics.length;

    return ListView(
      physics: inkBounceScrollPhysics,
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
            Expanded(
              child: Row(
                children: [
                Container(
                  width: InkWeaveTokens.minTouch,
                  height: InkWeaveTokens.minTouch,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.7),
                      width: 0.75,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11.25),
                    child: Image.asset(
                      BundledAssets.brandIcon192(Theme.of(context).brightness),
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
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '我的',
                        style: textTheme.displayLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        InkWeaveTokens.brandName,
                        style: textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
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
                  Expanded(
                    child: Text(
                      '每日学习目标',
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dailyStudiedCount >= goal
                        ? '已达成'
                        : '$dailyStudiedCount / $goal 节点',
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
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final g in const [3, 5, 8, 12])
                    FilterChip(
                      selected: dailyGoal == g,
                      label: Text('$g 节点'),
                      visualDensity: VisualDensity.compact,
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
                  '离线快照 · 联网自动拉取最新热点',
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
          child: Column(
            children: [
              ListTile(
                title: Text('导出学习备份', style: textTheme.bodyLarge),
                subtitle: Text('复制 JSON 至剪贴板（默认不含明文 API Key）',
                    style: textTheme.bodySmall),
                trailing: const Icon(Icons.copy_rounded, size: 20),
                onTap: onExportBackup == null
                    ? null
                    : () async {
                        final jsonStr = onExportBackup!();
                        await Clipboard.setData(ClipboardData(text: jsonStr));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('已复制学习备份 JSON 到剪贴板'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
              ),
              const GroupedSeparator(),
              ListTile(
                title: Text('导入学习备份', style: textTheme.bodyLarge),
                subtitle:
                    Text('粘贴备份 JSON 恢复进度、收藏与笔记', style: textTheme.bodySmall),
                trailing: const Icon(Icons.download_rounded, size: 20),
                onTap: onImportBackup == null
                    ? null
                    : () => _showImportDialog(context, onImportBackup!),
              ),
              const GroupedSeparator(),
              ListTile(
                title: Text('清理离线缓存', style: textTheme.bodyLarge),
                subtitle:
                    Text('仅清理热点/目录/下载包缓存，保留进度与笔记', style: textTheme.bodySmall),
                trailing:
                    const Icon(Icons.cleaning_services_outlined, size: 20),
                onTap: onClearCaches == null
                    ? null
                    : () {
                        showDialog<void>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('清理离线缓存？'),
                            content: const Text(
                                '这会清理热点、目录与远端知识包缓存，学习进度、收藏与笔记会完整保留。'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('取消'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  onClearCaches!();
                                },
                                child: const Text('确认清理'),
                              ),
                            ],
                          ),
                        );
                      },
              ),
            ],
          ),
        ),
        if (onCheckUpdate != null || onToggleAutoCheckUpdate != null) ...[
          const SizedBox(height: 16),
          GroupedCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (onToggleAutoCheckUpdate != null) ...[
                  SwitchListTile(
                    title: Text('自动检测更新', style: textTheme.bodyLarge),
                    subtitle: Text(
                      '启动时检查新版本（每 24 小时）',
                      style: textTheme.bodySmall,
                    ),
                    value: autoCheckUpdate,
                    onChanged: onToggleAutoCheckUpdate,
                  ),
                  if (onCheckUpdate != null) const GroupedSeparator(),
                ],
                if (onCheckUpdate != null)
                  ListTile(
                    title: Text('检查更新', style: textTheme.bodyLarge),
                    subtitle: Text(
                      checkingUpdate
                          ? '正在检查 GitHub Release…'
                          : (hasUpdate && latestRelease != null
                              ? '发现新版本 ${latestRelease!.tagName}（点击拉取 APK）'
                              : '点击检查新版本'),
                      style: textTheme.bodySmall?.copyWith(
                        color: hasUpdate
                            ? (darkTheme
                                ? InkWeaveTokens.darkError
                                : InkWeaveTokens.lightError)
                            : null,
                      ),
                    ),
                    trailing: checkingUpdate
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Badge(
                            isLabelVisible: hasUpdate,
                            child: const Icon(
                              Icons.system_update_outlined,
                              size: 20,
                            ),
                          ),
                    onTap: checkingUpdate
                        ? null
                        : () {
                            if (hasUpdate &&
                                latestRelease != null &&
                                onDownloadApk != null) {
                              ProfileScreen.showUpdateSheet(
                                context,
                                release: latestRelease!,
                                onDownloadApk: onDownloadApk!,
                                onOpenReleasePage: onOpenReleasePage == null
                                    ? null
                                    : () => onOpenReleasePage!(
                                          latestRelease!.htmlUrl,
                                        ),
                              );
                            } else {
                              onCheckUpdate!();
                            }
                          },
                  ),
              ],
            ),
          ),
        ],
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
            ],
          ),
        ),
        const SizedBox(height: 16),
        GroupedCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            title: Text(
              '重置已掌握进度',
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: destructive),
            ),
            onTap: () {
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('重置进度？'),
                  content: const Text('这会将已掌握节点清零，收藏记录与笔记会保留。'),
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
                      child: Text('确认重置',
                          style: TextStyle(color: destructive)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showImportDialog(
    BuildContext context,
    Future<bool> Function(String raw) onImport,
  ) async {
    final submitted = await showDialog<String>(
      context: context,
      builder: (_) => const TextInputDialog(
        title: '导入学习备份 JSON',
        hintText: '在此粘贴由「导出学习备份」生成的 JSON',
        confirmLabel: '导入',
        maxLines: 8,
      ),
    );
    if (submitted == null || submitted.isEmpty) return;
    final ok = await onImport(submitted);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? '已成功恢复学习备份' : '备份 JSON 格式无效，未修改现有数据'),
        behavior: SnackBarBehavior.floating,
      ),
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
