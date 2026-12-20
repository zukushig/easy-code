package ink.inkweave.codetree.core.data

object SavepointTransactionGuard {
    private val validName = Regex("^[a-zA-Z_][a-zA-Z0-9_]{0,63}$")

    fun buildStatements(savepointName: String, succeeded: Boolean): List<String> {
        require(validName.matches(savepointName)) { "Invalid savepoint name: $savepointName" }
        return if (succeeded) {
            listOf(
                "SAVEPOINT $savepointName",
                "RELEASE SAVEPOINT $savepointName",
            )
        } else {
            listOf(
                "SAVEPOINT $savepointName",
                "ROLLBACK TO SAVEPOINT $savepointName",
                "RELEASE SAVEPOINT $savepointName",
            )
        }
    }
}
