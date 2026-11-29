package ink.inkweave.codetree.feature.packs

data class QueuedPackTask(
    val packId: String,
    val status: QueueStatus = QueueStatus.PENDING,
    val errorMessage: String? = null
)

enum class QueueStatus {
    PENDING,
    ACTIVE,
    COMPLETED,
    FAILED
}

class PackDownloadQueueManager(
    private val maxConcurrent: Int = 2
) {
    private val tasks = linkedMapOf<String, QueuedPackTask>()

    fun enqueue(packId: String) {
        if (packId !in tasks) {
            tasks[packId] = QueuedPackTask(packId, QueueStatus.PENDING)
            promoteNext()
        }
    }

    fun markCompleted(packId: String) {
        if (packId in tasks) {
            tasks[packId] = QueuedPackTask(packId, QueueStatus.COMPLETED)
            promoteNext()
        }
    }

    fun markFailed(packId: String, reason: String) {
        if (packId in tasks) {
            tasks[packId] = QueuedPackTask(packId, QueueStatus.FAILED, reason)
            promoteNext()
        }
    }

    fun retry(packId: String) {
        if (tasks[packId]?.status == QueueStatus.FAILED) {
            tasks[packId] = QueuedPackTask(packId, QueueStatus.PENDING)
            promoteNext()
        }
    }

    fun snapshot(): List<QueuedPackTask> = tasks.values.toList()

    private fun promoteNext() {
        var activeCount = tasks.values.count { it.status == QueueStatus.ACTIVE }
        for ((id, task) in tasks) {
            if (activeCount >= maxConcurrent.coerceAtLeast(1)) break
            if (task.status == QueueStatus.PENDING) {
                tasks[id] = task.copy(status = QueueStatus.ACTIVE, errorMessage = null)
                activeCount += 1
            }
        }
    }
}
