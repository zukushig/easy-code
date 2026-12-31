import '../models/codetree_models.dart';

/// 本地离线种子数据，保证断网首次打开即可完整体验五大核心界面。
class SeedData {
  const SeedData._();

  static const String activePackTitle = 'core.seed · 编程思维基石';

  static const List<TopicItem> topics = [
    TopicItem(
      id: 'core.variables-types',
      titleZh: '变量与类型系统',
      summaryZh: '理解值绑定、不可变优先以及静态与动态类型的权衡边界。',
      difficulty: 'beginner',
    ),
    TopicItem(
      id: 'core.control-flow',
      titleZh: '条件分支与循环',
      summaryZh: '用卫语句降低嵌套层级，并掌握循环不变量验证技巧。',
      difficulty: 'beginner',
    ),
    TopicItem(
      id: 'core.functions-scope',
      titleZh: '函数抽象与作用域',
      summaryZh: '拆分单一职责纯函数，理清词法作用域与闭包捕获。',
      difficulty: 'intermediate',
    ),
    TopicItem(
      id: 'core.data-structures',
      titleZh: '列表、集合与字典',
      summaryZh: '根据查询复杂度选择哈希表、数组或有序集合。',
      difficulty: 'intermediate',
    ),
  ];

  static const List<TermItem> terms = [
    TermItem(
      id: 'term.immutable',
      displayName: '不可变性（Immutability）',
      definitionZh: '对象创建后状态不再修改，可大幅降低并发与状态同步缺陷。',
      aliases: ['immutable', 'val', 'final'],
    ),
    TermItem(
      id: 'term.closure',
      displayName: '闭包（Closure）',
      definitionZh: '函数与其定义时捕获的外部词法环境共同组成的可调用单元。',
      aliases: ['lambda', 'lexical scope'],
    ),
    TermItem(
      id: 'term.etag',
      displayName: 'ETag 条件缓存',
      definitionZh: '客户端携带 If-None-Match 协商，命中 304 时零正文流量返回。',
      aliases: ['304', 'If-None-Match', 'cache'],
    ),
    TermItem(
      id: 'term.idempotent',
      displayName: '幂等性（Idempotency）',
      definitionZh: '同一操作重复执行一次或多次产生的最终系统状态完全一致。',
      aliases: ['retry-safe', 'idempotent'],
    ),
  ];

  static const List<CodeExample> examples = [
    CodeExample(
      id: 'ex.core.sum',
      titleZh: '列表推导求和',
      explanationZh: '使用内置 sum 与生成器表达式过滤偶数并求和。',
      code: 'nums = [1, 2, 3, 4, 5, 6]\nprint(sum(n for n in nums if n % 2 == 0))',
      expectedOutput: '12',
    ),
    CodeExample(
      id: 'ex.core.dict-count',
      titleZh: '字典频次统计',
      explanationZh: '使用 dict.get 提供默认值完成无异常计数。',
      code: 'counts = {}\nfor ch in "ababa":\n    counts[ch] = counts.get(ch, 0) + 1\nprint(counts["a"], counts["b"])',
      expectedOutput: '3 2',
    ),
  ];

  static const List<TechHotspotItem> offlineHotspots = [
    TechHotspotItem(
      id: 'hotspot-android-16kb-page-size',
      title: 'Android 15+ 16KB 内存页对齐与 Google Play 合规要求',
      source: 'Android Developers Blog',
      category: 'systems',
      publishedAt: '2026-12-12T08:00:00Z',
      url: 'https://developer.android.com/guide/practices/page-sizes',
      summary: '面向 ARM64 设备推广 16KB 内存页以提升冷启动与系统吞吐，原生 .so 需启用 16KB ELF 对齐。',
      tags: ['android', '16kb', 'ndk'],
      matchedPackIds: ['devtools.android-16kb-ndk', 'devtools.android-aab-play-publish'],
    ),
    TechHotspotItem(
      id: 'hotspot-sqlite-jsonb-fts5-mobile',
      title: 'SQLite JSONB 二进制格式与 FTS5 端侧混合检索演进',
      source: 'SQLite Release Notes',
      category: 'databases',
      publishedAt: '2026-12-10T14:00:00Z',
      url: 'https://www.sqlite.org/jsonb.html',
      summary: '端侧嵌入式数据库通过 JSONB 跳过重复解析，结合 FTS5 BM25 实现毫秒级离线检索。',
      tags: ['sqlite', 'fts5', 'jsonb'],
      matchedPackIds: ['databases.sqlite-fts5-json'],
    ),
  ];
}
