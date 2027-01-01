import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../data/bundled_assets.dart';
import '../data/github_easy_code_repo.dart';
import '../data/local_store.dart';
import '../data/pack_catalog_service.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_motion.dart';
import '../widgets/text_input_dialog.dart';

class PackCatalogScreen extends StatefulWidget {
  const PackCatalogScreen({
    super.key,
    required this.activePackId,
    required this.onPackSelected,
    this.store,
  });

  final String activePackId;
  final ValueChanged<LoadedPackBundle> onPackSelected;
  final LocalStore? store;

  @override
  State<PackCatalogScreen> createState() => _PackCatalogScreenState();
}

class _PackCatalogScreenState extends State<PackCatalogScreen> {
  List<PackCatalogEntry> _packs = const [];
  String _query = '';
  String _selectedCategory = 'all';
  bool _loading = true;
  int _loadSeq = 0;
  String get _mirrorBaseUrl => widget.store?.repoMirrorBaseUrl ?? '';
  String? _downloadingPackId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _restoreCachedCatalog();
    _loadCatalog();
  }

  void _restoreCachedCatalog() {
    final raw = widget.store?.cachedCatalogJson;
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final cached = decoded
          .whereType<Map<String, dynamic>>()
          .map(PackCatalogEntry.fromJson)
          .where((p) => p.packId.isNotEmpty)
          .toList();
      if (cached.isNotEmpty) {
        _packs = cached;
        _loading = false;
        return;
      }
    } catch (_) {
      // 忽略损坏缓存
    }
    _loadBundledCatalog();
  }

  Future<void> _loadBundledCatalog() async {
    final bundled = await BundledAssets.loadCatalogIndex();
    if (!mounted || bundled.isEmpty || _packs.isNotEmpty) return;
    setState(() {
      _packs = bundled;
      _loading = false;
    });
  }

  Future<void> _loadCatalog() async {
    final seq = ++_loadSeq;
    setState(() {
      _loading = _packs.isEmpty;
      _error = null;
    });
    try {
      final list = await PackCatalogService.fetchCatalog(baseUrl: _mirrorBaseUrl);
      if (!mounted || seq != _loadSeq) return;
      widget.store?.setCachedCatalogJson(
        jsonEncode([
          for (final e in list)
            {
              'packId': e.packId,
              'title': {'zh-CN': e.titleZh},
              'category': e.category,
              'path': e.path,
              'counts': {
                'topics': e.topicCount,
                'terms': e.termCount,
                'examples': e.exampleCount,
              },
            },
        ]),
      );
      setState(() {
        _packs = list;
        _loading = false;
      });
    } catch (e) {
      final reason = describeCatalogError(e);
      final fallback = _packs.isEmpty
          ? await BundledAssets.loadCatalogIndex()
          : _packs;
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        if (_packs.isEmpty && fallback.isNotEmpty) {
          _packs = fallback;
        }
        _loading = false;
        _error = _packs.isEmpty
            ? '$reason，请重试或右上角配置镜像源。'
            : '刷新失败（$reason），当前展示本地离线目录。';
      });
    }
  }

  Future<void> _editMirrorUrl() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => TextInputDialog(
        title: '仓库镜像源（HTTPS）',
        initialValue: _mirrorBaseUrl,
        hintText: '留空使用默认：${GitHubEasyCodeRepo.rawBaseUrl}',
        confirmLabel: '保存并刷新',
      ),
    );
    if (result == null || !mounted) return;
    final trimmed = result.trim();
    if (trimmed.isNotEmpty && !GitHubEasyCodeRepo.isSafeHttpsUrl(trimmed)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('仅支持合法的 https:// 地址（不含账号信息）')),
      );
      return;
    }
    await widget.store?.setRepoMirrorBaseUrl(trimmed);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(trimmed.isEmpty ? '已恢复默认 GitHub 源' : '已保存镜像源并开始刷新')),
    );
    _loadCatalog();
  }

  Future<void> _selectPack(PackCatalogEntry entry) async {
    if (entry.packId == widget.activePackId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('当前已是该知识包，无需重复下载')),
      );
      return;
    }
    setState(() => _downloadingPackId = entry.packId);
    try {
      final bundle = await PackCatalogService.downloadPack(entry, baseUrl: _mirrorBaseUrl);
      if (!mounted) return;
      widget.onPackSelected(bundle);
      Navigator.pop(context);
    } on PackDownloadException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('下载「${entry.packId}」失败：${e.message}')),
      );
    } on ArgumentError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('下载已拒绝：${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('下载「${entry.packId}」失败：${describeCatalogError(e)}')),
      );
    } finally {
      if (mounted) setState(() => _downloadingPackId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final categories = [
      'all',
      ...(_packs.map((e) => e.category).toSet().toList()..sort()),
    ];
    final q = _query.trim().toLowerCase();
    final filtered = _packs.where((p) {
      final matchCat =
          _selectedCategory == 'all' || p.category == _selectedCategory;
      final matchQ = q.isEmpty ||
          p.packId.toLowerCase().contains(q) ||
          p.titleZh.toLowerCase().contains(q);
      return matchCat && matchQ;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('知识包目录'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: '配置仓库镜像源',
            onPressed: _editMirrorUrl,
            icon: const Icon(Icons.dns_outlined),
          ),
          IconButton(
            tooltip: '刷新目录',
            onPressed: _loading ? null : _loadCatalog,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadCatalog,
        child: ListView(
        physics: inkBounceScrollPhysics,
        padding: const EdgeInsets.fromLTRB(
          InkWeaveTokens.groupedInset,
          8,
          InkWeaveTokens.groupedInset,
          32,
        ),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: '搜索 ${InkWeaveTokens.packCount} 套知识包 ID 或标题',
              prefixIcon: Icon(Icons.search, size: 20),
            ),
          ),
          const SizedBox(height: 10),
          if (categories.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final cat in categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: _selectedCategory == cat,
                        label: Text(cat == 'all' ? '全部' : cat),
                        shape: const StadiumBorder(),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      ),
                    ),
                ],
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            GroupedCard(
              color: scheme.surfaceContainerHighest,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Expanded(child: Text(_error!, style: textTheme.bodySmall)),
                  TextButton(
                    onPressed: _loading ? null : _loadCatalog,
                    child: const Text('重试'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: InkShimmerList(itemCount: 4),
            )
          else if (filtered.isEmpty)
            GroupedCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 40,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text('未找到匹配的知识包。', style: textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _loading ? null : _loadCatalog,
                    child: const Text('重新加载目录'),
                  ),
                ],
              ),
            )
          else
            GroupedCard(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const GroupedSeparator(),
                itemBuilder: (context, index) {
                  final entry = filtered[index];
                  final isCurrent = entry.packId == widget.activePackId;
                  final isBusy = _downloadingPackId == entry.packId;
                  return ListTile(
                    title: Text(entry.titleZh, style: textTheme.titleSmall),
                    subtitle: Text(
                      '${entry.packId} · ${entry.topicCount} 主题 · ${entry.termCount} 术语 · ${entry.exampleCount} 示例',
                      style: textTheme.bodySmall,
                    ),
                    trailing: isBusy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : isCurrent
                            ? Text(
                                '当前',
                                style: textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            : const Icon(Icons.download_outlined, size: 20),
                    onTap: isBusy ? null : () => _selectPack(entry),
                  );
                },
              ),
            ),
        ],
      ),
      ),
    );
  }
}
