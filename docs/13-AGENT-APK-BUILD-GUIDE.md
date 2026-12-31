# 13 外部 Agent 编译与打包 Android APK/AAB 执行规范

> 本规范面向具备本地或云端 Android 编译环境的执行 Agent（包括但不限于本地编程 Agent 与 CI Runner），用于从 `CodeTree-合并文档包.zip` 准确、可复现地生成可安装的 `.apk` 与上架用 `.aab` 产物。

## 1. 环境前置条件

执行构建前，确认以下工具链已就绪：

| 组件 | 要求版本 / 配置 | 校验命令 |
| --- | --- | --- |
| JDK | Temurin / OpenJDK **17** | `java -version` |
| Python | **3.11+** | `python3 --version` |
| Android SDK | `compileSdk = 35`、`targetSdk = 35`、`minSdk = 26`、`build-tools;35.0.0` | `echo "$ANDROID_HOME"` |
| Gradle | **8.9**（仓库默认使用 `gradle-8.9-bin.zip`） | `gradle --version` |

## 2. 解压与基线校验

1. 将 `CodeTree-合并文档包.zip` 解压至独立工作目录并进入仓库根目录。压缩包成员按仓库根相对路径打包（`docs/`、`.github/`、`content/`、`design/`、`scripts/`、`README.md`、`AGENTS.md`），解压目录即仓库根，无需手工搬移目录。
2. 运行静态与内容门禁：快速基线（9 项，不含合集与压缩包）解压后即可 **9/9 passed**；完整 11 项需先生成本地压缩包（ZIP 无法自含），再执行：

```bash
python3 scripts/validate_all.py --fast   # 9/9 passed
python3 scripts/merge_docs.py            # 重新生成合集与本地压缩包，输出 Validation: OK
python3 scripts/validate_all.py          # 11/11 passed
```

## 3. 生成 10 模块 Android Gradle 工程与 42 项构建预检

仓库根目录默认存放工程模板与脚本（`design/android/` 与 `scripts/`），构建前先通过 `scripts/build_android_apk.py` 组装完整 10 模块工程（`app`、`core:model`、`core:common`、`core:data`、`core:database`、`core:network`、`feature:learn`、`feature:packs`、`feature:ai`、`feature:ui`）并执行全量预检：

### 3.1 Debug APK 工程组装（开发与内测包）

```bash
python3 scripts/build_android_apk.py \
  --out build/android-app \
  --format apk \
  --variant debug \
  --include-all-packs \
  --verify-assets \
  --verify-16kb-alignment \
  --verify-r8-rules \
  --verify-backup-rules \
  --verify-shortcuts \
  --verify-ct-logs \
  --verify-passkey-config \
  --verify-compose-stability \
  --verify-webview-policy \
  --verify-fgs-policy \
  --verify-edge-to-edge \
  --verify-delegate-policy \
  --verify-startup-policy \
  --verify-strictmode-policy \
  --verify-tls-pinning \
  --verify-strongbox-policy \
  --verify-exported-policy \
  --verify-size-budget \
  --verify-codec-policy \
  --verify-thermal-policy \
  --verify-wal-policy \
  --verify-build-cache \
  --verify-r8-mapping-policy \
  --verify-screenshot-policy \
  --verify-aab-splits \
  --verify-macrobenchmark-gate
```

### 3.2 Release APK / AAB 工程组装（正式签名包）

正式构建前先设置以下 4 个签名环境变量（未设置时 `app/build.gradle.kts` 自动回退至 `debug` 签名）：

```bash
export CODETREE_KEYSTORE_PATH="/abs/path/to/release.jks"
export CODETREE_KEYSTORE_PASSWORD="<keystore-password>"
export CODETREE_KEY_ALIAS="<key-alias>"
export CODETREE_KEY_PASSWORD="<key-password>"

python3 scripts/build_android_apk.py \
  --out build/android-app \
  --format aab \
  --variant release \
  --include-all-packs \
  --verify-assets \
  --verify-16kb-alignment \
  --verify-r8-rules \
  --verify-backup-rules \
  --verify-shortcuts \
  --verify-ct-logs \
  --verify-passkey-config \
  --verify-compose-stability \
  --verify-webview-policy \
  --verify-fgs-policy \
  --verify-edge-to-edge \
  --verify-delegate-policy \
  --verify-startup-policy \
  --verify-strictmode-policy \
  --verify-tls-pinning \
  --verify-strongbox-policy \
  --verify-exported-policy \
  --verify-size-budget \
  --verify-codec-policy \
  --verify-thermal-policy \
  --verify-wal-policy \
  --verify-build-cache \
  --verify-r8-mapping-policy \
  --verify-screenshot-policy \
  --verify-aab-splits \
  --verify-macrobenchmark-gate
```

处于中国大陆网络环境时，在上述命令中追加 `--use-cn-mirrors` 即可将阿里云与腾讯云 Maven 镜像前置到 `settings.gradle.kts`。

脚本执行成功后会先逐项输出各策略校验 `OK`（25 项策略开关 + 资产校验和 `Asset checksum verification OK (24/24 entries matched)`），最后输出 `APK/AAB preflight OK (42/42 required files present, task=...)`。

## 4. 初始化 Wrapper 并执行 Gradle 编译

进入生成的工程目录 `build/android-app` 后按顺序执行：

```bash
cd build/android-app

# 若目录中尚未生成 gradlew，使用本地 Gradle 8.9 初始化 Wrapper
if [ ! -x ./gradlew ]; then
  gradle wrapper --gradle-version 8.9
fi

# 1. 运行静态 Lint 与 JVM 单元测试
./gradlew lint testDebugUnitTest --no-daemon --parallel --build-cache

# 2. 编译 Debug APK
./gradlew :app:assembleDebug --no-daemon --parallel --build-cache

# 3. 编译 Release APK 或 AAB（正式发布二选一或全编）
./gradlew :app:assembleRelease :app:bundleRelease --no-daemon --build-cache
```

## 5. 产物定位、校验与交付清单

编译完成后，产物位于以下路径：

- Debug APK：`build/android-app/app/build/outputs/apk/debug/app-debug.apk`
- Release APK：`build/android-app/app/build/outputs/apk/release/app-release.apk`
- Release AAB：`build/android-app/app/build/outputs/bundle/release/app-release.aab`

交付前必须执行以下校验并随报告一并输出：

```bash
# 计算制品 SHA-256 与文件大小
sha256sum app/build/outputs/apk/*/*.apk app/build/outputs/bundle/*/*.aab

# 若存在 Android Build-Tools apksigner，验证 APK v2/v3 签名与 16KB 对齐
"$ANDROID_HOME/build-tools/35.0.0/apksigner" verify --verbose app/build/outputs/apk/debug/app-debug.apk
```

交付报告必须包含：产物绝对路径、字节大小、SHA-256 摘要、`testDebugUnitTest` 通过结果与编译命令退出码（禁止跳过单测或关闭 R8/资源校验）。

## 6. 常见故障排错

| 现象 | 原因 | 处理方式 |
| --- | --- | --- |
| `gradlew: No such file or directory` | 工程脚本仅生成 `gradle-wrapper.properties` | 先运行 `gradle wrapper --gradle-version 8.9` 或直接调用 `gradle` 命令 |
| 依赖下载超时 | 默认 Maven Central/Google 仓库受阻 | 重新执行工程组装命令并传入 `--use-cn-mirrors` |
| Release 包反序列化异常 | 缺少 Kotlinx Serialization 保留规则 | 确认执行了 `--verify-r8-rules` 且 `app/proguard-rules.pro` 含 `$$serializer` 规则 |
| 16KB 页对齐校验失败 | `useLegacyPackaging` 被改写为 `true` | 保持 `app/build.gradle.kts` 中 `jniLibs { useLegacyPackaging = false }` |
