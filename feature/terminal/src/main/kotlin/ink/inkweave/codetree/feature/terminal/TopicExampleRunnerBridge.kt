// 示例代码离线运行结果比对与练习判题桥接器，规范化换行符与尾随空白。
package ink.inkweave.codetree.feature.terminal

data class ExampleRunResult(
    val exampleId: String,
    val passed: Boolean,
    val normalizedActual: String,
    val normalizedExpected: String,
)

object TopicExampleRunnerBridge {
    fun normalizeOutput(raw: String): String {
        return raw
            .replace("\r\n", "\n")
            .lines()
            .joinToString("\n") { it.trimEnd() }
            .trim()
    }

    fun gradeOutput(
        exampleId: String,
        actualStdout: String,
        expectedOutput: String,
    ): ExampleRunResult {
        val normActual = normalizeOutput(actualStdout)
        val normExpected = normalizeOutput(expectedOutput)
        return ExampleRunResult(
            exampleId = exampleId,
            passed = normActual == normExpected,
            normalizedActual = normActual,
            normalizedExpected = normExpected,
        )
    }
}
