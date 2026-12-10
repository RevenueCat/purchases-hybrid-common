@file:OptIn(InternalRevenueCatAPI::class)

package com.revenuecat.purchases.hybridcommon.ui

import com.revenuecat.purchases.InternalRevenueCatAPI
import com.revenuecat.purchases.ui.revenuecatui.checkpoints.ErrorDialogFactory
import com.revenuecat.purchases.ui.revenuecatui.checkpoints.ErrorDialogFactory.Outcome
import java.util.WeakHashMap

internal val defaultCheckpointErrorDialogRegistry = CheckpointErrorDialogRegistry()

/** Tracks pending dialog requests and live factories. */
internal class CheckpointErrorDialogRegistry {

    class Factory(val callId: String)

    private data class PendingRequest(
        val callId: String,
        val completion: ErrorDialogFactory.Completion,
    )

    private val lock = Any()
    private val pending = mutableMapOf<String, PendingRequest>()

    // Native may discard a factory without a terminal callback (for example, after navigating back).
    private val factories = WeakHashMap<Factory, Unit>()

    fun begin(callId: String): Factory = synchronized(lock) {
        Factory(callId).also { factories[it] = Unit }
    }

    fun finish(factory: Factory) {
        synchronized(lock) { factories.remove(factory) }
    }

    val factoryCount: Int get() = synchronized(lock) { factories.size }

    /** Atomically rejects requests from detached factories. Completions run outside the lock. */
    fun register(
        requestId: String,
        factory: Factory,
        completion: ErrorDialogFactory.Completion,
    ): Boolean {
        val registered = synchronized(lock) {
            if (factory !in factories) {
                false
            } else {
                pending[requestId] = PendingRequest(factory.callId, completion)
                true
            }
        }
        if (!registered) completion.complete(Outcome.UseDefault)
        return registered
    }

    /** Returns false if [requestId] is unknown or already resolved. */
    fun resolve(requestId: String, outcome: Outcome): Boolean {
        val request = synchronized(lock) { pending.remove(requestId) } ?: return false
        request.completion.complete(outcome)
        return true
    }

    /** Cancels pending requests and detaches [callId], or all existing factories when null. */
    fun cancel(callId: String?) {
        takeCancelled(callId).forEach { it.complete(Outcome.UseDefault) }
    }

    /** Separates invalidation from callbacks so both checkpoint protocols can be invalidated before either resumes. */
    fun takeCancelled(callId: String?): List<ErrorDialogFactory.Completion> = synchronized(lock) {
        if (callId == null) {
            factories.clear()
            pending.values.toList().also { pending.clear() }
        } else {
            factories.keys.removeAll { it.callId == callId }
            val requests = pending.values.filter { it.callId == callId }
            pending.entries.removeAll { it.value.callId == callId }
            requests
        }
    }.map { it.completion }
}
