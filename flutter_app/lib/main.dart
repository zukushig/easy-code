import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'data/ai_chat_service.dart';
import 'data/app_update_service.dart';
import 'data/github_easy_code_repo.dart';
import 'data/bundled_assets.dart';
import 'data/local_store.dart';
import 'models/codetree_models.dart';
import 'models/lesson_v2_models.dart';
import 'screens/lesson_player_screen.dart';
import 'data/review_scheduler.dart';
import 'data/pack_catalog_service.dart';
import 'data/remote_sandbox_runner_backend.dart';
import 'screens/ai_screen.dart';
import 'screens/dict_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/pack_catalog_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/tech_hotspots_screen.dart';
import 'screens/terminal_screen.dart';
import 'theme/ink_weave_theme.dart';
import 'theme/ink_weave_tokens.dart';
import 'widgets/floating_tab_bar.dart';
import 'widgets/ink_motion.dart';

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
  late int _dailyStudied;
  late String _activePackId;
  LoadedPackBundle? _loadedPack;
  late Set<String> _masteredIds;
  late Set<String> _bookmarkedTopicIds;
  late Set<String> _bookmarkedTermIds;
  late Map<String, String> _topicNotes;
  late Map<String, ReviewState> _reviewStates;
  Map<String, LessonV2> _lessonsByTopicId = const {};
  CodeExample? _injectedDrillExample;
  String? _injectedDrillLanguage;
  String? _injectedDrillValidationMode;
  String? _injectedDrillSolutionCode;
  int _injectedDrillToken = 0;
  String? _aiPrefillPrompt;
  String? _aiPrefillExtraContext;
  String? _aiPrefillExtraLabel;
  String? _aiPrefillTopicId;
  int _aiPrefillToken = 0;
  String? _learnFocusedTopicId;
  int _learnFocusToken = 0;
  String? _dictOpenTermId;
  int _dictOpenTermToken = 0;
  bool _aiKeyMemoryOnly = false;
  late AiEndpointConfig _aiConfig;
  late RunnerConfig _runnerConfig;
  bool _autoCheckUpdate = true;
  bool _checkingUpdate = false;
  AppReleaseInfo? _latestRelease;
  bool _hasUpdate = false;

  @override
  void initState() {
    super.initState();
    final s = widget.store;
    _darkTheme = s?.darkTheme ?? false;
    _reduceMotion = s?.reduceMotion ?? false;
    _dailyGoal = s?.dailyGoal ?? 5;
    _dailyStudied = s?.dailyStudiedCount ?? 0;
    _loadedPack = s?.cachedActivePackBundle;
    _activePackId = _loadedPack?.packId ?? s?.activePackId ?? 'core.seed';
    _masteredIds = s?.masteredIds ?? <String>{};
    _bookmarkedTopicIds = s?.bookmarkedTopicIds ?? <String>{};
    _bookmarkedTermIds = s?.bookmarkedTermIds ?? <String>{};
    _topicNotes = s?.topicNotes ?? <String, String>{};
    _reviewStates = s?.reviewStates ?? <String, ReviewState>{};
    if (_loadedPack != null && _loadedPack!.lessons.isNotEmpty) {
      _lessonsByTopicId = {for (final l in _loadedPack!.lessons) l.id: l};
    }
    if (_loadedPack == null) {
      _hydrateBundledSeed();
    }
    _aiConfig = AiEndpointConfig(
      baseUrl: s?.aiBaseUrl ?? '',
      model: s?.aiModel ?? 'gpt-4o-mini',
      apiKey: s?.aiApiKey ?? '',
    );
    _runnerConfig = RunnerConfig(
      enabled: s?.runnerEnabled ?? false,
      endpoint: s?.runnerEndpoint ?? '',
      apiKey: s?.runnerApiKey ?? '',
    );
    _autoCheckUpdate = s?.autoCheckUpdate ?? true;
    if (_autoCheckUpdate && s != null) {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final elapsed = nowMs - s.lastUpdateCheckMs;
      if (elapsed > const Duration(hours: 24).inMilliseconds) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _checkForAppUpdate(manual: false);
        });
      }
    }
    _aiKeyMemoryOnly = s?.aiApiKeyStoredInMemoryOnly ?? false;
    if (_aiKeyMemoryOnly) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showToast('安全存储不可用，API Key 仅保留在当前会话内存中，请重新保存接口配置');
      });
    }
  }

  Future<void> _checkForAppUpdate({required bool manual}) async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    final result = await AppUpdateService().checkForUpdate(
      currentVersion: InkWeaveTokens.documentVersion,
    );
    if (!mounted) return;
    if (result.status != AppUpdateStatus.failed) {
      widget.store?.setLastUpdateCheckMs(DateTime.now().millisecondsSinceEpoch);
    }
    final isNewAvailable = result.status == AppUpdateStatus.updateAvailable &&
        result.release != null;
    setState(() {
      _checkingUpdate = false;
      if (result.status != AppUpdateStatus.failed) {
        if (result.release != null) _latestRelease = result.release;
        _hasUpdate = isNewAvailable;
      }
    });
    final hasUpdate = isNewAvailable;
    if (hasUpdate) {
      final release = result.release!;
      if (manual) {
        final ctx = _navKey.currentContext;
        if (ctx != null && ctx.mounted) {
          ProfileScreen.showUpdateSheet(
            ctx,
            release: release,
            onDownloadApk: _downloadApk,
            onOpenReleasePage: () => _openExternalHttpsUrl(release.htmlUrl),
          );
        }
      } else {
        _showToast('发现新版本 ${release.tagName}，可前往「我的」下载 APK');
      }
    } else if (manual) {
      if (result.status == AppUpdateStatus.upToDate) {
        _showToast('当前已是最新版本（${InkWeaveTokens.documentVersion}）');
      } else {
        _showToast(result.message ?? '检查更新失败，请稍后重试');
      }
    }
  }

  Future<void> _openExternalHttpsUrl(String url) async {
    if (!GitHubEasyCodeRepo.isSafeHttpsUrl(url)) {
      _showToast('仅允许打开安全的 HTTPS 链接');
      return;
    }
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) {
        _showToast('未能拉起系统下载器，请手动打开 GitHub Releases');
      }
    } catch (_) {
      if (mounted) {
        _showToast('拉起系统下载器异常，请手动打开 GitHub Releases');
      }
    }
  }

  void _downloadApk(AppReleaseAsset asset) {
    _showToast('正在拉起下载：${asset.name}');
    _openExternalHttpsUrl(asset.downloadUrl);
  }

  Future<void> _hydrateBundledSeed() async {
    final seed = await BundledAssets.loadCoreSeedPack();
    if (!mounted || seed == null || _loadedPack != null) return;
    final lessons = await BundledAssets.loadCoreSeedLessons();
    if (!mounted) return;
    setState(() {
      _loadedPack = seed;
      _activePackId = seed.packId;
      _lessonsByTopicId = {for (final l in lessons) l.id: l};
    });
    final store = widget.store;
    if (store != null) {
      await store.setActivePackId(seed.packId);
      await store.setActivePackTitle(seed.titleZh);
    }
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

  void _openLesson(LessonV2 lesson) {
    _navKey.currentState?.push(
      InkSpringPageRoute<void>(
        reduceMotion: _reduceMotion,
        builder: (ctx) => LessonPlayerScreen(
          lesson: lesson,
          reduceMotion: _reduceMotion,
          onRateReview: (id, grade) {
            final next = ReviewScheduler.schedule(
              topicId: id,
              grade: grade,
              previous: _reviewStates[id],
            );
            widget.store?.incrementDailyStudied();
            setState(() {
              _reviewStates = {..._reviewStates, id: next};
              if (grade == ReviewGrade.good || grade == ReviewGrade.easy) {
                _masteredIds.add(id);
              }
              _dailyStudied =
                  widget.store?.dailyStudiedCount ?? (_dailyStudied + 1);
            });
            widget.store?.setReviewStates(_reviewStates);
            widget.store?.setMasteredIds(_masteredIds);
            _showToast(
                '已更新复习排期（稳定性 ${next.stabilityDays.toStringAsFixed(1)} 天）');
          },
          onOpenWorkbench: () {
            final drillExample = lesson.toDrillExample();
            _navKey.currentState?.popUntil((r) => r.isFirst);
            setState(() {
              _injectedDrillExample = drillExample;
              _injectedDrillLanguage = lesson.drill.language;
              _injectedDrillValidationMode = lesson.drill.validationMode;
              _injectedDrillSolutionCode = lesson.drill.solutionCode;
              _injectedDrillToken += 1;
              _selectedIndex = 2;
            });
          },
        ),
      ),
    );
  }

  void _openCodeInWorkbench(String code, String language,
      {String title = 'AI 代码片段'}) {
    setState(() {
      _injectedDrillExample = CodeExample(
        id: 'ai.snippet.${DateTime.now().millisecondsSinceEpoch}',
        titleZh: title,
        explanationZh: '来自对话或词典的代码片段，可直接编辑运行。',
        code: code,
        expectedOutput: '',
        isDrill: true,
      );
      _injectedDrillLanguage = language.trim().isEmpty ? 'python' : language;
      _injectedDrillValidationMode = 'free';
      _injectedDrillSolutionCode = null;
      _injectedDrillToken += 1;
      _selectedIndex = 2;
    });
  }

  void _askAiAboutHotspot(TechHotspotItem item) {
    if (_navKey.currentState?.canPop() ?? false) {
      _navKey.currentState?.pop();
    }
    setState(() {
      _aiPrefillPrompt = '请用通俗中文拆解这篇技术热点，并说明核心概念与实践影响。';
      _aiPrefillExtraContext =
          '标题：${item.title}\n来源：${item.source}\n摘要：${item.summary}';
      _aiPrefillExtraLabel = '热点：${item.title}';
      _aiPrefillTopicId = null;
      _aiPrefillToken += 1;
      _selectedIndex = 3;
    });
  }

  void _askAiAboutTerm(TermItem term) {
    final defEn = term.definitionEn.trim();
    setState(() {
      _aiPrefillPrompt =
          '请用生活例子讲透「${term.localizedName}（${term.displayName}）」，并给一段最小代码示例。';
      _aiPrefillExtraContext = defEn.isEmpty
          ? '术语定义：${term.definitionZh}'
          : '术语定义：${term.definitionZh}\nEN: $defEn';
      _aiPrefillExtraLabel = '术语：${term.localizedName}';
      _aiPrefillTopicId = term.topicIds.isNotEmpty ? term.topicIds.first : null;
      _aiPrefillToken += 1;
      _selectedIndex = 3;
    });
  }

  void _openHotspots() {
    _navKey.currentState?.push(
      InkSpringPageRoute<void>(
        reduceMotion: _reduceMotion,
        builder: (_) => TechHotspotsScreen(
          store: widget.store,
          onAskAiAboutHotspot: _askAiAboutHotspot,
          onOpenPack: (_) => _openCatalog(),
          topicNotes: _topicNotes,
          onSaveNote: (key, note) {
            setState(() {
              final trimmed = note.trim();
              if (trimmed.isEmpty) {
                _topicNotes.remove(key);
              } else {
                _topicNotes[key] = trimmed;
              }
            });
            widget.store?.setTopicNotes(_topicNotes);
          },
        ),
      ),
    );
  }

  void _openCatalog() {
    _navKey.currentState?.push(
      InkSpringPageRoute<void>(
        reduceMotion: _reduceMotion,
        builder: (_) => PackCatalogScreen(
          store: widget.store,
          activePackId: _activePackId,
          onPackSelected: (LoadedPackBundle bundle) {
            setState(() {
              _activePackId = bundle.packId;
              _loadedPack = bundle;
              _lessonsByTopicId = {for (final l in bundle.lessons) l.id: l};
              _injectedDrillExample = null;
              _injectedDrillLanguage = null;
              _injectedDrillValidationMode = null;
              _injectedDrillSolutionCode = null;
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
              TickerMode(
                enabled: _selectedIndex == 0,
                child: LearnScreen(
                topics: pack?.topics,
                terms: pack?.terms,
                edges: pack?.edges ?? const [],
                activePackTitle: pack?.titleZh,
                masteredIds: _masteredIds,
                bookmarkedIds: _bookmarkedTopicIds,
                reviewStates: _reviewStates,
                lessonsByTopicId: _lessonsByTopicId,
                onOpenLesson: _openLesson,
                onOpenDictTab: (termId) {
                  _navKey.currentState?.popUntil((r) => r.isFirst);
                  setState(() {
                    _dictOpenTermId = termId;
                    _dictOpenTermToken += 1;
                    _selectedIndex = 1;
                  });
                },
                onRateReview: (id, grade) {
                  final next = ReviewScheduler.schedule(
                    topicId: id,
                    grade: grade,
                    previous: _reviewStates[id],
                  );
                  widget.store?.incrementDailyStudied();
                  setState(() {
                    _reviewStates = {..._reviewStates, id: next};
                    if (grade == ReviewGrade.good ||
                        grade == ReviewGrade.easy) {
                      _masteredIds.add(id);
                    }
                    _dailyStudied =
                        widget.store?.dailyStudiedCount ?? (_dailyStudied + 1);
                  });
                  widget.store?.setReviewStates(_reviewStates);
                  widget.store?.setMasteredIds(_masteredIds);
                  _showToast(
                      '已更新复习排期（稳定性 ${next.stabilityDays.toStringAsFixed(1)} 天）');
                },
                dailyGoal: _dailyGoal,
                onToggleMastered: (id) {
                  final wasMastered = _masteredIds.contains(id);
                  if (!wasMastered) widget.store?.incrementDailyStudied();
                  setState(() {
                    if (wasMastered) {
                      _masteredIds.remove(id);
                    } else {
                      _masteredIds.add(id);
                    }
                    _dailyStudied = widget.store?.dailyStudiedCount ??
                        (wasMastered ? _dailyStudied : _dailyStudied + 1);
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
                externalFocusedTopicId: _learnFocusedTopicId,
                externalFocusToken: _learnFocusToken,
                reduceMotion: _reduceMotion,
                ),
              ),
              DictScreen(
                terms: pack?.terms,
                examples: pack?.examples,
                topics: pack?.topics,
                activePackTitle: pack?.titleZh,
                bookmarkedTermIds: _bookmarkedTermIds,
                reviewStates: _reviewStates,
                onRateTermReview: (termId, grade) {
                  final key = 'term:$termId';
                  final next = ReviewScheduler.schedule(
                    topicId: key,
                    grade: grade,
                    previous: _reviewStates[key],
                  );
                  widget.store?.incrementDailyStudied();
                  setState(() {
                    _reviewStates = {..._reviewStates, key: next};
                    _dailyStudied =
                        widget.store?.dailyStudiedCount ?? (_dailyStudied + 1);
                  });
                  widget.store?.setReviewStates(_reviewStates);
                },
                onToggleBookmark: (id) {
                  setState(() {
                    if (!_bookmarkedTermIds.remove(id)) {
                      _bookmarkedTermIds.add(id);
                    }
                  });
                  widget.store?.setBookmarkedTermIds(_bookmarkedTermIds);
                },
                onOpenExampleInWorkbench: (ex) {
                  setState(() {
                    _injectedDrillExample = ex;
                    _injectedDrillLanguage = 'python';
                    _injectedDrillValidationMode = 'contains';
                    _injectedDrillSolutionCode = null;
                    _injectedDrillToken += 1;
                    _selectedIndex = 2;
                  });
                },
                onOpenTopicInLearn: (topicId) {
                  setState(() {
                    _learnFocusedTopicId = topicId;
                    _learnFocusToken += 1;
                    _selectedIndex = 0;
                  });
                },
                onAskAiAboutTerm: _askAiAboutTerm,
                aiConfigured: _aiConfig.isConfigured,
                onShowToast: _showToast,
                externalOpenTermId: _dictOpenTermId,
                externalOpenTermToken: _dictOpenTermToken,
              ),
              TerminalScreen(
                examples: pack?.examples,
                activePackId: _activePackId,
                aiConfig: _aiConfig,
                runnerBackend: RemoteSandboxRunnerBackend(config: _runnerConfig),
                runnerConfig: _runnerConfig,
                onSaveRunnerConfig: (cfg) async {
                  setState(() => _runnerConfig = cfg);
                  widget.store?.setRunnerEnabled(cfg.enabled);
                  widget.store?.setRunnerEndpoint(cfg.endpoint);
                  await widget.store?.setRunnerApiKey(cfg.apiKey);
                  if (!mounted) return;
                  if (widget.store?.runnerApiKeyStoredInMemoryOnly ?? false) {
                    _showToast('安全存储不可用，沙箱 API Key 仅在当前会话内存中保留');
                  } else {
                    _showToast(cfg.isConfigured ? '已启用远端代码沙箱' : '已切换为本地规则引擎');
                  }
                },
                injectedExample: _injectedDrillExample,
                injectedLanguage: _injectedDrillLanguage,
                injectedValidationMode: _injectedDrillValidationMode,
                injectedSolutionCode: _injectedDrillSolutionCode,
                injectedExampleToken: _injectedDrillToken,
                onShowToast: _showToast,
              ),
              AiScreen(
                topics: pack?.topics,
                aiConfig: _aiConfig,
                reduceMotion: _reduceMotion,
                prefillPrompt: _aiPrefillPrompt,
                prefillExtraContext: _aiPrefillExtraContext,
                prefillExtraLabel: _aiPrefillExtraLabel,
                prefillTopicId: _aiPrefillTopicId,
                prefillToken: _aiPrefillToken,
                onOpenCodeInWorkbench: _openCodeInWorkbench,
                onSaveAsNote: (id, note) {
                  setState(() {
                    final trimmed = note.trim();
                    if (trimmed.isNotEmpty) {
                      _topicNotes[id] = trimmed;
                    }
                  });
                  widget.store?.setTopicNotes(_topicNotes);
                },
                onSaveAiConfig: (cfg) async {
                  setState(() => _aiConfig = cfg);
                  widget.store?.setAiBaseUrl(cfg.baseUrl);
                  widget.store?.setAiModel(cfg.model);
                  await widget.store?.setAiApiKey(cfg.apiKey);
                  if (mounted &&
                      (widget.store?.aiApiKeyStoredInMemoryOnly ?? false)) {
                    _showToast('安全存储不可用，API Key 仅在当前会话内存中保留');
                  }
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
                dailyStudiedCount: _dailyStudied,
                activePackTitle: pack?.titleZh,
                totalTopicCount: pack?.topics.length,
                onSetDailyGoal: (g) {
                  final clamped = g.clamp(1, 99);
                  setState(() => _dailyGoal = clamped);
                  widget.store?.setDailyGoal(clamped);
                },
                onToggleDarkTheme: (v) {
                  setState(() => _darkTheme = v);
                  widget.store?.setDarkTheme(v);
                },
                onToggleReduceMotion: (v) {
                  setState(() => _reduceMotion = v);
                  widget.store?.setReduceMotion(v);
                },
                autoCheckUpdate: _autoCheckUpdate,
                onToggleAutoCheckUpdate: (v) {
                  setState(() => _autoCheckUpdate = v);
                  widget.store?.setAutoCheckUpdate(v);
                },
                latestRelease: _latestRelease,
                hasUpdate: _hasUpdate,
                checkingUpdate: _checkingUpdate,
                onCheckUpdate: () => _checkForAppUpdate(manual: true),
                onDownloadApk: _downloadApk,
                onOpenReleasePage: _openExternalHttpsUrl,
                onOpenHotspots: _openHotspots,
                onOpenCatalog: _openCatalog,
                onResetProgress: () {
                  setState(() => _masteredIds.clear());
                  widget.store?.setMasteredIds(_masteredIds);
                  _showToast('已重置已掌握进度');
                },
                onClearCaches: () async {
                  await widget.store?.clearContentCaches();
                  _showToast('已清理离线缓存（进度与笔记已保留）');
                },
                onExportBackup: widget.store == null
                    ? null
                    : () => widget.store!.exportBackupJson(),
                onImportBackup: widget.store == null
                    ? null
                    : (raw) async {
                        final s = widget.store!;
                        final ok = await s.importBackupJson(raw);
                        if (!ok || !mounted) return ok;
                        final cachedPack = s.cachedActivePackBundle;
                        final importedPackId = s.activePackId;
                        final matchingPack =
                            (cachedPack != null && cachedPack.packId == importedPackId)
                                ? cachedPack
                                : null;
                        setState(() {
                          _darkTheme = s.darkTheme;
                          _reduceMotion = s.reduceMotion;
                          _dailyGoal = s.dailyGoal;
                          _dailyStudied = s.dailyStudiedCount;
                          _masteredIds = s.masteredIds;
                          _bookmarkedTopicIds = s.bookmarkedTopicIds;
                          _bookmarkedTermIds = s.bookmarkedTermIds;
                          _topicNotes = s.topicNotes;
                          _reviewStates = s.reviewStates;
                          _activePackId = matchingPack?.packId ?? 'core.seed';
                          _loadedPack = matchingPack;
                          _lessonsByTopicId = matchingPack != null
                              ? {for (final l in matchingPack.lessons) l.id: l}
                              : const {};
                          _injectedDrillExample = null;
                          _injectedDrillLanguage = null;
                          _injectedDrillValidationMode = null;
                          _injectedDrillSolutionCode = null;
                          _aiConfig = AiEndpointConfig(
                            baseUrl: s.aiBaseUrl,
                            model: s.aiModel,
                            apiKey: s.aiApiKey,
                          );
                        });
                        // 恢复备份后若缓存包缺失或与导入包不一致，回退载入内置种子包，避免串包。
                        if (matchingPack == null) {
                          await _hydrateBundledSeed();
                          if (mounted && importedPackId != 'core.seed') {
                            _showToast('导入的当前知识包在本机无缓存，已切换为内置种子包');
                          }
                        }
                        return true;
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
