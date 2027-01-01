#!/usr/bin/env python3
"""一键把 design/android/ 工程骨架与内置种子包组装为可导入 Android Studio 的 Gradle 多模块工程。"""

from __future__ import annotations

import argparse
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ANDROID_SRC = ROOT / "design/android"

MODULE_MAP = {
    "InkWeaveTokens.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/InkWeaveTokens.kt",
    "InkWeaveTheme.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/InkWeaveTheme.kt",
    "InkWeaveModels.kt": "core/model/src/main/kotlin/ink/inkweave/codetree/core/model/InkWeaveModels.kt",
    "LiveSyncVerifier.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/LiveSyncVerifier.kt",
    "InkWeaveDatabase.kt": "core/database/src/main/kotlin/ink/inkweave/codetree/core/database/InkWeaveDatabase.kt",
    "KnowledgeCloudLayout.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/KnowledgeCloudLayout.kt",
    "KnowledgeCloudCanvas.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/KnowledgeCloudCanvas.kt",
    "DictionarySearchEngine.kt": "feature/dict/src/main/kotlin/ink/inkweave/codetree/feature/dict/DictionarySearchEngine.kt",
    "SafeTerminalEngine.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/SafeTerminalEngine.kt",
    "AiAssistantClient.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/AiAssistantClient.kt",
    "LiveSyncRepository.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/LiveSyncRepository.kt",
    "DeclarativePluginValidator.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/DeclarativePluginValidator.kt",
    "InkWeaveAppShell.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/InkWeaveAppShell.kt",
    "InkWeaveContractTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/InkWeaveContractTest.kt",
    "KnowledgeCloudLayoutTest.kt": "feature/learn/src/test/kotlin/ink/inkweave/codetree/feature/learn/KnowledgeCloudLayoutTest.kt",
    "SafeTerminalAndDictTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/SafeTerminalAndDictTest.kt",
    "DeclarativePluginValidatorTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/DeclarativePluginValidatorTest.kt",
    "PackJsonLoader.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackJsonLoader.kt",
    "LearningProgressTracker.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/LearningProgressTracker.kt",
    "TopicDetailScreen.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/TopicDetailScreen.kt",
    "TerminalAndDictScreens.kt": "feature/dict/src/main/kotlin/ink/inkweave/codetree/feature/ui/TerminalAndDictScreens.kt",
    "AiAndPacksScreens.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ui/AiAndPacksScreens.kt",
    "LearningProgressTrackerTest.kt": "feature/learn/src/test/kotlin/ink/inkweave/codetree/feature/learn/LearningProgressTrackerTest.kt",
    "InkWeaveViewModel.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/InkWeaveViewModel.kt",
    "AppNavigationGraph.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AppNavigationGraph.kt",
    "SecureKeystoreVault.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/SecureKeystoreVault.kt",
    "InkWeaveStorageBackup.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/InkWeaveStorageBackup.kt",
    "PlayInAppUpdateCoordinator.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PlayInAppUpdateCoordinator.kt",
    "EndToEndSmokeTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/EndToEndSmokeTest.kt",
    "MainActivity.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/MainActivity.kt",
    "InkWeaveApplication.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/InkWeaveApplication.kt",
    "LiveSyncWorker.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/LiveSyncWorker.kt",
    "OpenAiSseClient.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/OpenAiSseClient.kt",
    "AndroidAppBuildTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/AndroidAppBuildTest.kt",
    "InkWeaveDao.kt": "core/database/src/main/kotlin/ink/inkweave/codetree/core/database/InkWeaveDao.kt",
    "HttpLiveFeedTransport.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/HttpLiveFeedTransport.kt",
    "OnboardingScreen.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/OnboardingScreen.kt",
    "AchievementsScreen.kt": "app/src/main/kotlin/ink/inkweave/codetree/feature/ui/AchievementsScreen.kt",
    "LiveFeedTransportTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/LiveFeedTransportTest.kt",
    "PackManagerScreen.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/ui/PackManagerScreen.kt",
    "SettingsAndUpdateScreen.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/ui/SettingsAndUpdateScreen.kt",
    "TermDictionaryFtsDao.kt": "core/database/src/main/kotlin/ink/inkweave/codetree/core/database/TermDictionaryFtsDao.kt",
    "PackAndFtsTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/PackAndFtsTest.kt",
    "TopicQuizEngine.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/TopicQuizEngine.kt",
    "OfflinePackImporter.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/OfflinePackImporter.kt",
    "DiagnosticExportService.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/DiagnosticExportService.kt",
    "QuizAndImporterTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/QuizAndImporterTest.kt",
    "TopicQuizScreen.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicQuizScreen.kt",
    "CodeSandboxHighlightEngine.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/CodeSandboxHighlightEngine.kt",
    "LearningPathPlanner.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/LearningPathPlanner.kt",
    "PlannerAndHighlightTest.kt": "feature/learn/src/test/kotlin/ink/inkweave/codetree/feature/learn/PlannerAndHighlightTest.kt",
    "KnowledgeCloudFilterBar.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/KnowledgeCloudFilterBar.kt",
    "StreakAndGoalEngine.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/StreakAndGoalEngine.kt",
    "PackRollbackManager.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackRollbackManager.kt",
    "StreakAndRollbackTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/StreakAndRollbackTest.kt",
    "LearningPathScreen.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/LearningPathScreen.kt",
    "OfflineTerminalSandboxScreen.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/ui/OfflineTerminalSandboxScreen.kt",
    "PackCatalogSearchEngine.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackCatalogSearchEngine.kt",
    "CatalogAndPathUiTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/CatalogAndPathUiTest.kt",
    "TermDetailSheet.kt": "feature/dict/src/main/kotlin/ink/inkweave/codetree/feature/ui/TermDetailSheet.kt",
    "SyncConflictResolver.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/SyncConflictResolver.kt",
    "StudyReminderScheduler.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/StudyReminderScheduler.kt",
    "ConflictAndReminderTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/ConflictAndReminderTest.kt",
    "TopicBookmarkDao.kt": "core/database/src/main/kotlin/ink/inkweave/codetree/core/database/TopicBookmarkDao.kt",
    "StudyNotesAndBookmarksScreen.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/StudyNotesAndBookmarksScreen.kt",
    "PackDependencyResolver.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackDependencyResolver.kt",
    "BookmarkAndDependencyTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/BookmarkAndDependencyTest.kt",
    "StudyNoteMarkdownExporter.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/StudyNoteMarkdownExporter.kt",
    "DeepLinkRouter.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/DeepLinkRouter.kt",
    "KnowledgeCloudPhysicsStep.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/KnowledgeCloudPhysicsStep.kt",
    "DeepLinkAndPhysicsTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/DeepLinkAndPhysicsTest.kt",
    "ReviewQueueEngine.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/ReviewQueueEngine.kt",
    "DailyReviewScreen.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/DailyReviewScreen.kt",
    "JsonSchemaLiteValidator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/JsonSchemaLiteValidator.kt",
    "ReviewQueueAndValidatorTest.kt": "feature/learn/src/test/kotlin/ink/inkweave/codetree/feature/learn/ReviewQueueAndValidatorTest.kt",
    "TopicRecommendationEngine.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/TopicRecommendationEngine.kt",
    "OfflineBundleExporter.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/OfflineBundleExporter.kt",
    "AccessibilityAndMotionPolicy.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/AccessibilityAndMotionPolicy.kt",
    "RecommendationAndMotionTest.kt": "feature/learn/src/test/kotlin/ink/inkweave/codetree/feature/learn/RecommendationAndMotionTest.kt",
    "TopicMasteryHeatmapScreen.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicMasteryHeatmapScreen.kt",
    "AiPromptBudgetManager.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/AiPromptBudgetManager.kt",
    "NetworkConnectivityMonitor.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/NetworkConnectivityMonitor.kt",
    "BudgetAndConnectivityTest.kt": "feature/ai/src/test/kotlin/ink/inkweave/codetree/feature/ai/BudgetAndConnectivityTest.kt",
    "TopicExampleRunnerBridge.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TopicExampleRunnerBridge.kt",
    "PackIntegrityAuditWorker.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackIntegrityAuditWorker.kt",
    "AppErrorBanner.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/AppErrorBanner.kt",
    "RunnerAndAuditTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/RunnerAndAuditTest.kt",
    "TopicBookmarkSyncAdapter.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicBookmarkSyncAdapter.kt",
    "InkyMascotMoodMapper.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/InkyMascotMoodMapper.kt",
    "OfflinePackDiffCalculator.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/OfflinePackDiffCalculator.kt",
    "SyncAdapterAndDiffTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/SyncAdapterAndDiffTest.kt",
    "TopicFlashcardScreen.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicFlashcardScreen.kt",
    "KnowledgeCloudMinimapMath.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/KnowledgeCloudMinimapMath.kt",
    "AppReleaseNotesRegistry.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/AppReleaseNotesRegistry.kt",
    "FlashcardAndMinimapTest.kt": "feature/learn/src/test/kotlin/ink/inkweave/codetree/feature/learn/FlashcardAndMinimapTest.kt",
    "TopicMasteryDao.kt": "core/database/src/main/kotlin/ink/inkweave/codetree/core/database/TopicMasteryDao.kt",
    "QuickJumpCommandPalette.kt": "app/src/main/kotlin/ink/inkweave/codetree/feature/ui/QuickJumpCommandPalette.kt",
    "OnboardingChecklistState.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/OnboardingChecklistState.kt",
    "MasteryDaoAndOnboardingTest.kt": "feature/learn/src/test/kotlin/ink/inkweave/codetree/feature/learn/MasteryDaoAndOnboardingTest.kt",
    "TopicShareCardFormatter.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicShareCardFormatter.kt",
    "PracticeSandboxHistoryDao.kt": "core/database/src/main/kotlin/ink/inkweave/codetree/core/database/PracticeSandboxHistoryDao.kt",
    "UiEmptyStateCard.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/UiEmptyStateCard.kt",
    "ShareAndHistoryTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/ShareAndHistoryTest.kt",
    "TopicQuizHistoryDao.kt": "core/database/src/main/kotlin/ink/inkweave/codetree/core/database/TopicQuizHistoryDao.kt",
    "AppStartupOrchestrator.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AppStartupOrchestrator.kt",
    "LocaleFormattingHelper.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/LocaleFormattingHelper.kt",
    "StartupAndFormattingTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/StartupAndFormattingTest.kt",
    "TopicGraphSubtreeExtractor.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/TopicGraphSubtreeExtractor.kt",
    "PackDownloadRetryPolicy.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackDownloadRetryPolicy.kt",
    "StudySessionTimerTracker.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/StudySessionTimerTracker.kt",
    "SubtreeAndRetryTest.kt": "feature/learn/src/test/kotlin/ink/inkweave/codetree/feature/learn/SubtreeAndRetryTest.kt",
    "TopicProgressBarRow.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/TopicProgressBarRow.kt",
    "PackFeedSignatureVerifier.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackFeedSignatureVerifier.kt",
    "SearchHistoryStore.kt": "feature/dict/src/main/kotlin/ink/inkweave/codetree/feature/dict/SearchHistoryStore.kt",
    "SignatureAndHistoryStoreTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/SignatureAndHistoryStoreTest.kt",
    "TopicDifficultyBadge.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/TopicDifficultyBadge.kt",
    "OfflineStorageQuotaManager.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/OfflineStorageQuotaManager.kt",
    "DomainOverviewScreen.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/DomainOverviewScreen.kt",
    "QuotaAndDomainOverviewTest.kt": "feature/packs/src/test/kotlin/ink/inkweave/codetree/feature/packs/QuotaAndDomainOverviewTest.kt",
    "TopicExampleComparisonCard.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicExampleComparisonCard.kt",
    "UserPreferenceStore.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/UserPreferenceStore.kt",
    "OfflinePackCatalogCache.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/OfflinePackCatalogCache.kt",
    "PreferenceAndCatalogCacheTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/PreferenceAndCatalogCacheTest.kt",
    "PackDownloadProgressCard.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackDownloadProgressCard.kt",
    "TopicDependencyGraphValidator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicDependencyGraphValidator.kt",
    "TerminalOutputHighlighter.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalOutputHighlighter.kt",
    "GraphValidatorAndHighlighterTest.kt": "feature/terminal/src/test/kotlin/ink/inkweave/codetree/feature/terminal/GraphValidatorAndHighlighterTest.kt",
    "PackCatalogFilterChipBar.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackCatalogFilterChipBar.kt",
    "OfflineReviewCadencePlanner.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/OfflineReviewCadencePlanner.kt",
    "TopicQuizScoreSummaryCard.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicQuizScoreSummaryCard.kt",
    "StudyStreakAndFilterTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/StudyStreakAndFilterTest.kt",
    "AiTutorContextBuilder.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/AiTutorContextBuilder.kt",
    "PackIntegrityVerifier.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackIntegrityVerifier.kt",
    "KnowledgeCloudToolbarOverlay.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/KnowledgeCloudToolbarOverlay.kt",
    "TutorContextAndIntegrityTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/TutorContextAndIntegrityTest.kt",
    "PackSearchRanker.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackSearchRanker.kt",
    "TerminalInputCommandParser.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalInputCommandParser.kt",
    "TopicObjectiveChecklistCard.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicObjectiveChecklistCard.kt",
    "RankerAndTerminalParserTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/RankerAndTerminalParserTest.kt",
    "PackMirrorFailoverSelector.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackMirrorFailoverSelector.kt",
    "DictionaryFuzzyMatcher.kt": "feature/dict/src/main/kotlin/ink/inkweave/codetree/feature/dict/DictionaryFuzzyMatcher.kt",
    "InkyStudyTipBanner.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/InkyStudyTipBanner.kt",
    "MirrorAndDictionaryTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/MirrorAndDictionaryTest.kt",
    "PackUpdateDiffBanner.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackUpdateDiffBanner.kt",
    "SpacedRepetitionScheduler.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/SpacedRepetitionScheduler.kt",
    "CodeSnippetCopyAndShareBar.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/CodeSnippetCopyAndShareBar.kt",
    "SpacedRepetitionSchedulerTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/SpacedRepetitionSchedulerTest.kt",
    "PackStorageFootprintCard.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackStorageFootprintCard.kt",
    "TopicNoteTagExtractor.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicNoteTagExtractor.kt",
    "QuizOptionButtonGroup.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/QuizOptionButtonGroup.kt",
    "NoteTagExtractorTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/NoteTagExtractorTest.kt",
    "TopicLearningPathProgressBar.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicLearningPathProgressBar.kt",
    "PackManifestVersionComparator.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackManifestVersionComparator.kt",
    "SandboxExecutionTimeoutGuard.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/SandboxExecutionTimeoutGuard.kt",
    "VersionComparatorAndGuardTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/VersionComparatorAndGuardTest.kt",
    "TopicPrerequisitesChipRow.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicPrerequisitesChipRow.kt",
    "OfflineGlossaryIndexBuilder.kt": "feature/dict/src/main/kotlin/ink/inkweave/codetree/feature/dict/OfflineGlossaryIndexBuilder.kt",
    "PackFeedDeltaPlanner.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackFeedDeltaPlanner.kt",
    "GlossaryIndexAndDeltaPlannerTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/GlossaryIndexAndDeltaPlannerTest.kt",
    "TopicDifficultyFilterChips.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicDifficultyFilterChips.kt",
    "PackBackupArchiveManifest.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackBackupArchiveManifest.kt",
    "AiResponseCitationParser.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/AiResponseCitationParser.kt",
    "BackupManifestAndCitationTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/BackupManifestAndCitationTest.kt",
    "PackDownloadQueueManager.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackDownloadQueueManager.kt",
    "TopicStudyTimeEstimator.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicStudyTimeEstimator.kt",
    "DictionaryTermDetailCard.kt": "feature/dict/src/main/kotlin/ink/inkweave/codetree/feature/dict/DictionaryTermDetailCard.kt",
    "QueueManagerAndEstimatorTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/QueueManagerAndEstimatorTest.kt",
    "PackMirrorHealthStore.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackMirrorHealthStore.kt",
    "TopicStudySessionSummaryCard.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicStudySessionSummaryCard.kt",
    "TerminalSnippetPresetSelector.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalSnippetPresetSelector.kt",
    "MirrorHealthStoreTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/MirrorHealthStoreTest.kt",
    "PackCategorySectionHeader.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackCategorySectionHeader.kt",
    "TopicReviewDueFilter.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicReviewDueFilter.kt",
    "AiPromptTemplatePicker.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/AiPromptTemplatePicker.kt",
    "ReviewDueFilterTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/ReviewDueFilterTest.kt",
    "PackSyncWatermarkStore.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackSyncWatermarkStore.kt",
    "TopicBookmarkFilterBar.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicBookmarkFilterBar.kt",
    "CodeSandboxHistoryEntryCard.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/CodeSandboxHistoryEntryCard.kt",
    "SyncWatermarkStoreTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/SyncWatermarkStoreTest.kt",
    "TopicMasteryProgressRing.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicMasteryProgressRing.kt",
    "OfflinePackMigrationPlan.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/OfflinePackMigrationPlan.kt",
    "AiTokenCostEstimator.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/AiTokenCostEstimator.kt",
    "MigrationAndTokenEstimatorTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/MigrationAndTokenEstimatorTest.kt",
    "PackUninstallCleanupPlanner.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackUninstallCleanupPlanner.kt",
    "TopicQuickJumpBottomSheet.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicQuickJumpBottomSheet.kt",
    "InkyDailyGoalProgressBar.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/InkyDailyGoalProgressBar.kt",
    "UninstallCleanupPlannerTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/UninstallCleanupPlannerTest.kt",
    "TopicStudyReminderPlanner.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicStudyReminderPlanner.kt",
    "PackMirrorLatencySparkline.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackMirrorLatencySparkline.kt",
    "CodeExampleOutputDiffView.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/CodeExampleOutputDiffView.kt",
    "StudyReminderPlannerTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/StudyReminderPlannerTest.kt",
    "PackCatalogSortOrderPicker.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackCatalogSortOrderPicker.kt",
    "TopicNoteExportFormatter.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicNoteExportFormatter.kt",
    "AiSafetyDisclaimerBanner.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/AiSafetyDisclaimerBanner.kt",
    "CatalogSortAndNoteExportTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/CatalogSortAndNoteExportTest.kt",
    "PackCatalogBadgeRow.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackCatalogBadgeRow.kt",
    "TopicQuizStreakTracker.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/ui/TopicQuizStreakTracker.kt",
    "OfflineTerminalClearConfirmBar.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/OfflineTerminalClearConfirmBar.kt",
    "QuizStreakTrackerTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/QuizStreakTrackerTest.kt",
    "PackFeedbackPromptBanner.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackFeedbackPromptBanner.kt",
    "TopicMasteryDecayEstimator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicMasteryDecayEstimator.kt",
    "TerminalFontScaleControls.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalFontScaleControls.kt",
    "MasteryDecayEstimatorTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/MasteryDecayEstimatorTest.kt",
    "PackMirrorLatencyComparator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackMirrorLatencyComparator.kt",
    "TopicStudyStreakBadge.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/TopicStudyStreakBadge.kt",
    "TerminalCommandAutoCompleter.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalCommandAutoCompleter.kt",
    "MirrorLatencyAndAutoCompleteTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/MirrorLatencyAndAutoCompleteTest.kt",
    "TopicAccessibilityLabelBuilder.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicAccessibilityLabelBuilder.kt",
    "PackDiffSummarySheet.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackDiffSummarySheet.kt",
    "TerminalOutputSearchFilter.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalOutputSearchFilter.kt",
    "AccessibilityAndOutputFilterTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/AccessibilityAndOutputFilterTest.kt",
    "PackCatalogBatchSelector.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/PackCatalogBatchSelector.kt",
    "TopicStudyNoteSearchEngine.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicStudyNoteSearchEngine.kt",
    "TerminalEnvironmentSanitizer.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalEnvironmentSanitizer.kt",
    "NoteSearchAndSanitizerTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/NoteSearchAndSanitizerTest.kt",
    "PackDependencyCycleDetector.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackDependencyCycleDetector.kt",
    "TopicMasteryMilestoneCard.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/TopicMasteryMilestoneCard.kt",
    "TerminalCommandAliasResolver.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalCommandAliasResolver.kt",
    "CycleDetectorAndAliasTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/CycleDetectorAndAliasTest.kt",
    "PackCatalogRecommendationScorer.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackCatalogRecommendationScorer.kt",
    "TopicLearningVelocityBanner.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/TopicLearningVelocityBanner.kt",
    "TerminalSnippetHistoryRing.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalSnippetHistoryRing.kt",
    "RecommendationAndHistoryRingTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/RecommendationAndHistoryRingTest.kt",
    "PackStorageBudgetPlanner.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackStorageBudgetPlanner.kt",
    "TopicQuizDifficultyBadge.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/TopicQuizDifficultyBadge.kt",
    "TerminalExitCodeFormatter.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalExitCodeFormatter.kt",
    "StorageBudgetAndExitCodeTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/StorageBudgetAndExitCodeTest.kt",
    "PackCatalogDiffDetector.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackCatalogDiffDetector.kt",
    "TopicReviewScheduleCalculator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicReviewScheduleCalculator.kt",
    "TerminalOutputLineWrapper.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalOutputLineWrapper.kt",
    "CatalogDiffAndWrapperTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/CatalogDiffAndWrapperTest.kt",
    "PackChecksumManifestAuditor.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackChecksumManifestAuditor.kt",
    "TopicLearningHeatmapCalculator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicLearningHeatmapCalculator.kt",
    "TerminalExecutionQuotaGuard.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalExecutionQuotaGuard.kt",
    "ChecksumAuditorAndHeatmapTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/ChecksumAuditorAndHeatmapTest.kt",
    "PackIncrementalSyncPlanner.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackIncrementalSyncPlanner.kt",
    "TopicStudySessionStreakGuard.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/TopicStudySessionStreakGuard.kt",
    "TerminalCommandSafetyFilter.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalCommandSafetyFilter.kt",
    "SyncPlannerAndSafetyFilterTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/SyncPlannerAndSafetyFilterTest.kt",
    "PackCatalogDependencyTreeBuilder.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackCatalogDependencyTreeBuilder.kt",
    "TopicSpacedRepetitionQueueCard.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/TopicSpacedRepetitionQueueCard.kt",
    "TerminalWorkspacePathValidator.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalWorkspacePathValidator.kt",
    "DependencyTreeAndPathValidatorTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/DependencyTreeAndPathValidatorTest.kt",
    "PackExampleVerificationSummary.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackExampleVerificationSummary.kt",
    "TopicVerifiedBadgeChip.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/TopicVerifiedBadgeChip.kt",
    "TerminalOutputTruncationHelper.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalOutputTruncationHelper.kt",
    "VerificationSummaryAndTailTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/VerificationSummaryAndTailTest.kt",
    "PackCatalogFilterEvaluator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PackCatalogFilterEvaluator.kt",
    "TopicMasteryOverviewCard.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/TopicMasteryOverviewCard.kt",
    "TerminalCommandHistoryNavigator.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/TerminalCommandHistoryNavigator.kt",
    "FilterEvaluatorAndNavigatorTest.kt": "core/common/src/test/kotlin/ink/inkweave/codetree/core/common/FilterEvaluatorAndNavigatorTest.kt",
    "IdeEditorBufferEngine.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeEditorBufferEngine.kt",
    "IdeQuickSymbolToolbar.kt": "feature/ui/src/main/kotlin/ink/inkweave/codetree/feature/ui/IdeQuickSymbolToolbar.kt",
    "DesktopIdeWorkspaceScreen.kt": "feature/ui/src/main/kotlin/ink/inkweave/codetree/feature/ui/DesktopIdeWorkspaceScreen.kt",
    "IdeEditorBufferEngineTest.kt": "feature/terminal/src/test/kotlin/ink/inkweave/codetree/feature/terminal/IdeEditorBufferEngineTest.kt",
    "IdeCommandPaletteEngine.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeCommandPaletteEngine.kt",
    "IdeSymbolOutlineParser.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeSymbolOutlineParser.kt",
    "IdeSplitDiffCalculator.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeSplitDiffCalculator.kt",
    "IdePaletteAndOutlineTest.kt": "feature/terminal/src/test/kotlin/ink/inkweave/codetree/feature/terminal/IdePaletteAndOutlineTest.kt",
    "IdeIntelliSenseProvider.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeIntelliSenseProvider.kt",
    "IdeDebugWatchState.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeDebugWatchState.kt",
    "IdeDebugWatchPanel.kt": "feature/ui/src/main/kotlin/ink/inkweave/codetree/feature/ui/IdeDebugWatchPanel.kt",
    "IdeIntelliSenseAndDebugTest.kt": "feature/terminal/src/test/kotlin/ink/inkweave/codetree/feature/terminal/IdeIntelliSenseAndDebugTest.kt",
    "IdeIntegratedTerminalEngine.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeIntegratedTerminalEngine.kt",
    "IdeTestRunnerState.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeTestRunnerState.kt",
    "IdeTerminalAndTestPanel.kt": "feature/ui/src/main/kotlin/ink/inkweave/codetree/feature/ui/IdeTerminalAndTestPanel.kt",
    "IdeTerminalAndTestTest.kt": "feature/terminal/src/test/kotlin/ink/inkweave/codetree/feature/terminal/IdeTerminalAndTestTest.kt",
    "IdeGitStagingEngine.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeGitStagingEngine.kt",
    "IdeSplitEditorLayoutState.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeSplitEditorLayoutState.kt",
    "IdeGitStagingPanel.kt": "feature/ui/src/main/kotlin/ink/inkweave/codetree/feature/ui/IdeGitStagingPanel.kt",
    "IdeGitAndSplitTest.kt": "feature/terminal/src/test/kotlin/ink/inkweave/codetree/feature/terminal/IdeGitAndSplitTest.kt",
    "IdeDiagnosticsLinter.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeDiagnosticsLinter.kt",
    "IdeGlobalSearchEngine.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeGlobalSearchEngine.kt",
    "IdeProblemsAndSearchPanel.kt": "feature/ui/src/main/kotlin/ink/inkweave/codetree/feature/ui/IdeProblemsAndSearchPanel.kt",
    "IdeDiagnosticsAndSearchTest.kt": "feature/terminal/src/test/kotlin/ink/inkweave/codetree/feature/terminal/IdeDiagnosticsAndSearchTest.kt",
    "IdeCodeFormatterEngine.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeCodeFormatterEngine.kt",
    "IdeKeymapProfile.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/IdeKeymapProfile.kt",
    "ApkBuildConfigSpec.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/ApkBuildConfigSpec.kt",
    "ApkPackagingReadinessTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ApkPackagingReadinessTest.kt",
    "OfflinePackAssetLoader.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/OfflinePackAssetLoader.kt",
    "ApkSigningAndManifestValidator.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/ApkSigningAndManifestValidator.kt",
    "AndroidIdeCodeRunnerBridge.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/AndroidIdeCodeRunnerBridge.kt",
    "OfflineAssetAndRunnerTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/OfflineAssetAndRunnerTest.kt",
    "ApkReleaseSigningConfig.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/ApkReleaseSigningConfig.kt",
    "AndroidBaselineProfileVerifier.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AndroidBaselineProfileVerifier.kt",
    "AndroidIdeWorkspacePersistence.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/AndroidIdeWorkspacePersistence.kt",
    "ApkSigningAndPersistenceTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ApkSigningAndPersistenceTest.kt",
    "AndroidDeepLinkRouter.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AndroidDeepLinkRouter.kt",
    "SyncNotificationChannelSpec.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/SyncNotificationChannelSpec.kt",
    "ApkSizeBudgetAnalyzer.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/ApkSizeBudgetAnalyzer.kt",
    "DeepLinkAndApkBudgetTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/DeepLinkAndApkBudgetTest.kt",
    "AndroidFileShareProvider.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AndroidFileShareProvider.kt",
    "AdaptiveTabletIdeScaffold.kt": "feature/ui/src/main/kotlin/ink/inkweave/codetree/feature/ui/AdaptiveTabletIdeScaffold.kt",
    "PredictiveBackHandlerSpec.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/PredictiveBackHandlerSpec.kt",
    "AdaptiveLayoutAndShareTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/AdaptiveLayoutAndShareTest.kt",
    "AndroidCrashRedactor.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/AndroidCrashRedactor.kt",
    "DynamicMaterialYouThemeSpec.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/DynamicMaterialYouThemeSpec.kt",
    "Elf16KbPageAlignmentCheck.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/Elf16KbPageAlignmentCheck.kt",
    "CrashAndThemeReadinessTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/CrashAndThemeReadinessTest.kt",
    "ApkPreflightChecker.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/ApkPreflightChecker.kt",
    "AndroidAppShortcutsSpec.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AndroidAppShortcutsSpec.kt",
    "ComposeEdgeToEdgeSpec.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/ComposeEdgeToEdgeSpec.kt",
    "PreflightAndShortcutsTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/PreflightAndShortcutsTest.kt",
    "AndroidAudioStudyPlayerSpec.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/AndroidAudioStudyPlayerSpec.kt",
    "AndroidWidgetGlanceState.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AndroidWidgetGlanceState.kt",
    "DataExtractionPolicyVerifier.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/DataExtractionPolicyVerifier.kt",
    "AudioAndWidgetSpecTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/AudioAndWidgetSpecTest.kt",
    "AabReleaseBundleVerifier.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AabReleaseBundleVerifier.kt",
    "BilingualLocaleSwitchSpec.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/BilingualLocaleSwitchSpec.kt",
    "AndroidIdeSnippetExporter.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/AndroidIdeSnippetExporter.kt",
    "ReleaseBundleAndLocaleTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ReleaseBundleAndLocaleTest.kt",
    "PlayInAppReviewGate.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/PlayInAppReviewGate.kt",
    "StudyProgressCsvExporter.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/StudyProgressCsvExporter.kt",
    "AndroidSplashPreDrawSpec.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AndroidSplashPreDrawSpec.kt",
    "ReviewAndExportSpecTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ReviewAndExportSpecTest.kt",
    "StudyActivityHeatmapAggregator.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/StudyActivityHeatmapAggregator.kt",
    "HardwareKeyboardShortcutDispatcher.kt": "feature/terminal/src/main/kotlin/ink/inkweave/codetree/feature/terminal/HardwareKeyboardShortcutDispatcher.kt",
    "ApkManifestContinuityVerifier.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/ApkManifestContinuityVerifier.kt",
    "HeatmapAndKeyboardTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/HeatmapAndKeyboardTest.kt",
    "IncrementalPackDeltaApplier.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/IncrementalPackDeltaApplier.kt",
    "ApkBuildManifestReader.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/ApkBuildManifestReader.kt",
    "AndroidHapticFeedbackSpec.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/AndroidHapticFeedbackSpec.kt",
    "DeltaPatchAndManifestTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/DeltaPatchAndManifestTest.kt",
    "ResumablePackDownloadVerifier.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/ResumablePackDownloadVerifier.kt",
    "TalkBackAccessibilitySpec.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/TalkBackAccessibilitySpec.kt",
    "PerAppLocaleConfigSpec.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/PerAppLocaleConfigSpec.kt",
    "ResumableAndA11ySpecTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ResumableAndA11ySpecTest.kt",
    "AndroidOfflineDiagnosticsScreen.kt": "feature/ui/src/main/kotlin/ink/inkweave/codetree/feature/ui/AndroidOfflineDiagnosticsScreen.kt",
    "GradleMirrorRepositoryConfig.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/GradleMirrorRepositoryConfig.kt",
    "OfflineTopicBookmarkSync.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/OfflineTopicBookmarkSync.kt",
    "DiagnosticsAndBookmarkTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/DiagnosticsAndBookmarkTest.kt",
    "AndroidAppBundleReleaseSpec.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AndroidAppBundleReleaseSpec.kt",
    "ReleaseSigningEnvValidator.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/ReleaseSigningEnvValidator.kt",
    "OfflineReleaseAssetManifest.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/OfflineReleaseAssetManifest.kt",
    "ReleaseBundleAndSigningTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ReleaseBundleAndSigningTest.kt",
    "OfflineAssetChecksumVerifier.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/OfflineAssetChecksumVerifier.kt",
    "AndroidAppStartupInitializer.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AndroidAppStartupInitializer.kt",
    "OfflineReviewCadencePlanner.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/OfflineReviewCadencePlanner.kt",
    "AssetChecksumAndStartupTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/AssetChecksumAndStartupTest.kt",
    "Elf16KbAlignmentChecker.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/Elf16KbAlignmentChecker.kt",
    "BuildProfileReportReader.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/BuildProfileReportReader.kt",
    "OfflinePackDeltaQueue.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/OfflinePackDeltaQueue.kt",
    "AlignmentAndDeltaQueueTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/AlignmentAndDeltaQueueTest.kt",
    "TechHotspotsFeedClient.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/TechHotspotsFeedClient.kt",
    "HotspotTopicMatcher.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/HotspotTopicMatcher.kt",
    "TechHotspotsScreen.kt": "feature/ui/src/main/kotlin/ink/inkweave/codetree/feature/ui/TechHotspotsScreen.kt",
    "TechHotspotsAndMatcherTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/TechHotspotsAndMatcherTest.kt",
    "HotspotSyncWorkScheduler.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/HotspotSyncWorkScheduler.kt",
    "SimHashHotspotDeduplicator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/SimHashHotspotDeduplicator.kt",
    "HotspotReaderViewModel.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/HotspotReaderViewModel.kt",
    "HotspotSyncAndDedupTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/HotspotSyncAndDedupTest.kt",
    "SemanticVersionCodeCodec.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/SemanticVersionCodeCodec.kt",
    "AndroidBackupExclusionPolicy.kt": "core/data/src/main/kotlin/ink/inkweave/codetree/core/data/AndroidBackupExclusionPolicy.kt",
    "R8KeepRulesVerifier.kt": "feature/packs/src/main/kotlin/ink/inkweave/codetree/feature/packs/R8KeepRulesVerifier.kt",
    "VersionCodecAndBackupPolicyTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/VersionCodecAndBackupPolicyTest.kt",
    "DataExtractionRulesVerifier.kt": "core/data/src/main/kotlin/ink/inkweave/codetree/core/data/DataExtractionRulesVerifier.kt",
    "IncrementalVacuumScheduler.kt": "core/data/src/main/kotlin/ink/inkweave/codetree/core/data/IncrementalVacuumScheduler.kt",
    "Int8EmbeddingCosineSearch.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/Int8EmbeddingCosineSearch.kt",
    "DataExtractionAndInt8SearchTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/DataExtractionAndInt8SearchTest.kt",
    "AppShortcutsRegistry.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AppShortcutsRegistry.kt",
    "PlayIntegrityNonceGenerator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/PlayIntegrityNonceGenerator.kt",
    "HnswVectorIndexStub.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/HnswVectorIndexStub.kt",
    "ShortcutsAndNonceTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ShortcutsAndNonceTest.kt",
    "AhoCorasickHotspotTagger.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/AhoCorasickHotspotTagger.kt",
    "CertificateTransparencyLogStore.kt": "core/network/src/main/kotlin/ink/inkweave/codetree/core/network/CertificateTransparencyLogStore.kt",
    "KvCacheH2oBudgetManager.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/KvCacheH2oBudgetManager.kt",
    "AhoCorasickAndCtStoreTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/AhoCorasickAndCtStoreTest.kt",
    "PasskeyRpConfigValidator.kt": "core/network/src/main/kotlin/ink/inkweave/codetree/core/network/PasskeyRpConfigValidator.kt",
    "Fts5Bm25QueryBuilder.kt": "core/data/src/main/kotlin/ink/inkweave/codetree/core/data/Fts5Bm25QueryBuilder.kt",
    "SuffixAutomatonMatcher.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/SuffixAutomatonMatcher.kt",
    "PasskeyFts5AndSamTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/PasskeyFts5AndSamTest.kt",
    "FenwickProgressTracker.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/FenwickProgressTracker.kt",
    "IntentRedirectionSanitizer.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/IntentRedirectionSanitizer.kt",
    "WalCheckpointCoordinator.kt": "core/data/src/main/kotlin/ink/inkweave/codetree/core/data/WalCheckpointCoordinator.kt",
    "FenwickIntentAndWalTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/FenwickIntentAndWalTest.kt",
    "WebViewSecurityPolicyEnforcer.kt": "core/network/src/main/kotlin/ink/inkweave/codetree/core/network/WebViewSecurityPolicyEnforcer.kt",
    "GgufHeaderMetadataReader.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/GgufHeaderMetadataReader.kt",
    "SegmentTreeMasteryRangeIndex.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/SegmentTreeMasteryRangeIndex.kt",
    "WebViewGgufAndSegmentTreeTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/WebViewGgufAndSegmentTreeTest.kt",
    "ForegroundServicePolicyGuard.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/ForegroundServicePolicyGuard.kt",
    "RopeFrequencyCacheBuilder.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/RopeFrequencyCacheBuilder.kt",
    "RollbackDsuDependencyChecker.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/RollbackDsuDependencyChecker.kt",
    "FgsRopeAndRollbackDsuTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/FgsRopeAndRollbackDsuTest.kt",
    "EdgeToEdgeInsetsPolicyChecker.kt": "core/designsystem/src/main/kotlin/ink/inkweave/codetree/core/designsystem/EdgeToEdgeInsetsPolicyChecker.kt",
    "KvCacheQuantizer.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/KvCacheQuantizer.kt",
    "MonotonicWindowMasteryTracker.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/MonotonicWindowMasteryTracker.kt",
    "EdgeKvAndMonotonicTrackerTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/EdgeKvAndMonotonicTrackerTest.kt",
    "InferenceDelegateFallbackPlanner.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/InferenceDelegateFallbackPlanner.kt",
    "SavepointTransactionGuard.kt": "core/data/src/main/kotlin/ink/inkweave/codetree/core/data/SavepointTransactionGuard.kt",
    "HeavyLightPathPlanner.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/HeavyLightPathPlanner.kt",
    "DelegateSavepointAndHldTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/DelegateSavepointAndHldTest.kt",
    "AppStartupOrderResolver.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/AppStartupOrderResolver.kt",
    "ThermalHeadroomRateLimiter.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/ThermalHeadroomRateLimiter.kt",
    "AhoCorasickTermHighlighter.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/AhoCorasickTermHighlighter.kt",
    "StartupThermalAndAcTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/StartupThermalAndAcTest.kt",
    "StrictModePolicyConfigurator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/StrictModePolicyConfigurator.kt",
    "LoraAdapterManifestVerifier.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/LoraAdapterManifestVerifier.kt",
    "SuffixArrayLcpIndex.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/SuffixArrayLcpIndex.kt",
    "StrictModeLoraAndSuffixTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/StrictModeLoraAndSuffixTest.kt",
    "SpkiPinRotationValidator.kt": "core/network/src/main/kotlin/ink/inkweave/codetree/core/network/SpkiPinRotationValidator.kt",
    "ExecuTorchMemoryArenaPlanner.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/ExecuTorchMemoryArenaPlanner.kt",
    "KmpZPrefixMatcher.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/KmpZPrefixMatcher.kt",
    "PinningArenaAndKmpTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/PinningArenaAndKmpTest.kt",
    "StrongBoxKeyPolicyResolver.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/StrongBoxKeyPolicyResolver.kt",
    "TokenHealingPrefixMasker.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/TokenHealingPrefixMasker.kt",
    "ManacherPalindromeScanner.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/ManacherPalindromeScanner.kt",
    "StrongBoxTokenHealingAndManacherTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/StrongBoxTokenHealingAndManacherTest.kt",
    "ExportedComponentPolicyAuditor.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/ExportedComponentPolicyAuditor.kt",
    "NucleusTopPSampler.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/NucleusTopPSampler.kt",
    "TarjanDependencyCycleDetector.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/TarjanDependencyCycleDetector.kt",
    "ExportedSamplerAndTarjanTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ExportedSamplerAndTarjanTest.kt",
    "ApkSizeBudgetGate.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/ApkSizeBudgetGate.kt",
    "AwqChannelScaleEstimator.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/AwqChannelScaleEstimator.kt",
    "DinicFlowGraphSolver.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/DinicFlowGraphSolver.kt",
    "SizeBudgetAwqAndDinicTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/SizeBudgetAwqAndDinicTest.kt",
    "MediaCodecHardwareGuard.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/MediaCodecHardwareGuard.kt",
    "FlashAttentionOnlineScaler.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/FlashAttentionOnlineScaler.kt",
    "MinCostMaxFlowSpfaSolver.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/MinCostMaxFlowSpfaSolver.kt",
    "CodecFlashAndMcmfTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/CodecFlashAndMcmfTest.kt",
    "ThermalThrottlingGovernor.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/ThermalThrottlingGovernor.kt",
    "RopeYarnFrequencyScaler.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/RopeYarnFrequencyScaler.kt",
    "AhoCorasickMatcher.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/AhoCorasickMatcher.kt",
    "ThermalYarnAndAhoCorasickTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ThermalYarnAndAhoCorasickTest.kt",
    "SqliteWalCheckpointAdvisor.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/SqliteWalCheckpointAdvisor.kt",
    "PagedKvBlockAllocator.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/PagedKvBlockAllocator.kt",
    "HeavyLightPathQuerySolver.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/HeavyLightPathQuerySolver.kt",
    "WalPagedKvAndHldTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/WalPagedKvAndHldTest.kt",
    "BuildCacheRelocatabilityGuard.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/BuildCacheRelocatabilityGuard.kt",
    "Nf4BlockDequantizer.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/Nf4BlockDequantizer.kt",
    "FhqTreapIntervalSequence.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/FhqTreapIntervalSequence.kt",
    "BuildCacheNf4AndTreapTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/BuildCacheNf4AndTreapTest.kt",
    "R8MappingPolicyValidator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/R8MappingPolicyValidator.kt",
    "GrammarTokenMaskFilter.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/GrammarTokenMaskFilter.kt",
    "SosDpSubsetTransformer.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/SosDpSubsetTransformer.kt",
    "R8GrammarAndSosDpTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/R8GrammarAndSosDpTest.kt",
    "ComposeScreenshotDiffGate.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/ComposeScreenshotDiffGate.kt",
    "BeamSearchHypothesisPruner.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/BeamSearchHypothesisPruner.kt",
    "MonotonicQueueWindowSolver.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/MonotonicQueueWindowSolver.kt",
    "ScreenshotBeamAndQueueTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/ScreenshotBeamAndQueueTest.kt",
    "AabSplitDeliveryPolicy.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/AabSplitDeliveryPolicy.kt",
    "TokenMergingPairSelector.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/TokenMergingPairSelector.kt",
    "ZAlgorithmPatternMatcher.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/ZAlgorithmPatternMatcher.kt",
    "AabTomeAndZAlgoTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/AabTomeAndZAlgoTest.kt",
    "MacrobenchmarkRegressionGate.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/MacrobenchmarkRegressionGate.kt",
    "MedusaTypicalAcceptFilter.kt": "feature/ai/src/main/kotlin/ink/inkweave/codetree/feature/ai/MedusaTypicalAcceptFilter.kt",
    "KmpStreamingMatcher.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/KmpStreamingMatcher.kt",
    "BenchmarkMedusaAndKmpTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/BenchmarkMedusaAndKmpTest.kt",
    "AndroidSplitAbiSizeEstimator.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/AndroidSplitAbiSizeEstimator.kt",
    "GradlePropertiesOptimizer.kt": "app/src/main/kotlin/ink/inkweave/codetree/app/GradlePropertiesOptimizer.kt",
    "OfflinePackIntegrityVerifier.kt": "feature/learn/src/main/kotlin/ink/inkweave/codetree/feature/learn/OfflinePackIntegrityVerifier.kt",
    "OfflineStudyStreakCalculator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/OfflineStudyStreakCalculator.kt",
    "BuildPropertiesAndIntegrityTest.kt": "app/src/test/kotlin/ink/inkweave/codetree/app/BuildPropertiesAndIntegrityTest.kt",
}

MODULE_DEPS = {
    "core/model": [],
    "core/common": [":core:model"],
    "core/data": [],
    "core/network": [],
    "core/database": [":core:model"],
    "core/designsystem": [":core:model"],
    "feature/ui": [":feature:packs", ":feature:terminal"],
    "feature/learn": [
        ":core:model",
        ":core:designsystem",
        ":core:database",
        ":feature:terminal",
        ":feature:packs",
    ],
    "feature/dict": [":core:model", ":core:common", ":core:designsystem", ":feature:terminal"],
    "feature/terminal": [":core:common", ":core:designsystem"],
    "feature/ai": [":core:model", ":core:common", ":core:designsystem"],
    "feature/packs": [":core:model", ":core:common", ":core:designsystem"],
    "app": [
        ":core:common",
        ":core:data",
        ":core:model",
        ":core:network",
        ":core:designsystem",
        ":feature:learn",
        ":feature:dict",
        ":feature:terminal",
        ":feature:ai",
        ":feature:packs",
        ":feature:ui",
    ],
}

# 仅测试代码需要的跨模块依赖（避免把测试依赖带入主代码 classpath）。
MODULE_TEST_DEPS = {
    "core/common": [":core:database", ":feature:terminal", ":feature:packs", ":feature:ai", ":feature:dict"],
    "feature/learn": [":core:common", ":core:database"],
    "feature/packs": [":core:database", ":feature:learn", ":feature:terminal", ":feature:dict"],
}

# 各模块额外应用的 Kotlin/Gradle 插件。
MODULE_PLUGINS = {
    "core/common": ["alias(libs.plugins.kotlin.serialization)"],
}

# 各模块额外声明的第三方库（版本统一由 gradle/libs.versions.toml 管理）。
MODULE_LIBS = {
    "core/common": ["libs.kotlinx.serialization.json"],
    "core/database": [
        "libs.androidx.room.runtime",
        "libs.androidx.room.ktx",
        "libs.kotlinx.coroutines.android",
    ],
    "feature/packs": [
        "libs.androidx.work.runtime",
        "libs.kotlinx.coroutines.android",
        "libs.kotlinx.serialization.json",
    ],
    "app": ["libs.androidx.work.runtime", "libs.kotlinx.coroutines.android"],
}


def bootstrap(out_dir: Path, include_all_packs: bool = False, use_cn_mirrors: bool = False) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "gradle").mkdir(exist_ok=True)
    shutil.copy2(ANDROID_SRC / "libs.versions.toml", out_dir / "gradle/libs.versions.toml")

    (out_dir / "gradle.properties").write_text(
        "org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8\n"
        "android.useAndroidX=true\n"
        "kotlin.code.style=official\n"
    )
    (out_dir / "build.gradle.kts").write_text(
        "plugins {\n"
        "    alias(libs.plugins.android.application) apply false\n"
        "    alias(libs.plugins.android.library) apply false\n"
        "    alias(libs.plugins.kotlin.android) apply false\n"
        "    alias(libs.plugins.kotlin.compose) apply false\n"
        "    alias(libs.plugins.kotlin.serialization) apply false\n"
        "}\n"
    )

    (out_dir / "gradle.properties").write_text(
        "org.gradle.jvmargs=-Xmx4096m -Dfile.encoding=UTF-8\n"
        "org.gradle.parallel=true\n"
        "org.gradle.configuration-cache=true\n"
        "android.useAndroidX=true\n"
        "android.nonTransitiveRClass=true\n"
        "kotlin.code.style=official\n"
    )

    wrapper_dir = out_dir / "gradle/wrapper"
    wrapper_dir.mkdir(parents=True, exist_ok=True)
    (wrapper_dir / "gradle-wrapper.properties").write_text(
        "distributionBase=GRADLE_USER_HOME\n"
        "distributionPath=wrapper/dists\n"
        "distributionUrl=https\\://services.gradle.org/distributions/gradle-8.9-bin.zip\n"
        "zipStoreBase=GRADLE_USER_HOME\n"
        "zipStorePath=wrapper/dists\n"
    )

    includes = "\n".join(f'include(":{m.replace("/", ":")}")' for m in sorted(MODULE_DEPS))
    mirror_repos = (
        '        maven { url = uri("https://maven.aliyun.com/repository/google") }\n'
        '        maven { url = uri("https://maven.aliyun.com/repository/public") }\n'
    ) if use_cn_mirrors else ""
    (out_dir / "settings.gradle.kts").write_text(
        "pluginManagement {\n"
        "    repositories {\n"
        f"{mirror_repos}"
        "        google(); mavenCentral(); gradlePluginPortal()\n"
        "    }\n"
        "}\n"
        "dependencyResolutionManagement {\n"
        "    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)\n"
        "    repositories {\n"
        f"{mirror_repos}"
        "        google(); mavenCentral()\n"
        "    }\n"
        "}\n"
        f'rootProject.name = "InkWeave"\n{includes}\n'
    )

    for mod, deps in MODULE_DEPS.items():
        mod_dir = out_dir / mod
        mod_dir.mkdir(parents=True, exist_ok=True)
        is_app = mod == "app"
        plugin_id = "alias(libs.plugins.android.application)" if is_app else "alias(libs.plugins.android.library)"
        ns = f"ink.inkweave.codetree.{mod.replace('/', '.')}"
        plugin_lines = [
            f"    {plugin_id}",
            "    alias(libs.plugins.kotlin.android)",
            "    alias(libs.plugins.kotlin.compose)",
        ] + [f"    {plugin}" for plugin in MODULE_PLUGINS.get(mod, [])]
        app_extra = (
            '        applicationId = "ink.inkweave.codetree"\n'
            '        targetSdk = 35\n'
            '        versionCode = 20324\n'
            '        versionName = "2.3.24"\n'
            '        resourceConfigurations += listOf("zh-rCN", "en")\n'
        ) if is_app else ""
        release_block = (
            "    signingConfigs {\n"
            '        create("release") {\n'
            '            val ksPath = System.getenv("CODETREE_KEYSTORE_PATH")\n'
            "            if (!ksPath.isNullOrBlank()) {\n"
            "                storeFile = file(ksPath)\n"
            '                storePassword = System.getenv("CODETREE_STORE_PASSWORD")\n'
            '                keyAlias = System.getenv("CODETREE_KEY_ALIAS")\n'
            '                keyPassword = System.getenv("CODETREE_KEY_PASSWORD")\n'
            "            }\n"
            "        }\n"
            "    }\n"
            "    bundle {\n"
            "        language { enableSplit = true }\n"
            "        density { enableSplit = true }\n"
            "        abi { enableSplit = true }\n"
            "    }\n"
            "    splits {\n"
            "        abi {\n"
            "            isEnable = true\n"
            "            reset()\n"
            '            include("arm64-v8a", "armeabi-v7a", "x86_64")\n'
            "            isUniversalApk = true\n"
            "        }\n"
            "    }\n"
            "    packaging { jniLibs { useLegacyPackaging = false } }\n"
            "    buildTypes {\n"
            "        release {\n"
            '            signingConfig = signingConfigs.getByName(if (System.getenv("CODETREE_KEYSTORE_PATH").isNullOrBlank()) "debug" else "release")\n'
            "            isMinifyEnabled = true\n"
            "            isShrinkResources = true\n"
            '            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")\n'
            "        }\n"
            "    }\n"
        ) if is_app else ""
        deps_lines = [
            "    implementation(platform(libs.androidx.compose.bom))",
            "    implementation(libs.androidx.compose.ui)",
            "    implementation(libs.androidx.compose.material3)",
        ]
        if is_app:
            deps_lines += [
                "    implementation(libs.androidx.activity.compose)",
                "    implementation(libs.androidx.core.ktx)",
                "    implementation(libs.androidx.core.splashscreen)",
            ]
        deps_lines += [f'    implementation(project("{d}"))' for d in deps]
        deps_lines += [f"    implementation({lib})" for lib in MODULE_LIBS.get(mod, [])]
        deps_lines += [f'    testImplementation(project("{d}"))' for d in MODULE_TEST_DEPS.get(mod, [])]
        deps_lines += ["    testImplementation(libs.junit4)"]
        deps_block = "\n".join(deps_lines)
        (mod_dir / "build.gradle.kts").write_text(
            "plugins {\n" + "\n".join(plugin_lines) + "\n}\n\n"
            f"android {{\n    namespace = \"{ns}\"\n    compileSdk = 35\n    defaultConfig {{\n        minSdk = 26\n{app_extra}    }}\n{release_block}"
            "    compileOptions {\n        sourceCompatibility = JavaVersion.VERSION_17\n        targetCompatibility = JavaVersion.VERSION_17\n    }\n"
            '    kotlinOptions { jvmTarget = "17" }\n'
            f"}}\n\ndependencies {{\n{deps_block}\n}}\n"
        )

    for src_name, rel_dest in MODULE_MAP.items():
        dest = out_dir / rel_dest
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ANDROID_SRC / src_name, dest)

    manifest_path = out_dir / "app/src/main/AndroidManifest.xml"
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <uses-permission android:name="android.permission.INTERNET" />\n'
        '    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />\n'
        '    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />\n'
        '    <application\n'
        '        android:name="ink.inkweave.codetree.app.InkWeaveApplication"\n'
        '        android:icon="@mipmap/ic_launcher"\n'
        '        android:roundIcon="@mipmap/ic_launcher_round"\n'
        '        android:allowBackup="true"\n'
        '        android:supportsRtl="true"\n'
        '        android:localeConfig="@xml/locales_config"\n'
        '        android:hardwareAccelerated="true"\n'
        '        android:dataExtractionRules="@xml/data_extraction_rules"\n'
        '        android:enableOnBackInvokedCallback="true"\n'
        '        android:label="@string/app_name"\n'
        '        android:theme="@style/Theme.InkWeave">\n'
        '        <activity android:name="ink.inkweave.codetree.app.MainActivity" android:exported="true" android:windowSoftInputMode="adjustResize" android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize|keyboardHidden">\n'
        '            <intent-filter>\n'
        '                <action android:name="android.intent.action.MAIN" />\n'
        '                <category android:name="android.intent.category.LAUNCHER" />\n'
        '            </intent-filter>\n'
        '            <intent-filter>\n'
        '                <action android:name="android.intent.action.VIEW" />\n'
        '                <category android:name="android.intent.category.DEFAULT" />\n'
        '                <category android:name="android.intent.category.BROWSABLE" />\n'
        '                <data android:scheme="codetree" />\n'
        '            </intent-filter>\n'
        '            <meta-data android:name="android.app.shortcuts" android:resource="@xml/shortcuts" />\n'
        '        </activity>\n'
        '        <provider\n'
        '            android:name="androidx.core.content.FileProvider"\n'
        '            android:authorities="${applicationId}.fileprovider"\n'
        '            android:exported="false"\n'
        '            android:grantUriPermissions="true">\n'
        '            <meta-data android:name="android.support.FILE_PROVIDER_PATHS" android:resource="@xml/file_paths" />\n'
        '        </provider>\n'
        '    </application>\n'
        '</manifest>\n'
    )
    (out_dir / "app/compose_compiler_config.conf").write_text(
        "// CodeTree Compose Stability Configuration\n"
        "java.time.*\n"
        "kotlinx.collections.immutable.*\n"
        "ink.inkweave.codetree.core.model.*\n"
    )
    (out_dir / "app/proguard-rules.pro").write_text(
        "-keep class ink.inkweave.codetree.** { *; }\n"
        "-keepattributes *Annotation*,Signature,InnerClasses\n"
        "-keepclassmembers class * { kotlinx.serialization.KSerializer serializer(...); }\n"
        "-keepnames class **.$$serializer\n"
    )
    (out_dir / "app/src/main/baseline-prof.txt").write_text(
        "HSPL/ink/inkweave/codetree/app/MainActivity;->onCreate(Landroid/os/Bundle;)V\n"
        "HSPL/ink/inkweave/codetree/app/InkWeaveAppShellKt;->InkWeaveAppShell()V\n"
        "HSPL/ink/inkweave/codetree/feature/ui/DesktopIdeWorkspaceScreenKt;->DesktopIdeWorkspaceScreen()V\n"
    )
    res_values = out_dir / "app/src/main/res/values"
    res_values.mkdir(parents=True, exist_ok=True)
    res_zh = out_dir / "app/src/main/res/values-zh-rCN"
    res_zh.mkdir(parents=True, exist_ok=True)
    (res_zh / "strings.xml").write_text(
        '<resources>\n    <string name="app_name">玄猫格致 CodeTree</string>\n</resources>\n'
    )
    (res_values / "strings.xml").write_text(
        '<resources>\n    <string name="app_name">玄猫格致 CodeTree</string>\n</resources>\n'
    )
    (res_values / "themes.xml").write_text(
        '<resources>\n    <style name="Theme.InkWeave" parent="android:Theme.Material.Light.NoActionBar" />\n</resources>\n'
    )
    res_xml = out_dir / "app/src/main/res/xml"
    res_xml.mkdir(parents=True, exist_ok=True)
    (res_xml / "locales_config.xml").write_text(
        '<locale-config xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <locale android:name="zh-CN" />\n'
        '    <locale android:name="en" />\n'
        '</locale-config>\n'
    )
    (res_xml / "shortcuts.xml").write_text(
        '<shortcuts xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <shortcut android:shortcutId="open_ide" android:enabled="true" android:shortcutShortLabel="@string/app_name">\n'
        '        <intent android:action="android.intent.action.VIEW" android:data="codetree://ide?file=main.py" />\n'
        '    </shortcut>\n'
        '</shortcuts>\n'
    )
    (res_xml / "data_extraction_rules.xml").write_text(
        '<data-extraction-rules>\n'
        '    <cloud-backup><exclude domain="database" path="secret_vault.db" /></cloud-backup>\n'
        '</data-extraction-rules>\n'
    )
    (res_xml / "file_paths.xml").write_text(
        '<paths>\n'
        '    <files-path name="ide_exports" path="exports/" />\n'
        '    <cache-path name="shared_logs" path="logs/" />\n'
        '</paths>\n'
    )
    (res_xml / "network_security_config.xml").write_text(
        '<network-security-config>\n'
        '    <base-config cleartextTrafficPermitted="false" />\n'
        '</network-security-config>\n'
    )
    (res_xml / "hotspot_sync_config.xml").write_text(
        '<hotspot-sync-config>\n'
        '    <periodic-sync intervalSeconds="21600" requiresConnected="true" requiresBatteryNotLow="true" maxCachedItems="100" />\n'
        '</hotspot-sync-config>\n'
    )
    (res_xml / "backup_rules.xml").write_text(
        '<full-backup-content>\n'
        '    <include domain="sharedpref" path="." />\n'
        '    <exclude domain="sharedpref" path="keystore_auth_prefs.xml" />\n'
        '    <include domain="file" path="." />\n'
        '    <exclude domain="file" path="secrets/" />\n'
        '    <include domain="database" path="learning_progress.db" />\n'
        '    <include domain="file" path="hotspot_cache/" />\n'
        '</full-backup-content>\n'
    )
    (res_xml / "data_extraction_rules.xml").write_text(
        '<data-extraction-rules>\n'
        '    <cloud-backup disableIfNoEncryptionCapabilities="true">\n'
        '        <include domain="sharedpref" path="." />\n'
        '        <exclude domain="sharedpref" path="keystore_auth_prefs.xml" />\n'
        '        <include domain="file" path="." />\n'
        '        <exclude domain="file" path="secrets/" />\n'
        '        <include domain="database" path="learning_progress.db" />\n'
        '        <include domain="file" path="hotspot_cache/" />\n'
        '    </cloud-backup>\n'
        '    <device-transfer>\n'
        '        <include domain="sharedpref" path="." />\n'
        '        <exclude domain="sharedpref" path="keystore_auth_prefs.xml" />\n'
        '        <include domain="file" path="." />\n'
        '        <exclude domain="file" path="secrets/" />\n'
        '        <include domain="database" path="learning_progress.db" />\n'
        '        <include domain="file" path="hotspot_cache/" />\n'
        '    </device-transfer>\n'
        '</data-extraction-rules>\n'
    )
    (res_xml / "shortcuts.xml").write_text(
        '<shortcuts xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <shortcut android:shortcutId="open_hotspots" android:enabled="true" android:shortcutShortLabel="@string/app_name">\n'
        '        <intent android:action="android.intent.action.VIEW" android:data="codetree://hotspots" android:targetPackage="ink.inkweave.codetree" android:targetClass="ink.inkweave.codetree.app.MainActivity" />\n'
        '    </shortcut>\n'
        '    <shortcut android:shortcutId="open_packs" android:enabled="true" android:shortcutShortLabel="@string/app_name">\n'
        '        <intent android:action="android.intent.action.VIEW" android:data="codetree://packs" android:targetPackage="ink.inkweave.codetree" android:targetClass="ink.inkweave.codetree.app.MainActivity" />\n'
        '    </shortcut>\n'
        '    <shortcut android:shortcutId="open_terminal" android:enabled="true" android:shortcutShortLabel="@string/app_name">\n'
        '        <intent android:action="android.intent.action.VIEW" android:data="codetree://terminal" android:targetPackage="ink.inkweave.codetree" android:targetClass="ink.inkweave.codetree.app.MainActivity" />\n'
        '    </shortcut>\n'
        '</shortcuts>\n'
    )
    res_mipmap = out_dir / "app/src/main/res/mipmap-anydpi-v26"
    res_mipmap.mkdir(parents=True, exist_ok=True)
    adaptive_xml = (
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@drawable/ic_launcher_background" />\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground" />\n'
        '</adaptive-icon>\n'
    )
    (res_mipmap / "ic_launcher.xml").write_text(adaptive_xml)
    (res_mipmap / "ic_launcher_round.xml").write_text(adaptive_xml)
    res_drawable = out_dir / "app/src/main/res/drawable"
    res_drawable.mkdir(parents=True, exist_ok=True)
    (res_drawable / "ic_launcher_background.xml").write_text(
        '<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">\n'
        '    <solid android:color="#0F172A" />\n'
        '</shape>\n'
    )
    (res_drawable / "ic_launcher_foreground.xml").write_text(
        '<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">\n'
        '    <path android:fillColor="#38BDF8" android:pathData="M54,22 L82,54 L54,86 L26,54 Z" />\n'
        '</vector>\n'
    )
    (out_dir / "README-BUILD-APK.md").write_text(
        "# CodeTree Android APK 构建命令 (v2.3.24)\n\n"
        "- Debug APK: `gradle assembleDebug`\n"
        "- Release APK: `gradle assembleRelease`\n"
        "- 全量离线知识包: `python3 scripts/bootstrap_android_project.py --include-all-packs`\n"
    )

    assets_seed = out_dir / "app/src/main/assets/seed/core.seed"
    if assets_seed.exists():
        shutil.rmtree(assets_seed)
    shutil.copytree(ROOT / "content/seed/core.seed", assets_seed)
    catalog_src = ROOT / "content/catalog-index.json"
    if catalog_src.exists():
        shutil.copy2(catalog_src, out_dir / "app/src/main/assets/catalog-index.json")
    if include_all_packs:
        packs_dest = out_dir / "app/src/main/assets/packs"
        if packs_dest.exists():
            shutil.rmtree(packs_dest)
        shutil.copytree(ROOT / "content/packs", packs_dest)
    pack_count = len(list((ROOT / "content/packs").iterdir())) if include_all_packs else 1
    (out_dir / "app/src/main/assets/apk-build-manifest.json").write_text(
        f'{{"applicationId": "ink.inkweave.codetree", "versionCode": 20324, "versionName": "2.3.24", "versionCodeScheme": "MAJOR*10000+MINOR*100+PATCH", "iterationId": "CHG-20261220-125", "releaseChannel": "stable", "bundledPackCount": {pack_count}}}\n'
    )
    import hashlib, json as _json
    assets_root = out_dir / "app/src/main/assets"
    (assets_root / "ct-log-list.json").write_text(
        _json.dumps({
            "version": "2026.12.1",
            "operators": [
                {"logId": "argon2026h2", "operatorName": "Google", "status": "usable"},
                {"logId": "nimbus2026", "operatorName": "Cloudflare", "status": "usable"},
                {"logId": "yeti2026", "operatorName": "DigiCert", "status": "usable"}
            ]
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "passkey-rp-config.json").write_text(
        _json.dumps({
            "rpId": "inkweave.ink",
            "packageName": "ink.inkweave.codetree",
            "userVerification": "required",
            "allowedCredentials": ["public-key"]
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "webview-security-policy.json").write_text(
        _json.dumps({
            "allowFileAccess": False,
            "allowContentAccess": False,
            "mixedContentMode": "NEVER_ALLOW",
            "safeBrowsingEnabled": True,
            "allowedOrigins": ["https://inkweave.ink"],
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "foreground-service-policy.json").write_text(
        _json.dumps({
            "allowedServiceTypes": ["dataSync"],
            "dataSyncTimeoutSeconds": 300,
            "requireNotificationChannel": True,
            "stopSelfOnTimeout": True,
            "enforceAndroid14TypeDeclaration": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "edge-to-edge-policy.json").write_text(
        _json.dumps({
            "enforceEdgeToEdge": True,
            "enableOnBackInvokedCallback": True,
            "targetSdk": 35,
            "imePaddingEnabled": True,
            "systemBarContrastEnforcement": False,
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "nnapi-gpu-delegate-policy.json").write_text(
        _json.dumps({
            "preferVulkanOrGpu": True,
            "allowNnapiFallback": True,
            "cpuThreadBudget": 4,
            "maxModelMemoryMb": 2048,
            "requireThermalThrottleHook": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "app-startup-policy.json").write_text(
        _json.dumps({
            "useAndroidxStartup": True,
            "disableAutoContentProviders": True,
            "maxColdStartInitMs": 120,
            "eagerInitializers": ["SqliteWalInitializer", "ThemeTokenInitializer"],
            "deferredInitializers": ["HotspotSyncInitializer", "LocalLlmWarmupInitializer"],
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "strictmode-audit-policy.json").write_text(
        _json.dumps({
            "detectDiskReadsInDebug": True,
            "detectLeakedClosableObjects": True,
            "detectUnsafeIntentLaunch": True,
            "penaltyLogInDebug": True,
            "allowReleaseBypass": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "tls-pinning-policy.json").write_text(
        _json.dumps({
            "enforceSpkiPinning": True,
            "pinnedHost": "inkweave.ink",
            "minPinCount": 2,
            "expirationIsoDate": "2027-06-01",
            "requireBackupPin": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "keystore-strongbox-policy.json").write_text(
        _json.dumps({
            "preferStrongBoxBacked": True,
            "allowTeeFallback": True,
            "requireUserAuthBiometricStrong": True,
            "invalidateOnNewEnrollment": True,
            "minRsaKeyBits": 2048,
        }, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "exported-components-policy.json").write_text(
        _json.dumps({
            "requireExplicitExportedAttribute": True,
            "allowedExportedActivities": ["MainActivity"],
            "fileProviderExported": False,
            "pendingIntentImmutableRequired": True,
            "enforceReceiverNotExportedFlag": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )
    hotspots_src = ROOT / "content/tech-hotspots-feed.json"
    if hotspots_src.is_file():
        shutil.copy2(hotspots_src, assets_root / "tech-hotspots-feed.json")
    (assets_root / "apk-size-budget-policy.json").write_text(
        _json.dumps({
            "maxBaseDownloadMb": 25.0,
            "enableR8Minify": True,
            "enableShrinkResources": True,
            "keptResourceLocales": ["zh-rCN", "en"],
            "preferVectorAndWebp": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )

    (assets_root / "media-codec-hardware-policy.json").write_text(
        _json.dumps({
            "preferHardwareDecoder": True,
            "allowedCodecs": ["video/avc", "video/hevc", "audio/mp4a-latm"],
            "maxConcurrentInstances": 2,
            "enableLowMemorySoftwareFallback": True,
            "frameDropThresholdMs": 32,
        }, ensure_ascii=False, indent=2) + "\n"
    )

    (assets_root / "thermal-throttling-policy.json").write_text(
        _json.dumps({
            "maxSkinTempCelsius": 42.0,
            "throttleAction": "REDUCE_BATCH_AND_THREADS",
            "criticalShutdownCelsius": 46.0,
            "enablePowerSaveBypassCheck": True,
            "minThermalSampleIntervalMs": 2000,
        }, ensure_ascii=False, indent=2) + "\n"
    )

    (assets_root / "sqlite-wal-checkpoint-policy.json").write_text(
        _json.dumps({
            "journalMode": "WAL",
            "synchronousMode": "NORMAL",
            "walAutoCheckpointPages": 1000,
            "busyTimeoutMs": 5000,
            "enableIncrementalVacuum": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )

    (assets_root / "gradle-build-cache-policy.json").write_text(
        _json.dumps({
            "enableBuildCache": True,
            "enableConfigurationCache": True,
            "remoteCachePushFromCiOnly": True,
            "pathSensitivity": "RELATIVE",
            "requireReproducibleArchives": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )

    (assets_root / "r8-mapping-retention-policy.json").write_text(
        _json.dumps({
            "enableR8FullMode": True,
            "archiveMappingTxt": True,
            "keepLineNumberTable": True,
            "embedNativeDebugSymbols": True,
            "disallowBroadPackageKeep": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )

    (assets_root / "compose-screenshot-policy.json").write_text(
        _json.dumps({
            "maxPixelDiffRatio": 0.005,
            "headlessJvmLayoutLib": True,
            "requireDeterministicClock": True,
            "emitDiffOverlayOnFailure": True,
            "requireOwnerApprovalOnGoldenUpdate": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )

    (assets_root / "aab-split-delivery-policy.json").write_text(
        _json.dumps({
            "enableAbiSplit": True,
            "enableDensitySplit": True,
            "enableLanguageSplit": True,
            "baseSplitBudgetMb": 25.0,
            "playHardLimitMb": 150.0,
        }, ensure_ascii=False, indent=2) + "\n"
    )

    (assets_root / "macrobenchmark-gate-policy.json").write_text(
        _json.dumps({
            "maxP90RegressionRatio": 0.10,
            "frameBudget60HzMs": 16.6,
            "frameBudget120HzMs": 8.3,
            "enableJankStatsStateTags": True,
            "enablePerfettoTraceSections": True,
        }, ensure_ascii=False, indent=2) + "\n"
    )

    checksum_targets = [
        assets_root / "catalog-index.json",
        assets_root / "apk-build-manifest.json",
        assets_root / "tech-hotspots-feed.json",
        assets_root / "ct-log-list.json",
        assets_root / "passkey-rp-config.json",
        assets_root / "webview-security-policy.json",
        assets_root / "foreground-service-policy.json",
        assets_root / "edge-to-edge-policy.json",
        assets_root / "nnapi-gpu-delegate-policy.json",
        assets_root / "app-startup-policy.json",
        assets_root / "strictmode-audit-policy.json",
        assets_root / "tls-pinning-policy.json",
        assets_root / "keystore-strongbox-policy.json",
        assets_root / "exported-components-policy.json",
        assets_root / "apk-size-budget-policy.json",
        assets_root / "media-codec-hardware-policy.json",
        assets_root / "thermal-throttling-policy.json",
        assets_root / "sqlite-wal-checkpoint-policy.json",
        assets_root / "gradle-build-cache-policy.json",
        assets_root / "r8-mapping-retention-policy.json",
        assets_root / "compose-screenshot-policy.json",
        assets_root / "aab-split-delivery-policy.json",
        assets_root / "macrobenchmark-gate-policy.json",
        assets_root / "seed/core.seed/manifest.json",
    ]
    if (assets_root / "packs").is_dir():
        checksum_targets.extend(sorted((assets_root / "packs").glob("*/manifest.json")))
    checksum_entries = []
    for target in checksum_targets:
        if target.is_file():
            raw_bytes = target.read_bytes()
            checksum_entries.append({
                "path": target.relative_to(assets_root).as_posix(),
                "sha256": hashlib.sha256(raw_bytes).hexdigest(),
                "sizeBytes": len(raw_bytes),
            })
    (assets_root / "offline-assets-checksum.json").write_text(
        _json.dumps({"versionName": "2.3.24", "entries": checksum_entries}, ensure_ascii=False, indent=2) + "\n"
    )
    (assets_root / "build-profile-report.json").write_text(
        _json.dumps({
            "applicationId": "ink.inkweave.codetree",
            "versionCode": 20324,
            "versionName": "2.3.24",
            "versionCodeScheme": "MAJOR*10000+MINOR*100+PATCH",
            "iterationId": "CHG-20261220-125",
            "minSdk": 26,
            "targetSdk": 35,
            "abiTargets": ["arm64-v8a", "armeabi-v7a", "x86_64"],
            "pageSize16KbAligned": True,
            "useLegacyPackaging": False,
            "bundledPackCount": pack_count,
        }, ensure_ascii=False, indent=2) + "\n"
    )
    print(f"Bootstrapped Android Gradle multi-module project at: {out_dir} ({len(MODULE_DEPS)} modules, {len(MODULE_MAP)} Kotlin files)")


def main() -> int:
    parser = argparse.ArgumentParser(description="生成玄猫格致 Android 多模块 Gradle 工程")
    parser.add_argument("--out", default="build/android-scaffold", help="输出目录")
    parser.add_argument("--include-all-packs", action="store_true", help="将全部离线知识包嵌入 APK assets/packs/")
    parser.add_argument("--use-cn-mirrors", action="store_true", help="前置国内 Maven 镜像加速依赖下载")
    args = parser.parse_args()
    bootstrap((ROOT / args.out).resolve(), include_all_packs=args.include_all_packs, use_cn_mirrors=args.use_cn_mirrors)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
