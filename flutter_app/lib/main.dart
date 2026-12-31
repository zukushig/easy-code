import 'package:flutter/material.dart';
import 'data/ai_chat_service.dart';
import 'data/bundled_assets.dart';
import 'data/local_store.dart';
import 'data/pack_catalog_service.dart';
import 'screens/ai_screen.dart';
import 'screens/dict_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/pack_catalog_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/tech_hotspots_screen.dart';
import 'screens/terminal_screen.dart';
import 'theme/ink_weave_theme.dart';
import 'widgets/floating_tab_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  runApp(InkWeaveApp(store: store));
}

class InkWeaveApp extends StatefulWidget {
  const InkWeaveApp({super.key, this.store});

  final LocalStore? store;

  @override
  State<InkWeaveApp> createState() => _InkWeaveAppState();
}

class _InkWeaveAppState extends State<InkWeaveApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  int _selectedIndex = 0;
  late bool _darkTheme;
  late bool _reduceMotion;
  late int _dailyGoal;
  late String _activePackId;
  LoadedPackBundle? _loadedPack;
  late Set<String> _masteredIds;
  late Set<String> _bookmarkedTopicIds;
  late Set<String> _bookmarkedTermIds;
  late Map<String, String> _topicNotes;
  late AiEndpointConfig _aiConfig;

  @override
  void initState() {
    super.initState();
    final s = widget.store;
    _darkTheme = s?.darkTheme ?? false;
    _reduceMotion = s?.reduceMotion ?? false;
    _dailyGoal = s?.dailyGoal ?? 5;
    _loadedPack = s?.cachedActivePackBundle;
    _activePackId = _loadedPack?.packId ?? s?.activePackId ?? 'core.seed';
    _masteredIds = s?.masteredIds ?? <String>{};
    _bookmarkedTopicIds = s?.bookmarkedTopicIds ?? <String>{};
    _bookmarkedTermIds = s?.bookmarkedTermIds ?? <String>{};
    _topicNotes = s?.topicNotes ?? <String, String>{};
    if (_loadedPack == null) {
      _hydrateBundledSeed();
    }
    _aiConfig = AiEndpointConfig(
      baseUrl: s?.aiBaseUrl ?? '',
      model: s?.aiModel ?? 'gpt-4o-mini',
      apiKey: s?.aiApiKey ?? '',
    );
  }

  Future<void> _hydrateBundledSeed() async {
    final seed = await BundledAssets.loadCoreSeedPack();
    if (!mounted || seed == null || _loadedPack != null) return;
    setState(() {
      _loadedPack = seed;
      _activePackId = seed.packId;
    });
  }

  void _showToast(String message) {
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1800),
        ),
      );
  }

  void _openHotspots() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(builder: (_) => TechHotspotsScreen(store: widget.store)),
    );
  }

  void _openCatalog() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => PackCatalogScreen(
          store: widget.store,
          activePackId: _activePackId,
          onPackSelected: (LoadedPackBundle bundle) {
            setState(() {
              _activePackId = bundle.packId;
              _loadedPack = bundle;
            });
            widget.store?.setActivePackId(bundle.packId);
            widget.store?.setActivePackTitle(bundle.titleZh);
            widget.store?.setCachedActivePackBundle(bundle);
            _showToast('已切换至「${bundle.titleZh}」(${bundle.topics.length} 主题)');
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pack = _loadedPack;
    return MaterialApp(
      title: '玄猫格致 InkWeave',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      navigatorKey: _navKey,
      theme: InkWeaveTheme.light(),
      darkTheme: InkWeaveTheme.dark(),
      themeMode: _darkTheme ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              LearnScreen(
                topics: pack?.topics,
                edges: pack?.edges ?? const [],
                activePackTitle: pack?.titleZh,
                masteredIds: _masteredIds,
                bookmarkedIds: _bookmarkedTopicIds,
                dailyGoal: _dailyGoal,
                onToggleMastered: (id) {
                  setState(() {
                    if (!_masteredIds.remove(id)) _masteredIds.add(id);
                  });
                  widget.store?.setMasteredIds(_masteredIds);
                },
                onToggleBookmark: (id) {
                  setState(() {
                    if (!_bookmarkedTopicIds.remove(id)) {
                      _bookmarkedTopicIds.add(id);
                    }
                  });
                  widget.store?.setBookmarkedTopicIds(_bookmarkedTopicIds);
                },
                onOpenHotspots: _openHotspots,
                topicNotes: _topicNotes,
                onSaveNote: (id, note) {
                  setState(() {
                    final trimmed = note.trim();
                    if (trimmed.isEmpty) {
                      _topicNotes.remove(id);
                    } else {
                      _topicNotes[id] = trimmed;
                    }
                  });
                  widget.store?.setTopicNotes(_topicNotes);
                },
                onOpenCatalog: _openCatalog,
                onShowToast: _showToast,
              ),
              DictScreen(
                terms: pack?.terms,
                activePackTitle: pack?.titleZh,
                bookmarkedTermIds: _bookmarkedTermIds,
                onToggleBookmark: (id) {
                  setState(() {
                    if (!_bookmarkedTermIds.remove(id)) {
                      _bookmarkedTermIds.add(id);
                    }
                  });
                  widget.store?.setBookmarkedTermIds(_bookmarkedTermIds);
                },
                onShowToast: _showToast,
              ),
              TerminalScreen(
                examples: pack?.examples,
                activePackId: _activePackId,
                onShowToast: _showToast,
              ),
              AiScreen(
                topics: pack?.topics,
                aiConfig: _aiConfig,
                onSaveAiConfig: (cfg) {
                  setState(() => _aiConfig = cfg);
                  widget.store?.setAiBaseUrl(cfg.baseUrl);
                  widget.store?.setAiModel(cfg.model);
                  widget.store?.setAiApiKey(cfg.apiKey);
                },
                onShowToast: _showToast,
              ),
              ProfileScreen(
                darkTheme: _darkTheme,
                reduceMotion: _reduceMotion,
                masteredCount: _masteredIds.length,
                bookmarkedTopicCount: _bookmarkedTopicIds.length,
                bookmarkedTermCount: _bookmarkedTermIds.length,
                dailyGoal: _dailyGoal,
                activePackTitle: pack?.titleZh,
                totalTopicCount: pack?.topics.length,
                onSetDailyGoal: (g) {
                  setState(() => _dailyGoal = g);
                  widget.store?.setDailyGoal(g);
                },
                onToggleDarkTheme: (v) {
                  setState(() => _darkTheme = v);
                  widget.store?.setDarkTheme(v);
                },
                onToggleReduceMotion: (v) {
                  setState(() => _reduceMotion = v);
                  widget.store?.setReduceMotion(v);
                },
                onOpenHotspots: _openHotspots,
                onOpenCatalog: _openCatalog,
                onResetProgress: () {
                  setState(() => _masteredIds.clear());
                  widget.store?.setMasteredIds(_masteredIds);
                  _showToast('已重置已掌握进度');
                },
              ),
            ],
          ),
        ),
        bottomNavigationBar: FloatingTabBar(
          selectedIndex: _selectedIndex,
          reduceMotion: _reduceMotion,
          onSelect: (index) => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }
}
