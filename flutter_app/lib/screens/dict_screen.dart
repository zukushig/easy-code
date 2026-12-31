import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';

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
  String _query = '';
  bool _onlyBookmarked = false;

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
      return term.displayName.toLowerCase().contains(q) ||
          term.definitionZh.toLowerCase().contains(q) ||
          term.aliases.any((a) => a.toLowerCase().contains(q));
    }).toList();

    return ListView(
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
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: '搜索中英术语或别名',
            prefixIcon: Icon(Icons.search, size: 20),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            FilterChip(
              selected: _onlyBookmarked,
              label: Text('仅收藏 (${widget.bookmarkedTermIds.length})'),
              shape: const StadiumBorder(),
              onSelected: (v) => setState(() => _onlyBookmarked = v),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (terms.isEmpty)
          GroupedCard(
            padding: const EdgeInsets.all(16),
            child: Text('未找到匹配术语，请清除关键词重试。', style: textTheme.bodyMedium),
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
                                  term.displayName,
                                  style: textTheme.titleSmall,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(
                                      text: '${term.displayName}：${term.definitionZh}',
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
                                      label: Text(alias, style: const TextStyle(fontSize: 11)),
                                      shape: const StadiumBorder(),
                                      onPressed: () =>
                                          setState(() => _query = alias),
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
