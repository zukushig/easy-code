package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.ApkSizeBudgetGate
import ink.inkweave.codetree.core.common.ApkSizeBudgetPolicy
import ink.inkweave.codetree.feature.ai.AwqChannelScaleEstimator
import ink.inkweave.codetree.feature.learn.DinicFlowGraphSolver
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SizeBudgetAwqAndDinicTest {
    @Test
    fun apkSizeGateChecksBudgetAndLocales() {
        val policy = ApkSizeBudgetPolicy(
            maxBaseDownloadMb = 25.0,
            enableR8Minify = true,
            enableShrinkResources = true,
            keptResourceLocales = setOf("zh-rCN", "en"),
            preferVectorAndWebp = true,
        )
        assertTrue(ApkSizeBudgetGate.isWithinBudget(policy, 18.4, setOf("zh-rCN", "en")))
        assertFalse(ApkSizeBudgetGate.isWithinBudget(policy, 28.0, setOf("zh-rCN", "en")))
        assertFalse(ApkSizeBudgetGate.isWithinBudget(policy, 18.4, setOf("zh-rCN", "fr")))
    }

    @Test
    fun awqEstimatorAmplifiesSalientChannels() {
        val scales = AwqChannelScaleEstimator.computeChannelScales(doubleArrayOf(1.0, 9.0), alpha = 0.5)
        assertTrue(scales[1] > scales[0])
    }

    @Test
    fun dinicSolverComputesExactMaxFlow() {
        val dinic = DinicFlowGraphSolver(4)
        dinic.addEdge(0, 1, 10)
        dinic.addEdge(0, 2, 5)
        dinic.addEdge(1, 2, 15)
        dinic.addEdge(1, 3, 5)
        dinic.addEdge(2, 3, 10)
        assertEquals(15, dinic.maxFlow(0, 3))
    }
}
