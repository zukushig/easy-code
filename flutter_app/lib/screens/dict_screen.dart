import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_motion.dart';

class DictScreen extends StatefulWidget {
  const DictScreen({
    super.key,
    required this.bookmarkedTermIds,
    required this.onToggleBookmark,
    required this.onShowToast,
    this.terms,
    this.activePackTitle,
  });

  final Set<String> bookmarkedTermIds;
  final ValueChanged<String> onToggleBookmark;
  final ValueChanged<String> onShowToast;
  final List<TermItem>? terms;
  final String? activePackTitle;

  @override
  State<DictScreen> createState() => _DictScreenState();
}

class _DictScreenState extends State<DictScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _recentQueries = [];
  String _query = '';
  bool _onlyBookmarked = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyQuery(String value, {bool recordRecent = false}) {
    final trimmed = value.trim();
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() {
      _query = value;
      if (recordRecent && trimmed.isNotEmpty) {
        _recentQueries.remove(trimmed);
        _recentQueries.insert(0, trimmed);
        if (_recentQueries.length > 6) {
          _recentQueries.removeLast();
        }
      }
    });
  }

  int _relevanceScore(TermItem term, String q) {
    final name = term.localizedName.toLowerCase();
    final canonical = term.displayName.toLowerCase();
    if (name == q || canonical == q) return 0;
    if (name.startsWith(q) || canonical.startsWith(q)) return 1;
    if (name.contains(q) || canonical.contains(q)) return 2;
    if (term.aliases.any((a) => a.toLowerCase() == q)) return 3;
    if (term.aliases.any((a) => a.toLowerCase().contains(q))) return 4;
    return 5;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();
    final sourceTerms = widget.terms ?? SeedData.terms;

    final terms = sourceTerms.where((term) {
      if (_onlyBookmarked && !widget.bookmarkedTermIds.contains(term.id)) {
        return false;
      }
      if (q.isEmpty) return true;
      return term.localizedName.toLowerCase().contains(q) ||
          term.displayName.toLowerCase().contains(q) ||
          term.definitionZh.toLowerCase().contains(q) ||
          term.aliases.any((a) => a.toLowerCase().contains(q));
    }).toList();

    if (q.isNotEmpty) {
      terms.sort((a, b) {
        final cmp = _relevanceScore(a, q).compareTo(_relevanceScore(b, q));
        return cmp != 0 ? cmp : a.localizedName.compareTo(b.localizedName);
      });
    }

    return ListView(
      physics: inkBounceScrollPhysics,
      padding: const EdgeInsets.fromLTRB(
        InkWeaveTokens.groupedInset,
        16,
        InkWeaveTokens.groupedInset,
        InkWeaveTokens.scrollBottomClearance,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('词典', style: textTheme.displayLarge),
              const SizedBox(height: 4),
              Text(
                '${widget.activePackTitle ?? SeedData.activePackTitle} · 中英术语（${terms.length} 条）',
                style: textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _query = v),
          onSubmitted: (v) => _applyQuery(v, recordRecent: true),
          decoration: InputDecoration(
            hintText: '搜索中英术语或别名',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    tooltip: '清除搜索',
                    onPressed: () => _applyQuery(''),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                selected: _onlyBookmarked,
                label: Text('仅收藏 (${widget.bookmarkedTermIds.length})'),
                shape: const StadiumBorder(),
                onSelected: (v) => setState(() => _onlyBookmarked = v),
              ),
              for (final recent in _recentQueries)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ActionChip(
                    label: Text(recent, style: const TextStyle(fontSize: 12)),
                    shape: const StadiumBorder(),
                    onPressed: () => _applyQuery(recent, recordRecent: true),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (terms.isEmpty)
          GroupedCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '未找到匹配术语，请清除关键词重试。',
                    style: textTheme.bodyMedium,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => _onlyBookmarked = false);
                    _applyQuery('');
                  },
                  child: const Text('重置'),
                ),
              ],
            ),
          )
        else
          GroupedCard(
            child: Column(
              children: List.generate(terms.length, (index) {
                final term = terms[index];
                final bookmarked = widget.bookmarkedTermIds.contains(term.id);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  term.localizedName,
                                  style: textTheme.titleSmall,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(
                                      text:
                                          '${term.localizedName}：${term.definitionZh}',
                                    ),
                                  );
                                  widget.onShowToast('已复制释义');
                                },
                                child: const Text('复制'),
                              ),
                              FilterChip(
                                selected: bookmarked,
                                label: Text(bookmarked ? '已收藏' : '收藏'),
                                shape: const StadiumBorder(),
                                onSelected: (_) =>
                                    widget.onToggleBookmark(term.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            term.definitionZh,
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          if (term.aliases.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: term.aliases
                                  .map(
                                    (alias) => ActionChip(
                                      label: Text(alias,
                                          style: const TextStyle(fontSize: 11)),
                                      shape: const StadiumBorder(),
                                      onPressed: () => _applyQuery(alias,
                                          recordRecent: true),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (index < terms.length - 1) const GroupedSeparator(),
                  ],
                );
              }),
            ),
          ),
      ],
    );
  }
}
