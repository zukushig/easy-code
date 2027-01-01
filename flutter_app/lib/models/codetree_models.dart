class TopicItem {
  const TopicItem({
    required this.id,
    required this.titleZh,
    required this.summaryZh,
    required this.difficulty,
  });

  final String id;
  final String titleZh;
  final String summaryZh;
  final String difficulty;

  String get difficultyLabel => switch (difficulty) {
        'beginner' => '入门',
        'intermediate' => '进阶',
        'advanced' => '高阶',
        _ => difficulty,
      };
}

class PackEdge {
  const PackEdge({
    required this.from,
    required this.to,
    this.relation = 'related',
  });

  final String from;
  final String to;
  final String relation;

  Map<String, dynamic> toJson() => {
        'from': from,
        'to': to,
        'relation': relation,
      };

  factory PackEdge.fromJson(Map<String, dynamic> json) => PackEdge(
        from: (json['from'] ?? json['source'] ?? '').toString(),
        to: (json['to'] ?? json['target'] ?? '').toString(),
        relation: (json['relation'] ?? json['type'] ?? 'related').toString(),
      );
}

/// 术语别名条目：兼容上游对象格式 `{text, locale, matchType}` 与历史纯字符串格式。
class TermAlias {
  const TermAlias({
    required this.text,
    this.locale = '',
    this.matchType = 'alias',
  });

  final String text;
  final String locale;
  final String matchType;

  factory TermAlias.fromJson(dynamic raw) {
    if (raw is Map) {
      return TermAlias(
        text: (raw['text'] ?? '').toString(),
        locale: (raw['locale'] ?? '').toString(),
        matchType: (raw['matchType'] ?? 'alias').toString(),
      );
    }
    return TermAlias(text: raw?.toString() ?? '');
  }

  Map<String, dynamic> toJson() => {
        'text': text,
        'locale': locale,
        'matchType': matchType,
      };
}

class TermItem {
  const TermItem({
    required this.id,
    required this.displayName,
    required this.definitionZh,
    this.aliases = const [],
    this.aliasEntries = const [],
    this.termType = '',
    this.definitionEn = '',
    this.exampleIds = const [],
    this.relatedTermIds = const [],
    this.topicIds = const [],
    this.reviewStatus = '',
  });

  final String id;
  final String displayName;
  final String definitionZh;
  final List<String> aliases;
  final List<TermAlias> aliasEntries;
  final String termType;
  final String definitionEn;
  final List<String> exampleIds;
  final List<String> relatedTermIds;
  final List<String> topicIds;
  final String reviewStatus;

  String get termTypeLabel => switch (termType.trim().toLowerCase()) {
        'concept' => '概念',
        'syntax' => '语法',
        'tool' => '工具',
        'pattern' => '模式',
        'protocol' => '协议',
        'command' => '命令',
        'api' => '接口',
        'algorithm' => '算法',
        '' => '',
        final other => other,
      };

  /// 中文界面展示名：优先 zh-CN 的 exact / alias 别名文本，缺失时回退 canonical displayName。
  String get localizedName {
    if (aliasEntries.isNotEmpty) {
      for (final wanted in const ['exact', 'alias']) {
        for (final entry in aliasEntries) {
          if (entry.text.trim().isEmpty) continue;
          if (entry.locale.toLowerCase().startsWith('zh') &&
              entry.matchType == wanted) {
            return entry.text.trim();
          }
        }
      }
      for (final entry in aliasEntries) {
        if (entry.text.trim().isNotEmpty &&
            entry.locale.toLowerCase().startsWith('zh')) {
          return entry.text.trim();
        }
      }
    }
    return displayName;
  }
}

class CodeExample {
  const CodeExample({
    required this.id,
    required this.titleZh,
    required this.explanationZh,
    required this.code,
    required this.expectedOutput,
    this.isDrill = false,
  });

  final String id;
  final String titleZh;
  final String explanationZh;
  final String code;
  final String expectedOutput;

  /// 微练示例：其 code 是待修改的 starterCode，不能因为未修改就直接返回 expectedOutput。
  final bool isDrill;
}

class TechHotspotItem {
  const TechHotspotItem({
    required this.id,
    required this.title,
    required this.source,
    required this.category,
    required this.publishedAt,
    required this.url,
    required this.summary,
    this.tags = const [],
    this.matchedPackIds = const [],
  });

  final String id;
  final String title;
  final String source;
  final String category;
  final String publishedAt;
  final String url;
  final String summary;
  final List<String> tags;
  final List<String> matchedPackIds;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'source': source,
        'category': category,
        'publishedAt': publishedAt,
        'url': url,
        'summary': summary,
        'tags': tags,
        'matchedPackIds': matchedPackIds,
      };

  factory TechHotspotItem.fromJson(Map<String, dynamic> json) {
    return TechHotspotItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      source: (json['source'] ?? '').toString(),
      category: (json['category'] ?? 'general').toString(),
      publishedAt: (json['publishedAt'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      tags: _safeStringList(json['tags']),
      matchedPackIds: _safeStringList(json['matchedPackIds']),
    );
  }

  static List<String> _safeStringList(dynamic value) {
    if (value is! List) return const [];
    return value
        .where((e) => e != null)
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
  }
}
