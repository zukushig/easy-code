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

class TermItem {
  const TermItem({
    required this.id,
    required this.displayName,
    required this.definitionZh,
    this.aliases = const [],
  });

  final String id;
  final String displayName;
  final String definitionZh;
  final List<String> aliases;
}

class CodeExample {
  const CodeExample({
    required this.id,
    required this.titleZh,
    required this.explanationZh,
    required this.code,
    required this.expectedOutput,
  });

  final String id;
  final String titleZh;
  final String explanationZh;
  final String code;
  final String expectedOutput;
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
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      matchedPackIds: (json['matchedPackIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
