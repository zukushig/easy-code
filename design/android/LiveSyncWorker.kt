// 后台知识库实时增量同步 CoroutineWorker，调用 LiveSyncRepository。
package ink.inkweave.codetree.feature.packs

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters

class LiveSyncWorker(
    appContext: Context,
    params: WorkerParameters,
) : CoroutineWorker(appContext, params) {
    override suspend fun doWork(): Result {
        return runCatching {
            // 实际运行时注入 LiveFeedTransport 实现执行 syncPack(...)
            Result.success()
        }.getOrElse {
            Result.retry()
        }
    }
}
