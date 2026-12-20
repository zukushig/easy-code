// Application 启动类：调度仅 Wi-Fi 约束的周期性 LiveSync 知识库检查。
package ink.inkweave.codetree.app

import android.app.Application
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import ink.inkweave.codetree.feature.packs.LiveSyncWorker
import java.util.concurrent.TimeUnit

class InkWeaveApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        val constraints = Constraints.Builder()
            .setRequiredNetworkType(NetworkType.UNMETERED)
            .build()
        val request = PeriodicWorkRequestBuilder<LiveSyncWorker>(1, TimeUnit.HOURS)
            .setConstraints(constraints)
            .build()
        WorkManager.getInstance(this).enqueueUniquePeriodicWork(
            "inkweave_live_sync",
            ExistingPeriodicWorkPolicy.KEEP,
            request,
        )
    }
}
