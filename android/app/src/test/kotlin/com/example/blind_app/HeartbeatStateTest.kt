package com.example.blind_app

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class HeartbeatStateTest {
    private val state = HeartbeatState().apply { start(now = 0, firstLimit = 100, nextLimit = 10) }

    @Test
    fun theFirstBeatMayTakeLongerThanTheNextOnes() {
        assertFalse(state.isOverdue(100))
        state.beat(100)
        assertFalse(state.isOverdue(110))
        assertTrue(state.isOverdue(111))
    }

    @Test
    fun aPausedFeatureIsNeverLateAndABeatWakesItAgain() {
        state.suspend()
        assertFalse(state.isOverdue(1000))
        assertFalse(state.isCutByDeath())
        state.beat(1000)
        assertTrue(state.isOverdue(1011))
    }

    @Test
    fun deathCountsOnlyWhileWatching() {
        assertTrue(state.isCutByDeath())
        state.stop()
        state.beat(5)
        assertFalse(state.isCutByDeath())
        assertFalse(state.isOverdue(1000))
    }
}
