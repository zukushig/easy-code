import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../data/bundled_assets.dart';
import '../data/local_store.dart';
import '../data/pack_catalog_service.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';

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
    setState(() {
      _loading = _packs.isEmpty;
      _error = null;
    });
    try {
      final list = await PackCatalogService.fetchCatalog();
      if (!mounted) return;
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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = _packs.isEmpty
            ? '暂时无法连接 GitHub（zukushig/easy-code），当前继续使用离线种子包。'
            : '刷新失败，当前展示本地缓存目录。';
      });
    }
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
      final bundle = await PackCatalogService.downloadPack(entry);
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
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('下载「${entry.packId}」失败，请检查网络后重试')),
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
            onPressed: _loading ? null : _loadCatalog,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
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
              hintText: '搜索 565 套知识包 ID 或标题',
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(_error!, style: textTheme.bodySmall),
            ),
          ],
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filtered.isEmpty)
            GroupedCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Image.asset(
                    BundledAssets.emptyIllustration,
                    height: 120,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 8),
                  Text('未找到匹配的知识包。', style: textTheme.bodyMedium),
                ],
              ),
            )
          else
            GroupedCard(
              child: Column(
                children: List.generate(filtered.length, (index) {
                  final entry = filtered[index];
                  final isCurrent = entry.packId == widget.activePackId;
                  final isBusy = _downloadingPackId == entry.packId;
                  return Column(
                    children: [
                      ListTile(
                        title: Text(entry.titleZh, style: textTheme.titleSmall),
                        subtitle: Text(
                          '${entry.packId} · ${entry.topicCount} 主题 · ${entry.termCount} 术语 · ${entry.exampleCount} 示例',
                          style: textTheme.bodySmall,
                        ),
                        trailing: isBusy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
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
                      ),
                      if (index < filtered.length - 1) const GroupedSeparator(),
                    ],
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}
