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
    "OfflineStudyStreakCalculator.kt": "core/common/src/main/kotlin/ink/inkweave/codetree/core/common/OfflineStudyStreakCalculator.kt",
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
}

MODULE_DEPS = {
    "core/model": [],
    "core/common": [":core:model"],
    "core/database": [":core:model"],
    "core/designsystem": [],
    "feature/learn": [":core:model", ":core:designsystem"],
    "feature/dict": [":core:model"],
    "feature/terminal": [":core:common"],
    "feature/ai": [":core:model"],
    "feature/packs": [":core:model", ":core:common"],
    "app": [":core:designsystem", ":feature:learn", ":feature:dict", ":feature:terminal", ":feature:ai", ":feature:packs"],
}


def bootstrap(out_dir: Path) -> None:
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
        "}\n"
    )

    includes = "\n".join(f'include(":{m.replace("/", ":")}")' for m in sorted(MODULE_DEPS))
    (out_dir / "settings.gradle.kts").write_text(f'rootProject.name = "InkWeave"\n{includes}\n')

    for mod, deps in MODULE_DEPS.items():
        mod_dir = out_dir / mod
        mod_dir.mkdir(parents=True, exist_ok=True)
        is_app = mod == "app"
        plugin_id = "alias(libs.plugins.android.application)" if is_app else "alias(libs.plugins.android.library)"
        ns = f"ink.inkweave.codetree.{mod.replace('/', '.')}"
        dep_lines = "\n".join(f'    implementation(project("{d}"))' for d in deps)
        (mod_dir / "build.gradle.kts").write_text(
            f"plugins {{\n    {plugin_id}\n    alias(libs.plugins.kotlin.android)\n    alias(libs.plugins.kotlin.compose)\n}}\n\n"
            f"android {{\n    namespace = \"{ns}\"\n    compileSdk = 35\n    defaultConfig {{ minSdk = 26 }}\n}}\n\n"
            f"dependencies {{\n    implementation(platform(libs.androidx.compose.bom))\n    implementation(libs.androidx.compose.ui)\n    implementation(libs.androidx.compose.material3)\n"
            f"{dep_lines}\n    testImplementation(libs.junit4)\n}}\n"
        )

    for src_name, rel_dest in MODULE_MAP.items():
        dest = out_dir / rel_dest
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ANDROID_SRC / src_name, dest)

    manifest_path = out_dir / "app/src/main/AndroidManifest.xml"
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <application android:name="ink.inkweave.codetree.app.InkWeaveApplication" android:label="玄猫格致 InkWeave">\n'
        '        <activity android:name="ink.inkweave.codetree.app.MainActivity" android:exported="true">\n'
        '            <intent-filter>\n'
        '                <action android:name="android.intent.action.MAIN" />\n'
        '                <category android:name="android.intent.category.LAUNCHER" />\n'
        '            </intent-filter>\n'
        '        </activity>\n'
        '    </application>\n'
        '</manifest>\n'
    )

    assets_seed = out_dir / "app/src/main/assets/seed/core.seed"
    if assets_seed.exists():
        shutil.rmtree(assets_seed)
    shutil.copytree(ROOT / "content/seed/core.seed", assets_seed)
    print(f"Bootstrapped Android Gradle multi-module project at: {out_dir} ({len(MODULE_DEPS)} modules, {len(MODULE_MAP)} Kotlin files)")


def main() -> int:
    parser = argparse.ArgumentParser(description="生成玄猫格致 Android 多模块 Gradle 工程")
    parser.add_argument("--out", default="build/android-scaffold", help="输出目录")
    args = parser.parse_args()
    bootstrap((ROOT / args.out).resolve())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
