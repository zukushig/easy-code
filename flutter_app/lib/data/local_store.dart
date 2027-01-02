import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pack_catalog_service.dart';
import 'review_scheduler.dart';

/// 基于 SharedPreferences 的本地离线持久化层，保存主题、进度、收藏、笔记、知识包与热点缓存。
/// AI API Key 单独保存于系统安全存储（Android Keystore / iOS Keychain），不再写入普通偏好或备份。
class LocalStore {
  LocalStore._(this._prefs);

  final SharedPreferences _prefs;

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  static const _kDarkTheme = 'pref_dark_theme';
  static const _kReduceMotion = 'pref_reduce_motion';
  static const _kDailyGoal = 'pref_daily_goal';
  static const _kDailyDate = 'state_daily_study_date';
  static const _kDailyCount = 'state_daily_study_count';
  static const _kMasteredIds = 'state_mastered_ids';
  static const _kBookmarkedTopics = 'state_bookmarked_topics';
  static const _kBookmarkedTerms = 'state_bookmarked_terms';
  static const _kBookmarkedHotspots = 'state_bookmarked_hotspots';
  static const _kReadHotspots = 'read_hotspots';
  static const _kTopicNotes = 'state_topic_notes_json';
  static const _kReviewStates = 'state_review_states_json';
  static const _kActivePackId = 'state_active_pack_id';
  static const _kActivePackTitle = 'state_active_pack_title';
  static const _kActivePackBundle = 'cache_active_pack_bundle_json';
  static const _kHotspotsEtag = 'cache_hotspots_etag';
  static const _kHotspotsJson = 'cache_hotspots_json';
  static const _kCatalogEtag = 'cache_catalog_etag';
  static const _kCatalogJson = 'cache_catalog_json';
  static const _kRepoMirrorBaseUrl = 'pref_repo_mirror_base_url';
  static const _kAiBaseUrl = 'pref_ai_base_url';
  static const _kAiModel = 'pref_ai_model';
  static const _kAiApiKey = 'pref_ai_api_key';
  static const _kSecureAiApiKey = 'codetree_ai_api_key';
  static const _kRunnerEnabled = 'pref_runner_enabled';
  static const _kRunnerEndpoint = 'pref_runner_endpoint';
  static const _kSecureRunnerApiKey = 'codetree_runner_api_key';
  static const _kAutoCheckUpdate = 'pref_auto_check_update';
  static const _kLastUpdateCheckMs = 'state_last_update_check_ms';

  static const int backupSchemaVersion = 1;

  String _aiApiKeyCache = '';
  bool _aiApiKeyInMemoryOnly = false;
  String _runnerApiKeyCache = '';
  bool _runnerApiKeyInMemoryOnly = false;

  static Future<LocalStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    final store = LocalStore._(prefs);
    await store._loadAiApiKey();
    await store._loadRunnerApiKey();
    return store;
  }

  Future<void> _loadRunnerApiKey() async {
    try {
      _runnerApiKeyCache =
          await _secureStorage.read(key: _kSecureRunnerApiKey) ?? '';
    } catch (_) {
      // 测试环境或系统安全存储不可用时回退到内存值。
    }
  }

  /// 从安全存储读取 API Key，并把旧版明文偏好中的 Key 迁移到安全存储。
  Future<void> _loadAiApiKey() async {
    final legacy = _prefs.getString(_kAiApiKey) ?? '';
    String secure = '';
    try {
      secure = await _secureStorage.read(key: _kSecureAiApiKey) ?? '';
    } catch (_) {
      // 测试环境或系统安全存储不可用时回退到缓存值。
    }
    if (secure.isNotEmpty) {
      _aiApiKeyCache = secure;
      if (legacy.isNotEmpty) {
        try {
          await _prefs.remove(_kAiApiKey);
        } catch (_) {
          // 忽略旧键清理失败
        }
      }
      return;
    }
    if (legacy.isNotEmpty) {
      _aiApiKeyCache = legacy;
      try {
        await _secureStorage.write(key: _kSecureAiApiKey, value: legacy);
        await _prefs.remove(_kAiApiKey);
        _aiApiKeyInMemoryOnly = false;
      } catch (_) {
        // 安全存储不可用：不再保留明文偏好，仅维持当前会话内存态并标记，启动后提示用户重新保存。
        _aiApiKeyInMemoryOnly = true;
        try {
          await _prefs.remove(_kAiApiKey);
        } catch (_) {
          // 删除失败时保持内存态标记，后续 setAiApiKey 会再次清理。
        }
      }
    }
  }

  bool get darkTheme => _prefs.getBool(_kDarkTheme) ?? false;
  Future<void> setDarkTheme(bool value) => _prefs.setBool(_kDarkTheme, value);

  bool get reduceMotion => _prefs.getBool(_kReduceMotion) ?? false;
  Future<void> setReduceMotion(bool value) =>
      _prefs.setBool(_kReduceMotion, value);

  int get dailyGoal => (_prefs.getInt(_kDailyGoal) ?? 5).clamp(1, 99);
  Future<void> setDailyGoal(int value) =>
      _prefs.setInt(_kDailyGoal, value.clamp(1, 99));

  static String _todayKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  /// 当日已学习的节点/术语数量；跨天自动归零。
  int get dailyStudiedCount {
    if (_prefs.getString(_kDailyDate) != _todayKey()) return 0;
    return _prefs.getInt(_kDailyCount) ?? 0;
  }

  Future<void> incrementDailyStudied([int delta = 1]) async {
    final today = _todayKey();
    final next = dailyStudiedCount + (delta <= 0 ? 1 : delta);
    // 两个 set 在首次 await 前同步更新 SharedPreferences 内存缓存，便于调用方立刻读取新值。
    final writes = <Future<bool>>[
      _prefs.setString(_kDailyDate, today),
      _prefs.setInt(_kDailyCount, next),
    ];
    await Future.wait(writes);
  }

  Set<String> get masteredIds =>
      (_prefs.getStringList(_kMasteredIds) ?? const []).toSet();
  Future<void> setMasteredIds(Set<String> ids) =>
      _prefs.setStringList(_kMasteredIds, ids.toList()..sort());

  Set<String> get bookmarkedTopicIds =>
      (_prefs.getStringList(_kBookmarkedTopics) ?? const []).toSet();
  Future<void> setBookmarkedTopicIds(Set<String> ids) =>
      _prefs.setStringList(_kBookmarkedTopics, ids.toList()..sort());

  Set<String> get bookmarkedTermIds =>
      (_prefs.getStringList(_kBookmarkedTerms) ?? const []).toSet();
  Future<void> setBookmarkedTermIds(Set<String> ids) =>
      _prefs.setStringList(_kBookmarkedTerms, ids.toList()..sort());

  Set<String> get bookmarkedHotspotIds =>
      (_prefs.getStringList(_kBookmarkedHotspots) ?? const []).toSet();
  Future<void> setBookmarkedHotspotIds(Set<String> ids) =>
      _prefs.setStringList(_kBookmarkedHotspots, ids.toList()..sort());

  Set<String> get readHotspotIds =>
      (_prefs.getStringList(_kReadHotspots) ?? const []).toSet();
  Future<void> setReadHotspotIds(Set<String> ids) =>
      _prefs.setStringList(_kReadHotspots, ids.toList()..sort());

  Map<String, String> get topicNotes {
    final raw = _prefs.getString(_kTopicNotes);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return {};
    }
  }

  Future<void> setTopicNotes(Map<String, String> notes) =>
      _prefs.setString(_kTopicNotes, jsonEncode(notes));

  Map<String, ReviewState> get reviewStates {
    final raw = _prefs.getString(_kReviewStates);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final out = <String, ReviewState>{};
      decoded.forEach((k, v) {
        if (v is Map<String, dynamic>) {
          try {
            final state = ReviewState.fromJson(v);
            if (state.topicId.isNotEmpty) out[k] = state;
          } catch (_) {
            // 单条复习状态损坏时跳过，不影响其余记录。
          }
        }
      });
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> setReviewStates(Map<String, ReviewState> states) =>
      _prefs.setString(
        _kReviewStates,
        jsonEncode(states.map((k, v) => MapEntry(k, v.toJson()))),
      );

  String get activePackId => _prefs.getString(_kActivePackId) ?? 'core.seed';
  Future<void> setActivePackId(String id) =>
      _prefs.setString(_kActivePackId, id);

  String get activePackTitle =>
      _prefs.getString(_kActivePackTitle) ?? 'core.seed · 编程思维基石';
  Future<void> setActivePackTitle(String title) =>
      _prefs.setString(_kActivePackTitle, title);

  LoadedPackBundle? get cachedActivePackBundle {
    final raw = _prefs.getString(_kActivePackBundle);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final bundle = LoadedPackBundle.fromJson(decoded);
      return bundle.packId.isEmpty ? null : bundle;
    } catch (_) {
      return null;
    }
  }

  Future<void> setCachedActivePackBundle(LoadedPackBundle bundle) =>
      _prefs.setString(_kActivePackBundle, jsonEncode(bundle.toJson()));

  String get hotspotsEtag => _prefs.getString(_kHotspotsEtag) ?? '';
  Future<void> setHotspotsEtag(String etag) =>
      _prefs.setString(_kHotspotsEtag, etag);

  String? get cachedHotspotsJson => _prefs.getString(_kHotspotsJson);
  Future<void> setCachedHotspotsJson(String raw) =>
      _prefs.setString(_kHotspotsJson, raw);

  String get catalogEtag => _prefs.getString(_kCatalogEtag) ?? '';
  Future<void> setCatalogEtag(String etag) =>
      _prefs.setString(_kCatalogEtag, etag);

  String? get cachedCatalogJson => _prefs.getString(_kCatalogJson);
  String get repoMirrorBaseUrl => _prefs.getString(_kRepoMirrorBaseUrl) ?? '';
  Future<void> setRepoMirrorBaseUrl(String value) =>
      _prefs.setString(_kRepoMirrorBaseUrl, value.trim());
  Future<void> setCachedCatalogJson(String raw) =>
      _prefs.setString(_kCatalogJson, raw);

  String get aiBaseUrl => _prefs.getString(_kAiBaseUrl) ?? '';
  Future<void> setAiBaseUrl(String value) =>
      _prefs.setString(_kAiBaseUrl, value);

  String get aiModel => _prefs.getString(_kAiModel) ?? 'gpt-4o-mini';
  Future<void> setAiModel(String value) => _prefs.setString(_kAiModel, value);

  String get aiApiKey => _aiApiKeyCache;
  bool get aiApiKeyStoredInMemoryOnly => _aiApiKeyInMemoryOnly;

  Future<void> setAiApiKey(String value) async {
    final clean = value.trim();
    _aiApiKeyCache = clean;
    try {
      if (clean.isEmpty) {
        await _secureStorage.delete(key: _kSecureAiApiKey);
      } else {
        await _secureStorage.write(key: _kSecureAiApiKey, value: clean);
      }
      _aiApiKeyInMemoryOnly = false;
      if (_prefs.containsKey(_kAiApiKey)) {
        await _prefs.remove(_kAiApiKey);
      }
    } catch (_) {
      // 安全策略：系统安全存储不可用时绝不静默降级写入明文 SharedPreferences，仅保留当前会话内存态。
      _aiApiKeyInMemoryOnly = clean.isNotEmpty;
      if (_prefs.containsKey(_kAiApiKey)) {
        await _prefs.remove(_kAiApiKey);
      }
    }
  }

  bool get runnerEnabled => _prefs.getBool(_kRunnerEnabled) ?? false;
  Future<void> setRunnerEnabled(bool value) =>
      _prefs.setBool(_kRunnerEnabled, value);

  String get runnerEndpoint => _prefs.getString(_kRunnerEndpoint) ?? '';
  Future<void> setRunnerEndpoint(String value) =>
      _prefs.setString(_kRunnerEndpoint, value.trim());

  String get runnerApiKey => _runnerApiKeyCache;
  bool get runnerApiKeyStoredInMemoryOnly => _runnerApiKeyInMemoryOnly;

  Future<void> setRunnerApiKey(String value) async {
    final clean = value.trim();
    _runnerApiKeyCache = clean;
    try {
      if (clean.isEmpty) {
        await _secureStorage.delete(key: _kSecureRunnerApiKey);
      } else {
        await _secureStorage.write(key: _kSecureRunnerApiKey, value: clean);
      }
      _runnerApiKeyInMemoryOnly = false;
    } catch (_) {
      // 系统安全存储不可用时绝不写入明文 SharedPreferences，仅保留当前会话内存态。
      _runnerApiKeyInMemoryOnly = clean.isNotEmpty;
    }
  }

  bool get autoCheckUpdate => _prefs.getBool(_kAutoCheckUpdate) ?? true;
  Future<void> setAutoCheckUpdate(bool value) =>
      _prefs.setBool(_kAutoCheckUpdate, value);

  int get lastUpdateCheckMs => _prefs.getInt(_kLastUpdateCheckMs) ?? 0;
  Future<void> setLastUpdateCheckMs(int value) =>
      _prefs.setInt(_kLastUpdateCheckMs, value);

  /// 清理远端下载与索引缓存，不删除学习进度、收藏与节点笔记。
  Future<void> clearContentCaches() async {
    await _prefs.remove(_kActivePackBundle);
    await _prefs.remove(_kHotspotsEtag);
    await _prefs.remove(_kHotspotsJson);
    await _prefs.remove(_kCatalogEtag);
    await _prefs.remove(_kCatalogJson);
  }

  /// 导出学习数据备份 JSON（默认不包含明文 API Key，防止密钥泄露）。
  String exportBackupJson() {
    final payload = <String, dynamic>{
      'schemaVersion': backupSchemaVersion,
      'app': 'inkweave_codetree',
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'preferences': {
        'darkTheme': darkTheme,
        'reduceMotion': reduceMotion,
        'dailyGoal': dailyGoal,
        'aiBaseUrl': aiBaseUrl,
        'aiModel': aiModel,
      },
      'state': {
        'masteredIds': masteredIds.toList()..sort(),
        'bookmarkedTopicIds': bookmarkedTopicIds.toList()..sort(),
        'bookmarkedTermIds': bookmarkedTermIds.toList()..sort(),
        'bookmarkedHotspotIds': bookmarkedHotspotIds.toList()..sort(),
        'readHotspotIds': readHotspotIds.toList()..sort(),
        'topicNotes': topicNotes,
        'reviewStates': reviewStates.map((k, v) => MapEntry(k, v.toJson())),
        'activePackId': activePackId,
        'activePackTitle': activePackTitle,
      },
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// 导入学习数据备份 JSON；先完整校验解析，全部通过后再写入，避免半途失败留下脏数据。
  /// 仅接受受控字段，保留现有 API Key 不被覆盖。
  Future<bool> importBackupJson(String raw) async {
    final _ParsedBackup parsed;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return false;
      final version = decoded['schemaVersion'];
      if (version is! int || version < 1 || version > backupSchemaVersion) {
        return false;
      }
      parsed = _ParsedBackup.parse(decoded);
    } catch (_) {
      return false;
    }
    final snapshot = _BackupSnapshot(
      darkTheme: darkTheme,
      reduceMotion: reduceMotion,
      dailyGoal: dailyGoal,
      aiModel: aiModel,
      masteredIds: masteredIds,
      bookmarkedTopicIds: bookmarkedTopicIds,
      bookmarkedTermIds: bookmarkedTermIds,
      bookmarkedHotspotIds: bookmarkedHotspotIds,
      readHotspotIds: readHotspotIds,
      topicNotes: Map<String, String>.from(topicNotes),
      reviewStates: Map<String, ReviewState>.from(reviewStates),
      activePackId: activePackId,
      activePackTitle: activePackTitle,
    );
    try {
      await _applyBackup(parsed);
      return true;
    } catch (_) {
      await _restoreBackupSnapshot(snapshot);
      return false;
    }
  }

  /// 备份写入中途失败时，尽力将已修改的偏好与状态回滚到导入前快照。
  Future<void> _restoreBackupSnapshot(_BackupSnapshot snapshot) async {
    try {
      await setDarkTheme(snapshot.darkTheme);
      await setReduceMotion(snapshot.reduceMotion);
      await setDailyGoal(snapshot.dailyGoal);
      await setAiModel(snapshot.aiModel);
      await setMasteredIds(snapshot.masteredIds);
      await setBookmarkedTopicIds(snapshot.bookmarkedTopicIds);
      await setBookmarkedTermIds(snapshot.bookmarkedTermIds);
      await setBookmarkedHotspotIds(snapshot.bookmarkedHotspotIds);
      await setReadHotspotIds(snapshot.readHotspotIds);
      await setTopicNotes(snapshot.topicNotes);
      await setReviewStates(snapshot.reviewStates);
      await setActivePackId(snapshot.activePackId);
      await setActivePackTitle(snapshot.activePackTitle);
    } catch (_) {
      // 回滚失败不覆盖原始异常结果；导入返回 false。
    }
  }

  Future<void> _applyBackup(_ParsedBackup b) async {
    if (b.darkTheme != null) await setDarkTheme(b.darkTheme!);
    if (b.reduceMotion != null) await setReduceMotion(b.reduceMotion!);
    if (b.dailyGoal != null) await setDailyGoal(b.dailyGoal!);
    // 安全策略：禁止备份导入覆盖本机 aiBaseUrl，防止现有 API Key 被重定向到第三方接口。
    if (b.aiModel != null) await setAiModel(b.aiModel!);
    if (b.masteredIds != null) await setMasteredIds(b.masteredIds!);
    if (b.bookmarkedTopicIds != null) {
      await setBookmarkedTopicIds(b.bookmarkedTopicIds!);
    }
    if (b.bookmarkedTermIds != null) {
      await setBookmarkedTermIds(b.bookmarkedTermIds!);
    }
    if (b.bookmarkedHotspotIds != null) {
      await setBookmarkedHotspotIds(b.bookmarkedHotspotIds!);
    }
    if (b.readHotspotIds != null) {
      await setReadHotspotIds(b.readHotspotIds!);
    }
    if (b.topicNotes != null) await setTopicNotes(b.topicNotes!);
    if (b.reviewStates != null) await setReviewStates(b.reviewStates!);
    if (b.activePackId != null) await setActivePackId(b.activePackId!);
    if (b.activePackTitle != null) await setActivePackTitle(b.activePackTitle!);
  }
}

class _ParsedBackup {
  const _ParsedBackup({
    this.darkTheme,
    this.reduceMotion,
    this.dailyGoal,
    this.aiBaseUrl,
    this.aiModel,
    this.masteredIds,
    this.bookmarkedTopicIds,
    this.bookmarkedTermIds,
    this.bookmarkedHotspotIds,
    this.readHotspotIds,
    this.topicNotes,
    this.reviewStates,
    this.activePackId,
    this.activePackTitle,
  });

  final bool? darkTheme;
  final bool? reduceMotion;
  final int? dailyGoal;
  final String? aiBaseUrl;
  final String? aiModel;
  final Set<String>? masteredIds;
  final Set<String>? bookmarkedTopicIds;
  final Set<String>? bookmarkedTermIds;
  final Set<String>? bookmarkedHotspotIds;
  final Set<String>? readHotspotIds;
  final Map<String, String>? topicNotes;
  final Map<String, ReviewState>? reviewStates;
  final String? activePackId;
  final String? activePackTitle;

  static Set<String> _readIds(dynamic v) => v is List
      ? v.whereType<String>().where((s) => s.isNotEmpty).toSet()
      : <String>{};

  factory _ParsedBackup.parse(Map<String, dynamic> decoded) {
    final prefs = decoded['preferences'];
    final state = decoded['state'];
    if (prefs != null && prefs is! Map<String, dynamic>) {
      throw const FormatException('preferences 字段格式无效');
    }
    if (state != null && state is! Map<String, dynamic>) {
      throw const FormatException('state 字段格式无效');
    }
    final p = prefs is Map<String, dynamic> ? prefs : const <String, dynamic>{};
    final s = state is Map<String, dynamic> ? state : const <String, dynamic>{};

    Map<String, String>? notes;
    if (s['topicNotes'] is Map) {
      notes = <String, String>{};
      (s['topicNotes'] as Map).forEach((k, v) {
        if (k is String && v != null) notes![k] = v.toString();
      });
    }

    Map<String, ReviewState>? reviews;
    if (s['reviewStates'] is Map) {
      reviews = <String, ReviewState>{};
      (s['reviewStates'] as Map).forEach((k, v) {
        if (k is String && v is Map<String, dynamic>) {
          try {
            final st = ReviewState.fromJson(v);
            if (st.topicId.isNotEmpty) reviews![k] = st;
          } catch (_) {
            // 跳过单条损坏的复习状态，不阻塞其余备份恢复。
          }
        }
      });
    }

    int? goal;
    if (p['dailyGoal'] is int) {
      goal = (p['dailyGoal'] as int).clamp(1, 99);
    }

    return _ParsedBackup(
      darkTheme: p['darkTheme'] is bool ? p['darkTheme'] as bool : null,
      reduceMotion:
          p['reduceMotion'] is bool ? p['reduceMotion'] as bool : null,
      dailyGoal: goal,
      aiBaseUrl: p['aiBaseUrl'] is String ? p['aiBaseUrl'] as String : null,
      aiModel: p['aiModel'] is String ? p['aiModel'] as String : null,
      masteredIds:
          s.containsKey('masteredIds') ? _readIds(s['masteredIds']) : null,
      bookmarkedTopicIds: s.containsKey('bookmarkedTopicIds')
          ? _readIds(s['bookmarkedTopicIds'])
          : null,
      bookmarkedTermIds: s.containsKey('bookmarkedTermIds')
          ? _readIds(s['bookmarkedTermIds'])
          : null,
      bookmarkedHotspotIds: s.containsKey('bookmarkedHotspotIds')
          ? _readIds(s['bookmarkedHotspotIds'])
          : null,
      readHotspotIds: s.containsKey('readHotspotIds')
          ? _readIds(s['readHotspotIds'])
          : null,
      topicNotes: notes,
      reviewStates: reviews,
      activePackId: s['activePackId'] is String &&
              (s['activePackId'] as String).isNotEmpty
          ? s['activePackId'] as String
          : null,
      activePackTitle: s['activePackTitle'] is String &&
              (s['activePackTitle'] as String).isNotEmpty
          ? s['activePackTitle'] as String
          : null,
    );
  }
}

class _BackupSnapshot {
  const _BackupSnapshot({
    required this.darkTheme,
    required this.reduceMotion,
    required this.dailyGoal,
    required this.aiModel,
    required this.masteredIds,
    required this.bookmarkedTopicIds,
    required this.bookmarkedTermIds,
    required this.bookmarkedHotspotIds,
    required this.readHotspotIds,
    required this.topicNotes,
    required this.reviewStates,
    required this.activePackId,
    required this.activePackTitle,
  });

  final bool darkTheme;
  final bool reduceMotion;
  final int dailyGoal;
  final String aiModel;
  final Set<String> masteredIds;
  final Set<String> bookmarkedTopicIds;
  final Set<String> bookmarkedTermIds;
  final Set<String> bookmarkedHotspotIds;
  final Set<String> readHotspotIds;
  final Map<String, String> topicNotes;
  final Map<String, ReviewState> reviewStates;
  final String activePackId;
  final String activePackTitle;
}
