import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'pack_catalog_service.dart';

/// 基于 SharedPreferences 的本地离线持久化层，保存主题、进度、收藏、笔记、知识包与热点缓存。
class LocalStore {
  LocalStore._(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStore._(prefs);
  }

  static const _kDarkTheme = 'pref_dark_theme';
  static const _kReduceMotion = 'pref_reduce_motion';
  static const _kDailyGoal = 'pref_daily_goal';
  static const _kMasteredIds = 'state_mastered_ids';
  static const _kBookmarkedTopics = 'state_bookmarked_topics';
  static const _kBookmarkedTerms = 'state_bookmarked_terms';
  static const _kBookmarkedHotspots = 'state_bookmarked_hotspots';
  static const _kTopicNotes = 'state_topic_notes_json';
  static const _kActivePackId = 'state_active_pack_id';
  static const _kActivePackTitle = 'state_active_pack_title';
  static const _kActivePackBundle = 'cache_active_pack_bundle_json';
  static const _kHotspotsEtag = 'cache_hotspots_etag';
  static const _kHotspotsJson = 'cache_hotspots_json';
  static const _kCatalogJson = 'cache_catalog_json';
  static const _kAiBaseUrl = 'pref_ai_base_url';
  static const _kAiModel = 'pref_ai_model';
  static const _kAiApiKey = 'pref_ai_api_key';

  bool get darkTheme => _prefs.getBool(_kDarkTheme) ?? false;
  Future<void> setDarkTheme(bool value) => _prefs.setBool(_kDarkTheme, value);

  bool get reduceMotion => _prefs.getBool(_kReduceMotion) ?? false;
  Future<void> setReduceMotion(bool value) =>
      _prefs.setBool(_kReduceMotion, value);

  int get dailyGoal => _prefs.getInt(_kDailyGoal) ?? 5;
  Future<void> setDailyGoal(int value) => _prefs.setInt(_kDailyGoal, value);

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

  String? get cachedCatalogJson => _prefs.getString(_kCatalogJson);
  Future<void> setCachedCatalogJson(String raw) =>
      _prefs.setString(_kCatalogJson, raw);

  String get aiBaseUrl => _prefs.getString(_kAiBaseUrl) ?? '';
  Future<void> setAiBaseUrl(String value) => _prefs.setString(_kAiBaseUrl, value);

  String get aiModel => _prefs.getString(_kAiModel) ?? 'gpt-4o-mini';
  Future<void> setAiModel(String value) => _prefs.setString(_kAiModel, value);

  String get aiApiKey => _prefs.getString(_kAiApiKey) ?? '';
  Future<void> setAiApiKey(String value) => _prefs.setString(_kAiApiKey, value);
}
