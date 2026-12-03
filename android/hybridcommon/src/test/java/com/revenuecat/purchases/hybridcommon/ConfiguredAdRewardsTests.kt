package com.revenuecat.purchases.hybridcommon

import com.revenuecat.purchases.Purchases
import com.revenuecat.purchases.PurchasesErrorCode
import com.revenuecat.purchases.ads.AdRewardConfiguration
import com.revenuecat.purchases.ads.ConfiguredAdRewards
import com.revenuecat.purchases.interfaces.GetAdRewardsCallback
import io.mockk.every
import io.mockk.mockk
import io.mockk.mockkObject
import io.mockk.slot
import io.mockk.unmockkObject
import io.mockk.verify
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test

@OptIn(ExperimentalCoroutinesApi::class)
class ConfiguredAdRewardsTests {
    private val purchases = mockk<Purchases>()
    private val onResult = mockk<OnNullableResult>(relaxed = true)
    private val callback = slot<GetAdRewardsCallback>()
    private val mainDispatcher = StandardTestDispatcher()

    @BeforeEach
    fun setup() {
        Dispatchers.setMain(mainDispatcher)
        mockkObject(Purchases.Companion)
        every { Purchases.isConfigured } returns true
        every { Purchases.sharedInstance } returns purchases
        every { purchases.getAdRewards(any(), capture(callback)) } answers { }
    }

    @AfterEach
    fun teardown() {
        unmockkObject(Purchases.Companion)
        Dispatchers.resetMain()
    }

    @Test
    fun `reports one configuration error on main without accessing the singleton when unconfigured`() {
        every { Purchases.isConfigured } returns false

        getAdRewards("unit", onResult)

        verify(exactly = 0) { onResult.onError(any()) }
        mainDispatcher.scheduler.runCurrent()

        verify(exactly = 0) { Purchases.sharedInstance }
        verify(exactly = 0) { onResult.onReceived(any()) }
        verify(exactly = 1) { onResult.onError(any()) }
        verify {
            onResult.onError(
                match {
                    it.code == PurchasesErrorCode.ConfigurationError.code &&
                        it.info["readableErrorCode"] == PurchasesErrorCode.ConfigurationError.name
                },
            )
        }
    }

    @Test
    fun `reports one configuration error if Purchases closes before the singleton lookup`() {
        every { Purchases.sharedInstance } throws UninitializedPropertyAccessException()

        getAdRewards("unit", onResult)

        mainDispatcher.scheduler.runCurrent()

        verify(exactly = 0) { onResult.onReceived(any()) }
        verify(exactly = 1) { onResult.onError(any()) }
        verify { onResult.onError(match { it.code == PurchasesErrorCode.ConfigurationError.code }) }
    }

    @Test
    fun `forwards exact case sensitive ID and unavailable result`() {
        getAdRewards(" Ad-Unit-ID ", onResult)
        callback.captured.onReceived(null)

        verify(exactly = 1) { purchases.getAdRewards(" Ad-Unit-ID ", any()) }
        verify(exactly = 1) { onResult.onReceived(null) }
        verify(exactly = 0) { onResult.onError(any()) }
    }

    @Test
    fun `maps resolved native rewards to callback`() {
        val rewards = mockk<ConfiguredAdRewards>()
        every { rewards.reward } returns AdRewardConfiguration.UnsupportedReward
        every { rewards.moreRewards } returns emptyList()

        getAdRewards("unit", onResult)
        callback.captured.onReceived(rewards)

        verify(exactly = 1) {
            onResult.onReceived(
                mapOf(
                    "reward" to mapOf("type" to "unsupported_reward"),
                    "moreRewards" to emptyList<Map<String, Any>>(),
                ),
            )
        }
    }

    @Test
    fun `no configured reward is distinct from unavailable without retaining previous result`() {
        val noRewards = mockk<ConfiguredAdRewards>()
        every { noRewards.reward } returns null
        every { noRewards.moreRewards } returns emptyList()

        getAdRewards("unit", onResult)
        callback.captured.onReceived(noRewards)
        getAdRewards("unit", onResult)
        callback.captured.onReceived(null)

        verify(exactly = 2) { purchases.getAdRewards("unit", any()) }
        verify(exactly = 1) {
            onResult.onReceived(mapOf("reward" to null, "moreRewards" to emptyList<Map<String, Any>>()))
        }
        verify(exactly = 1) { onResult.onReceived(null) }
        verify(exactly = 0) { onResult.onError(any()) }
    }
}
