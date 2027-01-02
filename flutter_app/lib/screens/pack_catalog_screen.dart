import 'package:flutter/foundation.dart' show compute;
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
  int _visibleLimit = 80;
  String get _mirrorBaseUrl => widget.store?.repoMirrorBaseUrl ?? '';
  String? _downloadingPackId;
  String? _error;
  String? _syncNote;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _restoreCachedCatalog();
    if (!mounted) return;
    await _loadCatalog();
  }

  Future<void> _restoreCachedCatalog() async {
    final raw = widget.store?.cachedCatalogJson;
    if (raw == null || raw.isEmpty) {
      await widget.store?.setCatalogEtag('');
    } else {
      try {
        final cached = await compute(parseCachedCatalogList, raw);
        if (!mounted) return;
        if (cached.isNotEmpty) {
          setState(() {
            _packs = cached;
            _loading = false;
          });
          return;
        }
      } catch (_) {
        // 忽略损坏缓存
      }
      await widget.store?.setCatalogEtag('');
    }
    await _loadBundledCatalog();
  }

  Future<void> _loadBundledCatalog() async {
    final bundled = await BundledAssets.loadCatalogIndex();
    if (!mounted || bundled.isEmpty || _packs.isNotEmpty) return;
    await widget.store?.setCatalogEtag('');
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
      final hasCached = _packs.isNotEmpty;
      final res = await PackCatalogService.fetchCatalogWithEtag(
        baseUrl: _mirrorBaseUrl,
        ifNoneMatch: hasCached ? widget.store?.catalogEtag : null,
      );
      if (!mounted || seq != _loadSeq) return;
      if (res.notModified && hasCached) {
        setState(() {
          _loading = false;
          final now = DateTime.now();
          final hh = now.hour.toString().padLeft(2, '0');
          final mm = now.minute.toString().padLeft(2, '0');
          _syncNote = '已是最新（304 缓存命中 · 共 ${_packs.length} 包 · 检查于 $hh:$mm）';
        });
        return;
      }
      final list = res.entries;
      if (list.isEmpty && hasCached) {
        setState(() {
          _loading = false;
          _syncNote = '远端返回空目录，已保留本地缓存';
        });
        return;
      }
      final encodedCache = await compute(encodeCatalogIndexForCache, list);
      if (!mounted || seq != _loadSeq) return;
      await widget.store?.setCachedCatalogJson(encodedCache);
      if (res.etag.isNotEmpty) {
        await widget.store?.setCatalogEtag(res.etag);
      } else {
        await widget.store?.setCatalogEtag('');
      }
      if (!mounted || seq != _loadSeq) return;
      setState(() {
        _packs = list;
        _loading = false;
        _visibleLimit = 80;
        _syncNote = '已同步最新目录（${list.length} 套）';
      });
    } catch (e) {
      final reason = describeCatalogError(e);
      final fallback = _packs.isEmpty
          ? await BundledAssets.loadCatalogIndex()
          : _packs;
      if (!mounted || seq != _loadSeq) return;
      if (_packs.isEmpty && fallback.isNotEmpty) {
        await widget.store?.setCatalogEtag('');
        if (!mounted || seq != _loadSeq) return;
      }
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
        title: '仓库镜像源',
        initialValue: _mirrorBaseUrl,
        hintText: 'https://...',
        helperText: '留空恢复默认 GitHub Raw（仅支持 HTTPS）',
        confirmLabel: '保存并刷新',
      ),
    );
    if (result == null || !mounted) return;
    final trimmed = result.trim();
    final trimmedUri = Uri.tryParse(trimmed);
    if (trimmed.isNotEmpty &&
        (!GitHubEasyCodeRepo.isSafeHttpsUrl(trimmed) ||
            trimmedUri == null ||
            trimmedUri.hasQuery ||
            trimmedUri.hasFragment)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('仅支持合法的 https:// 地址（不含账号信息、查询串或片段）')),
      );
      return;
    }
    await widget.store?.setRepoMirrorBaseUrl(trimmed);
    await widget.store?.setCatalogEtag('');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(trimmed.isEmpty ? '已恢复默认 GitHub 源' : '已保存镜像源并开始刷新')),
    );
    _loadCatalog();
  }

  Future<void> _selectPack(PackCatalogEntry entry) async {
    if (_downloadingPackId != null) return;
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
      if (mounted && _downloadingPackId == entry.packId) {
        setState(() => _downloadingPackId = null);
      }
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
    final visible = filtered.take(_visibleLimit).toList();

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
            onChanged: (v) => setState(() {
                _query = v;
                _visibleLimit = 80;
              }),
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
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        label: Text(
                          cat == 'all' ? '全部' : cat,
                          maxLines: 1,
                          softWrap: false,
                        ),
                        shape: const StadiumBorder(),
                        onSelected: (_) => setState(() {
                          _selectedCategory = cat;
                          _visibleLimit = 80;
                        }),
                      ),
                    ),
                ],
              ),
            ),
          if (_syncNote != null && _error == null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                _syncNote!,
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            GroupedCard(
              color: scheme.surfaceContainerHighest,
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_error!, style: textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _editMirrorUrl,
                        child: const Text('切镜像'),
                      ),
                      TextButton(
                        onPressed: _loading ? null : _loadCatalog,
                        child: const Text('重试'),
                      ),
                    ],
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
                itemCount: visible.length,
                separatorBuilder: (_, __) => const GroupedSeparator(),
                itemBuilder: (context, index) {
                  final entry = visible[index];
                  final isCurrent = entry.packId == widget.activePackId;
                  final isBusy = _downloadingPackId == entry.packId;
                  return ListTile(
                    title: Text(entry.titleZh, style: textTheme.titleSmall),
                    subtitle: Text(
                      '${entry.packId} · ${entry.topicCount} 主题 · ${entry.termCount} 术语 · ${entry.exampleCount} 例',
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
          if (!_loading && filtered.length > visible.length) ...[
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () =>
                    setState(() => _visibleLimit += 120),
                child: Text(
                  '加载更多（剩余 ${filtered.length - visible.length} 套）',
                ),
              ),
            ),
          ],
        ],
      ),
      ),
    );
  }
}
