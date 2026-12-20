#!/usr/bin/env python3
"""组装并校验 Android APK/AAB 工程，若本地已配置 Gradle/Android SDK 则直接执行构建。"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

REQUIRED_APK_FILES = [
    "settings.gradle.kts",
    "gradle.properties",
    "build.gradle.kts",
    "gradle/libs.versions.toml",
    "gradle/wrapper/gradle-wrapper.properties",
    "app/build.gradle.kts",
    "app/proguard-rules.pro",
    "app/compose_compiler_config.conf",
    "app/src/main/AndroidManifest.xml",
    "app/src/main/baseline-prof.txt",
    "app/src/main/res/xml/file_paths.xml",
    "app/src/main/res/xml/network_security_config.xml",
    "app/src/main/res/xml/hotspot_sync_config.xml",
    "app/src/main/res/xml/backup_rules.xml",
    "app/src/main/res/xml/data_extraction_rules.xml",
    "app/src/main/res/xml/shortcuts.xml",
    "app/src/main/assets/catalog-index.json",
    "app/src/main/assets/apk-build-manifest.json",
    "app/src/main/assets/offline-assets-checksum.json",
    "app/src/main/assets/build-profile-report.json",
    "app/src/main/assets/tech-hotspots-feed.json",
    "app/src/main/assets/ct-log-list.json",
    "app/src/main/assets/passkey-rp-config.json",
    "app/src/main/assets/webview-security-policy.json",
    "app/src/main/assets/foreground-service-policy.json",
    "app/src/main/assets/edge-to-edge-policy.json",
    "app/src/main/assets/nnapi-gpu-delegate-policy.json",
    "app/src/main/assets/app-startup-policy.json",
    "app/src/main/assets/strictmode-audit-policy.json",
    "app/src/main/assets/tls-pinning-policy.json",
    "app/src/main/assets/keystore-strongbox-policy.json",
    "app/src/main/assets/exported-components-policy.json",
    "app/src/main/assets/apk-size-budget-policy.json",
    "app/src/main/assets/media-codec-hardware-policy.json",
    "app/src/main/assets/thermal-throttling-policy.json",
    "app/src/main/assets/sqlite-wal-checkpoint-policy.json",
    "app/src/main/assets/gradle-build-cache-policy.json",
    "app/src/main/assets/r8-mapping-retention-policy.json",
    "app/src/main/assets/compose-screenshot-policy.json",
    "app/src/main/assets/aab-split-delivery-policy.json",
    "app/src/main/assets/macrobenchmark-gate-policy.json",
    "app/src/main/assets/seed/core.seed/manifest.json",
]


def resolve_gradle_task(artifact_format: str, variant: str) -> str:
    if artifact_format == "aab":
        return "bundleRelease" if variant == "release" else "bundleDebug"
    return "assembleRelease" if variant == "release" else "assembleDebug"


def verify_bundled_assets(proj_dir: Path) -> tuple[int, list[str]]:
    assets_root = proj_dir / "app/src/main/assets"
    manifest = json.loads((assets_root / "offline-assets-checksum.json").read_text())
    entries = manifest.get("entries", [])
    failures: list[str] = []
    for entry in entries:
        target = assets_root / entry["path"]
        if not target.is_file():
            failures.append(f"missing:{entry['path']}")
            continue
        raw = target.read_bytes()
        if len(raw) != entry["sizeBytes"] or hashlib.sha256(raw).hexdigest() != entry["sha256"]:
            failures.append(f"mismatch:{entry['path']}")
    return len(entries), failures


def main() -> int:
    parser = argparse.ArgumentParser(description="组装并校验 CodeTree Android APK/AAB 构建工程")
    parser.add_argument("--out", default="build/android-scaffold", help="Android 工程输出目录")
    parser.add_argument("--variant", choices=["debug", "release"], default="debug", help="构建变体")
    parser.add_argument("--format", choices=["apk", "aab"], default="apk", help="构建产物格式（apk 或 aab）")
    parser.add_argument("--include-all-packs", action="store_true", help="嵌入全量离线知识包")
    parser.add_argument("--use-cn-mirrors", action="store_true", help="前置国内 Maven 镜像加速")
    parser.add_argument("--verify-assets", action="store_true", help="校验离线资产 SHA-256 清单")
    parser.add_argument("--verify-16kb-alignment", action="store_true", help="校验 16KB 内存页对齐与 jniLibs 打包策略")
    parser.add_argument("--verify-r8-rules", action="store_true", help="校验 R8 混淆保留规则与序列化防裁剪配置")
    parser.add_argument("--verify-backup-rules", action="store_true", help="校验 Auto Backup 与 Android 12+ 数据提取排除规则")
    parser.add_argument("--verify-shortcuts", action="store_true", help="校验 Android App Shortcuts 静态快捷方式与深层链接配置")
    parser.add_argument("--verify-ct-logs", action="store_true", help="校验内置 TLS 证书透明度日志清单与运营方多样性")
    parser.add_argument("--verify-passkey-config", action="store_true", help="校验 Passkey RP ID 与包名绑定配置")
    parser.add_argument("--verify-compose-stability", action="store_true", help="校验 Compose 编译器稳定性外部配置")
    parser.add_argument("--verify-webview-policy", action="store_true", help="校验 WebView 最小权限与安全浏览策略清单")
    parser.add_argument("--verify-fgs-policy", action="store_true", help="校验 Android 14+ 前台服务类型与超时治理策略清单")
    parser.add_argument("--verify-edge-to-edge", action="store_true", help="校验 Android 15+ Edge-to-Edge 与预测性返回策略清单")
    parser.add_argument("--verify-delegate-policy", action="store_true", help="校验端侧推理 Vulkan/NNAPI 回退与热管理策略清单")
    parser.add_argument("--verify-startup-policy", action="store_true", help="校验 Android App Startup 冷启动延迟初始化策略清单")
    parser.add_argument("--verify-strictmode-policy", action="store_true", help="校验 Android StrictMode 调试审计与发布安全策略清单")
    parser.add_argument("--verify-tls-pinning", action="store_true", help="校验 SPKI TLS 证书钉扎与双指纹轮换策略清单")
    parser.add_argument("--verify-strongbox-policy", action="store_true", help="校验 StrongBox 硬件密钥与 TEE 回退策略清单")
    parser.add_argument("--verify-exported-policy", action="store_true", help="校验四大组件导出暴露面与 PendingIntent 不可变策略清单")
    parser.add_argument("--verify-size-budget", action="store_true", help="校验 APK 体积预算与 R8/资源裁剪策略清单")
    parser.add_argument("--verify-codec-policy", action="store_true", help="校验 MediaCodec 硬件编解码并发与低内存回退策略清单")
    parser.add_argument("--verify-thermal-policy", action="store_true", help="校验端侧温控降频与推理调度策略清单")
    parser.add_argument("--verify-wal-policy", action="store_true", help="校验 SQLite WAL 检查点与增量真空策略清单")
    parser.add_argument("--verify-build-cache", action="store_true", help="校验 Gradle 构建缓存与任务可重定位策略清单")
    parser.add_argument("--verify-r8-mapping-policy", action="store_true", help="校验 R8 全量模式与映射归档保留策略清单")
    parser.add_argument("--verify-screenshot-policy", action="store_true", help="校验 Compose 预览截图回归与像素差异门禁策略清单")
    parser.add_argument("--verify-aab-splits", action="store_true", help="校验 AAB 分包交付与基础包体积预算策略清单")
    parser.add_argument("--verify-macrobenchmark-gate", action="store_true", help="校验 Macrobenchmark P90 回归与 JankStats 掉帧门禁策略清单")
    args = parser.parse_args()

    cmd = [sys.executable, str(ROOT / "scripts/bootstrap_android_project.py"), "--out", args.out]
    if args.include_all_packs:
        cmd.append("--include-all-packs")
    if args.use_cn_mirrors:
        cmd.append("--use-cn-mirrors")
    subprocess.run(cmd, cwd=ROOT, check=True)

    proj_dir = (ROOT / args.out).resolve()
    missing = [rel for rel in REQUIRED_APK_FILES if not (proj_dir / rel).exists()]
    if missing:
        print("APK/AAB preflight FAILED, missing:", missing, file=sys.stderr)
        return 1

    if args.verify_16kb_alignment:
        gradle_text = (proj_dir / "app/build.gradle.kts").read_text()
        report = json.loads((proj_dir / "app/src/main/assets/build-profile-report.json").read_text())
        if "useLegacyPackaging = false" not in gradle_text or not report.get("pageSize16KbAligned"):
            print("16KB alignment verification FAILED", file=sys.stderr)
            return 1
        print("16KB page alignment & jniLibs packaging OK")

    if args.verify_r8_rules:
        proguard_text = (proj_dir / "app/proguard-rules.pro").read_text()
        required_r8 = ["ink.inkweave.codetree.**", "kotlinx.serialization", "$$serializer", "Signature"]
        missing_r8 = [pat for pat in required_r8 if pat not in proguard_text]
        if missing_r8:
            print("R8 keep rules verification FAILED, missing:", missing_r8, file=sys.stderr)
            return 1
        print("R8 keep rules & serialization retention OK")

    if args.verify_backup_rules:
        b_xml = (proj_dir / "app/src/main/res/xml/backup_rules.xml").read_text()
        d_xml = (proj_dir / "app/src/main/res/xml/data_extraction_rules.xml").read_text()
        if ("keystore_auth_prefs.xml" not in b_xml or "disableIfNoEncryptionCapabilities=\"true\"" not in d_xml or "learning_progress.db" not in d_xml):
            print("Backup & data extraction rules verification FAILED", file=sys.stderr)
            return 1
        print("Auto Backup & Android 12+ data extraction rules OK")

    if args.verify_shortcuts:
        s_xml = (proj_dir / "app/src/main/res/xml/shortcuts.xml").read_text()
        m_xml = (proj_dir / "app/src/main/AndroidManifest.xml").read_text()
        if ("open_hotspots" not in s_xml or "codetree://packs" not in s_xml or "@xml/shortcuts" not in m_xml):
            print("App Shortcuts verification FAILED", file=sys.stderr)
            return 1
        print("App Shortcuts & deep-link metadata OK")

    if args.verify_ct_logs:
        ct_data = json.loads((proj_dir / "app/src/main/assets/ct-log-list.json").read_text())
        usable_ops = {op["operatorName"] for op in ct_data.get("operators", []) if op.get("status") == "usable"}
        if len(usable_ops) < 2:
            print("CT log diversity verification FAILED", file=sys.stderr)
            return 1
        print(f"CT trusted log diversity OK ({len(usable_ops)} operators)")

    if args.verify_passkey_config:
        pk_data = json.loads((proj_dir / "app/src/main/assets/passkey-rp-config.json").read_text())
        if pk_data.get("packageName") != "ink.inkweave.codetree" or pk_data.get("userVerification") != "required":
            print("Passkey RP config verification FAILED", file=sys.stderr)
            return 1
        print("Passkey RP config & UV enforcement OK")

    if args.verify_compose_stability:
        comp_conf = (proj_dir / "app/compose_compiler_config.conf").read_text()
        if "ink.inkweave.codetree.core.model.*" not in comp_conf or "kotlinx.collections.immutable.*" not in comp_conf:
            print("Compose stability config verification FAILED", file=sys.stderr)
            return 1
        print("Compose stability configuration OK")

    if args.verify_webview_policy:
        wv_data = json.loads((proj_dir / "app/src/main/assets/webview-security-policy.json").read_text())
        if (
            wv_data.get("allowFileAccess") is not False
            or wv_data.get("allowContentAccess") is not False
            or wv_data.get("mixedContentMode") != "NEVER_ALLOW"
            or wv_data.get("safeBrowsingEnabled") is not True
            or "https://inkweave.ink" not in wv_data.get("allowedOrigins", [])
        ):
            print("WebView security policy verification FAILED", file=sys.stderr)
            return 1
        print("WebView security policy & origin allowlist OK")

    if args.verify_fgs_policy:
        fgs_data = json.loads((proj_dir / "app/src/main/assets/foreground-service-policy.json").read_text())
        if (
            "dataSync" not in fgs_data.get("allowedServiceTypes", [])
            or fgs_data.get("dataSyncTimeoutSeconds", 0) <= 0
            or fgs_data.get("requireNotificationChannel") is not True
            or fgs_data.get("stopSelfOnTimeout") is not True
            or fgs_data.get("enforceAndroid14TypeDeclaration") is not True
        ):
            print("Foreground service policy verification FAILED", file=sys.stderr)
            return 1
        print("Foreground service type & timeout policy OK")

    if args.verify_edge_to_edge:
        e2e_data = json.loads((proj_dir / "app/src/main/assets/edge-to-edge-policy.json").read_text())
        if (
            e2e_data.get("enforceEdgeToEdge") is not True
            or e2e_data.get("enableOnBackInvokedCallback") is not True
            or e2e_data.get("targetSdk", 0) < 35
            or e2e_data.get("imePaddingEnabled") is not True
            or e2e_data.get("systemBarContrastEnforcement") is not False
        ):
            print("Edge-to-Edge & predictive back policy verification FAILED", file=sys.stderr)
            return 1
        print("Edge-to-Edge & predictive back policy OK")

    if args.verify_delegate_policy:
        del_data = json.loads((proj_dir / "app/src/main/assets/nnapi-gpu-delegate-policy.json").read_text())
        if (
            del_data.get("preferVulkanOrGpu") is not True
            or del_data.get("allowNnapiFallback") is not True
            or del_data.get("cpuThreadBudget", 0) <= 0
            or del_data.get("maxModelMemoryMb", 0) < 1024
            or del_data.get("requireThermalThrottleHook") is not True
        ):
            print("Inference delegate fallback policy verification FAILED", file=sys.stderr)
            return 1
        print("Inference delegate fallback & thermal policy OK")

    if args.verify_startup_policy:
        st_data = json.loads((proj_dir / "app/src/main/assets/app-startup-policy.json").read_text())
        if (
            st_data.get("useAndroidxStartup") is not True
            or st_data.get("disableAutoContentProviders") is not True
            or st_data.get("maxColdStartInitMs", 999) > 120
            or "SqliteWalInitializer" not in st_data.get("eagerInitializers", [])
            or "LocalLlmWarmupInitializer" not in st_data.get("deferredInitializers", [])
        ):
            print("App Startup policy verification FAILED", file=sys.stderr)
            return 1
        print("App Startup & lazy initialization policy OK")

    if args.verify_strictmode_policy:
        sm_data = json.loads((proj_dir / "app/src/main/assets/strictmode-audit-policy.json").read_text())
        if (
            sm_data.get("detectDiskReadsInDebug") is not True
            or sm_data.get("detectLeakedClosableObjects") is not True
            or sm_data.get("detectUnsafeIntentLaunch") is not True
            or sm_data.get("penaltyLogInDebug") is not True
            or sm_data.get("allowReleaseBypass") is not True
        ):
            print("StrictMode audit policy verification FAILED", file=sys.stderr)
            return 1
        print("StrictMode debug audit & release bypass policy OK")

    if args.verify_tls_pinning:
        tls_data = json.loads((proj_dir / "app/src/main/assets/tls-pinning-policy.json").read_text())
        if (
            tls_data.get("enforceSpkiPinning") is not True
            or tls_data.get("pinnedHost") != "inkweave.ink"
            or tls_data.get("minPinCount", 0) < 2
            or tls_data.get("requireBackupPin") is not True
            or tls_data.get("expirationIsoDate", "") < "2026-12-13"
        ):
            print("TLS SPKI pinning policy verification FAILED", file=sys.stderr)
            return 1
        print("TLS SPKI pinning & backup rotation policy OK")

    if args.verify_strongbox_policy:
        sb_data = json.loads((proj_dir / "app/src/main/assets/keystore-strongbox-policy.json").read_text())
        if (
            sb_data.get("preferStrongBoxBacked") is not True
            or sb_data.get("allowTeeFallback") is not True
            or sb_data.get("requireUserAuthBiometricStrong") is not True
            or sb_data.get("invalidateOnNewEnrollment") is not True
            or sb_data.get("minRsaKeyBits", 0) < 2048
        ):
            print("StrongBox keystore policy verification FAILED", file=sys.stderr)
            return 1
        print("StrongBox keystore & TEE fallback policy OK")

    if args.verify_exported_policy:
        ex_data = json.loads((proj_dir / "app/src/main/assets/exported-components-policy.json").read_text())
        if (
            ex_data.get("requireExplicitExportedAttribute") is not True
            or ex_data.get("allowedExportedActivities") != ["MainActivity"]
            or ex_data.get("fileProviderExported") is not False
            or ex_data.get("pendingIntentImmutableRequired") is not True
            or ex_data.get("enforceReceiverNotExportedFlag") is not True
        ):
            print("Exported components policy verification FAILED", file=sys.stderr)
            return 1
        print("Exported components & PendingIntent immutability policy OK")

    if args.verify_size_budget:
        sb_data = json.loads((proj_dir / "app/src/main/assets/apk-size-budget-policy.json").read_text())
        if (
            not isinstance(sb_data.get("maxBaseDownloadMb"), (int, float))
            or sb_data.get("maxBaseDownloadMb") > 25.0
            or sb_data.get("enableR8Minify") is not True
            or sb_data.get("enableShrinkResources") is not True
            or sb_data.get("keptResourceLocales") != ["zh-rCN", "en"]
            or sb_data.get("preferVectorAndWebp") is not True
        ):
            print("APK size budget policy verification FAILED", file=sys.stderr)
            return 1
        print("APK size budget & R8/resource shrink policy OK")

    if args.verify_codec_policy:
        mc_data = json.loads((proj_dir / "app/src/main/assets/media-codec-hardware-policy.json").read_text())
        if (
            mc_data.get("preferHardwareDecoder") is not True
            or mc_data.get("allowedCodecs") != ["video/avc", "video/hevc", "audio/mp4a-latm"]
            or mc_data.get("maxConcurrentInstances") != 2
            or mc_data.get("enableLowMemorySoftwareFallback") is not True
            or mc_data.get("frameDropThresholdMs") != 32
        ):
            print("MediaCodec hardware policy verification FAILED", file=sys.stderr)
            return 1
        print("MediaCodec hardware & software fallback policy OK")

    if args.verify_thermal_policy:
        th_data = json.loads((proj_dir / "app/src/main/assets/thermal-throttling-policy.json").read_text())
        if (
            th_data.get("maxSkinTempCelsius") != 42.0
            or th_data.get("throttleAction") != "REDUCE_BATCH_AND_THREADS"
            or th_data.get("criticalShutdownCelsius") != 46.0
            or th_data.get("enablePowerSaveBypassCheck") is not True
            or th_data.get("minThermalSampleIntervalMs") != 2000
        ):
            print("Thermal throttling policy verification FAILED", file=sys.stderr)
            return 1
        print("Thermal throttling & power-save scheduling policy OK")

    if args.verify_wal_policy:
        wal_data = json.loads((proj_dir / "app/src/main/assets/sqlite-wal-checkpoint-policy.json").read_text())
        if (
            wal_data.get("journalMode") != "WAL"
            or wal_data.get("synchronousMode") != "NORMAL"
            or wal_data.get("walAutoCheckpointPages") != 1000
            or wal_data.get("busyTimeoutMs") != 5000
            or wal_data.get("enableIncrementalVacuum") is not True
        ):
            print("SQLite WAL checkpoint policy verification FAILED", file=sys.stderr)
            return 1
        print("SQLite WAL checkpoint & incremental vacuum policy OK")

    if args.verify_build_cache:
        bc_data = json.loads((proj_dir / "app/src/main/assets/gradle-build-cache-policy.json").read_text())
        if (
            bc_data.get("enableBuildCache") is not True
            or bc_data.get("enableConfigurationCache") is not True
            or bc_data.get("remoteCachePushFromCiOnly") is not True
            or bc_data.get("pathSensitivity") != "RELATIVE"
            or bc_data.get("requireReproducibleArchives") is not True
        ):
            print("Gradle build cache policy verification FAILED", file=sys.stderr)
            return 1
        print("Gradle build cache & relocatability policy OK")

    if args.verify_r8_mapping_policy:
        r8_data = json.loads((proj_dir / "app/src/main/assets/r8-mapping-retention-policy.json").read_text())
        if (
            r8_data.get("enableR8FullMode") is not True
            or r8_data.get("archiveMappingTxt") is not True
            or r8_data.get("keepLineNumberTable") is not True
            or r8_data.get("embedNativeDebugSymbols") is not True
            or r8_data.get("disallowBroadPackageKeep") is not True
        ):
            print("R8 mapping retention policy verification FAILED", file=sys.stderr)
            return 1
        print("R8 full mode & mapping retention policy OK")

    if args.verify_screenshot_policy:
        ss_data = json.loads((proj_dir / "app/src/main/assets/compose-screenshot-policy.json").read_text())
        if (
            ss_data.get("maxPixelDiffRatio") != 0.005
            or ss_data.get("headlessJvmLayoutLib") is not True
            or ss_data.get("requireDeterministicClock") is not True
            or ss_data.get("emitDiffOverlayOnFailure") is not True
            or ss_data.get("requireOwnerApprovalOnGoldenUpdate") is not True
        ):
            print("Compose screenshot policy verification FAILED", file=sys.stderr)
            return 1
        print("Compose screenshot regression & pixel diff policy OK")

    if args.verify_aab_splits:
        aab_data = json.loads((proj_dir / "app/src/main/assets/aab-split-delivery-policy.json").read_text())
        if (
            aab_data.get("enableAbiSplit") is not True
            or aab_data.get("enableDensitySplit") is not True
            or aab_data.get("enableLanguageSplit") is not True
            or aab_data.get("baseSplitBudgetMb") != 25.0
            or aab_data.get("playHardLimitMb") != 150.0
        ):
            print("AAB split delivery policy verification FAILED", file=sys.stderr)
            return 1
        print("AAB split delivery & base budget policy OK")

    if args.verify_macrobenchmark_gate:
        mb_data = json.loads((proj_dir / "app/src/main/assets/macrobenchmark-gate-policy.json").read_text())
        if (
            mb_data.get("maxP90RegressionRatio") != 0.10
            or mb_data.get("frameBudget60HzMs") != 16.6
            or mb_data.get("frameBudget120HzMs") != 8.3
            or mb_data.get("enableJankStatsStateTags") is not True
            or mb_data.get("enablePerfettoTraceSections") is not True
        ):
            print("Macrobenchmark gate policy verification FAILED", file=sys.stderr)
            return 1
        print("Macrobenchmark P90 regression & JankStats policy OK")

    if args.verify_assets:
        total, failures = verify_bundled_assets(proj_dir)
        if failures:
            print("Asset checksum verification FAILED:", failures, file=sys.stderr)
            return 1
        print(f"Asset checksum verification OK ({total}/{total} entries matched)")

    task = resolve_gradle_task(args.format, args.variant)
    print(f"APK/AAB preflight OK ({len(REQUIRED_APK_FILES)}/{len(REQUIRED_APK_FILES)} required files present, task={task})")
    gradle_bin = shutil.which("gradle")
    sdk_dir = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    if gradle_bin and sdk_dir:
        print(f"Running {gradle_bin} {task} in {proj_dir} ...")
        subprocess.run([gradle_bin, task], cwd=proj_dir, check=True)
    else:
        print("Android SDK/Gradle not installed in current container; project is ready for Android Studio / CI APK & AAB build.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
