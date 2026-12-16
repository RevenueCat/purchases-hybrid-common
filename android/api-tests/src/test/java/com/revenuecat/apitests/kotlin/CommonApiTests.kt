package com.revenuecat.apitests.kotlin

import android.app.Activity
import android.content.Context
import com.revenuecat.purchases.DangerousSettings
import com.revenuecat.purchases.Store
import com.revenuecat.purchases.common.PlatformInfo
import com.revenuecat.purchases.hybridcommon.ErrorContainer
import com.revenuecat.purchases.hybridcommon.OnNullableResult
import com.revenuecat.purchases.hybridcommon.OnResult
import com.revenuecat.purchases.hybridcommon.OnResultAny
import com.revenuecat.purchases.hybridcommon.OnResultList
import com.revenuecat.purchases.hybridcommon.canMakePayments
import com.revenuecat.purchases.hybridcommon.checkTrialOrIntroductoryPriceEligibility
import com.revenuecat.purchases.hybridcommon.configure
import com.revenuecat.purchases.hybridcommon.generateRewardVerificationToken
import com.revenuecat.purchases.hybridcommon.getAdRewards
import com.revenuecat.purchases.hybridcommon.getAppUserID
import com.revenuecat.purchases.hybridcommon.getCachedVirtualCurrencies
import com.revenuecat.purchases.hybridcommon.getCustomerInfo
import com.revenuecat.purchases.hybridcommon.getOfferings
import com.revenuecat.purchases.hybridcommon.getProductInfo
import com.revenuecat.purchases.hybridcommon.getPromotionalOffer
import com.revenuecat.purchases.hybridcommon.getProxyURLString
import com.revenuecat.purchases.hybridcommon.getStorefront
import com.revenuecat.purchases.hybridcommon.getVirtualCurrencies
import com.revenuecat.purchases.hybridcommon.invalidateCustomerInfoCache
import com.revenuecat.purchases.hybridcommon.invalidateVirtualCurrenciesCache
import com.revenuecat.purchases.hybridcommon.isAdTrackingEnabled
import com.revenuecat.purchases.hybridcommon.isAnonymous
import com.revenuecat.purchases.hybridcommon.logIn
import com.revenuecat.purchases.hybridcommon.logOut
import com.revenuecat.purchases.hybridcommon.overridePreferredLocale
import com.revenuecat.purchases.hybridcommon.pollRewardVerification
import com.revenuecat.purchases.hybridcommon.purchase
import com.revenuecat.purchases.hybridcommon.purchasePackage
import com.revenuecat.purchases.hybridcommon.purchaseProduct
import com.revenuecat.purchases.hybridcommon.purchaseSubscriptionOption
import com.revenuecat.purchases.hybridcommon.restorePurchases
import com.revenuecat.purchases.hybridcommon.setAllowSharingAppStoreAccount
import com.revenuecat.purchases.hybridcommon.setAppstackAttributionParams
import com.revenuecat.purchases.hybridcommon.setDebugLogsEnabled
import com.revenuecat.purchases.hybridcommon.setLogHandler
import com.revenuecat.purchases.hybridcommon.setLogHandlerWithOnResult
import com.revenuecat.purchases.hybridcommon.setLogLevel
import com.revenuecat.purchases.hybridcommon.setProxyURLString
import com.revenuecat.purchases.hybridcommon.setPurchasesAreCompletedBy
import com.revenuecat.purchases.hybridcommon.showInAppMessagesIfNeeded
import com.revenuecat.purchases.hybridcommon.spendVirtualCurrencies
import com.revenuecat.purchases.hybridcommon.syncPurchases
import com.revenuecat.purchases.hybridcommon.trackAdDisplayed
import com.revenuecat.purchases.hybridcommon.trackAdFailedToLoad
import com.revenuecat.purchases.hybridcommon.trackAdLoaded
import com.revenuecat.purchases.hybridcommon.trackAdOpened
import com.revenuecat.purchases.hybridcommon.trackAdRevenue
import com.revenuecat.purchases.hybridcommon.trackAdRewardEarnedUnverified
import com.revenuecat.purchases.hybridcommon.trackRewardedAdPromptAccepted
import com.revenuecat.purchases.hybridcommon.trackRewardedAdPromptShown
import com.revenuecat.purchases.models.InAppMessageType

@Suppress("unused", "DEPRECATION", "LongParameterList", "UNUSED_VARIABLE")
private class CommonApiTests {
    fun checkGetAdRewards(adUnitId: String, onResult: OnNullableResult) {
        getAdRewards(adUnitId, onResult)
    }

    fun checkSetAllowSharingAppStoreAccount(allow: Boolean) {
        setAllowSharingAppStoreAccount(allow)
    }

    fun checkGetOfferings(onResult: OnResult) {
        getOfferings(onResult)
    }

    fun checkGetProductInfo(
        productIDs: List<String>,
        type: String,
        onResult: OnResultList,
    ) {
        getProductInfo(productIDs, type, onResult)
    }

    fun checkPurchase(
        activity: Activity?,
        options: Map<String, Any?>,
        onResult: OnResult,
    ) {
        purchase(activity, options, onResult)
    }

    @Suppress("LongMethod")
    fun checkPurchaseProduct(
        activity: Activity?,
        productIdentifier: String,
        type: String,
        googleBasePlanId: String?,
        googleOldProductId: String?,
        googleReplacementMode: Int?,
        googleIsPersonalizedPrice: Boolean?,
        presentedOfferingContext: Map<String, Any?>?,
        addOnStoreProducts: List<Map<String, Any?>>?,
        addOnSubscriptionOptions: List<Map<String, Any?>>?,
        addOnPackages: List<Map<String, Any?>>?,
        storeReplacementModeString: String?,
        onResult: OnResult,
    ) {
        purchaseProduct(
            activity,
            productIdentifier,
            type,
            googleBasePlanId,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
        )

        purchaseProduct(
            activity,
            productIdentifier,
            type,
            googleBasePlanId,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
            addOnStoreProducts,
        )

        purchaseProduct(
            activity,
            productIdentifier,
            type,
            googleBasePlanId,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
            addOnStoreProducts,
            addOnSubscriptionOptions,
        )

        purchaseProduct(
            activity,
            productIdentifier,
            type,
            googleBasePlanId,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
            addOnStoreProducts,
            addOnSubscriptionOptions,
            addOnPackages,
        )

        purchaseProduct(
            activity,
            productIdentifier,
            type,
            googleBasePlanId,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
            addOnStoreProducts,
            addOnSubscriptionOptions,
            addOnPackages,
            storeReplacementModeString,
        )
    }

    fun checkPurchasePackage(
        activity: Activity?,
        packageIdentifier: String,
        presentedOfferingContext: Map<String, Any?>,
        googleOldProductId: String?,
        googleReplacementMode: Int?,
        googleIsPersonalizedPrice: Boolean?,
        onResult: OnResult,
        addOnStoreProducts: List<Map<String, Any?>>?,
        addOnSubscriptionOptions: List<Map<String, Any?>>?,
        addOnPackages: List<Map<String, Any?>>?,
        storeReplacementModeString: String?,
    ) {
        purchasePackage(
            activity,
            packageIdentifier,
            presentedOfferingContext,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            onResult,
        )

        purchasePackage(
            activity,
            packageIdentifier,
            presentedOfferingContext,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            onResult,
            addOnStoreProducts,
        )

        purchasePackage(
            activity,
            packageIdentifier,
            presentedOfferingContext,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            onResult,
            addOnStoreProducts,
            addOnSubscriptionOptions,
        )

        purchasePackage(
            activity,
            packageIdentifier,
            presentedOfferingContext,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            onResult,
            addOnStoreProducts,
            addOnSubscriptionOptions,
            addOnPackages,
        )

        purchasePackage(
            activity,
            packageIdentifier,
            presentedOfferingContext,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            onResult,
            addOnStoreProducts,
            addOnSubscriptionOptions,
            addOnPackages,
            storeReplacementModeString,
        )
    }

    @Suppress("LongMethod")
    fun checkPurchaseSubscriptionOption(
        activity: Activity?,
        productIdentifier: String,
        optionIdentifier: String,
        googleOldProductId: String?,
        googleReplacementMode: Int?,
        googleIsPersonalizedPrice: Boolean?,
        presentedOfferingContext: Map<String, Any?>?,
        onResult: OnResult,
        addOnStoreProducts: List<Map<String, Any?>>?,
        addOnSubscriptionOptions: List<Map<String, Any?>>?,
        addOnPackages: List<Map<String, Any?>>?,
        storeReplacementModeString: String?,
    ) {
        purchaseSubscriptionOption(
            activity,
            productIdentifier,
            optionIdentifier,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
        )

        purchaseSubscriptionOption(
            activity,
            productIdentifier,
            optionIdentifier,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
            addOnStoreProducts,
        )

        purchaseSubscriptionOption(
            activity,
            productIdentifier,
            optionIdentifier,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
            addOnStoreProducts,
            addOnSubscriptionOptions,
        )

        purchaseSubscriptionOption(
            activity,
            productIdentifier,
            optionIdentifier,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
            addOnStoreProducts,
            addOnSubscriptionOptions,
            addOnPackages,
        )

        purchaseSubscriptionOption(
            activity,
            productIdentifier,
            optionIdentifier,
            googleOldProductId,
            googleReplacementMode,
            googleIsPersonalizedPrice,
            presentedOfferingContext,
            onResult,
            addOnStoreProducts,
            addOnSubscriptionOptions,
            addOnPackages,
            storeReplacementModeString,
        )
    }

    fun checkGetAppUserId() {
        val appUserId: String = getAppUserID()
    }

    fun checkStorefrontCountryCode(callback: (Map<String, Any>?) -> Unit) {
        getStorefront(callback)
    }

    fun checkRestorePurchases(onResult: OnResult) {
        restorePurchases(onResult)
    }

    fun checkLogIn(
        appUserID: String,
        onResult: OnResult,
    ) {
        logIn(appUserID, onResult)
    }

    fun checkLogOut(onResult: OnResult) {
        logOut(onResult)
    }

    fun checkSetDebugLogsEnabled(enabled: Boolean) {
        setDebugLogsEnabled(enabled)
    }

    fun checkSetLogLevel(level: String) {
        setLogLevel(level)
    }

    fun checkSetLogHandler(callback: (logDetails: Map<String, String>) -> Unit) {
        setLogHandler(callback)
    }

    @Suppress("EmptyFunctionBlock")
    fun checkSetLogHandlerWithOnResult() {
        setLogHandlerWithOnResult(object : OnResult {
            override fun onReceived(map: Map<String, *>) {}
            override fun onError(errorContainer: ErrorContainer) {}
        })
    }

    fun checkSetProxyURLString(proxyURLString: String?) {
        setProxyURLString(proxyURLString)
    }

    fun checkGetProxyURLString() {
        val proxyURLString: String? = getProxyURLString()
    }

    fun checkGetCustomerInfo(onResult: OnResult) {
        getCustomerInfo(onResult)
    }

    fun checkSyncPurchases(onResult: OnResult) {
        syncPurchases()
        syncPurchases(onResult)
    }

    fun checkIsAnonymous() {
        val isAnonymous: Boolean = isAnonymous()
    }

    fun checkSetPurchasesAreCompletedBy(purchasesAreCompletedBy: String) {
        setPurchasesAreCompletedBy(purchasesAreCompletedBy)
    }

    fun checkCheckTrialOrIntroductoryPriceEligibility(productIdentifiers: List<String>) {
        val result: Map<String, Map<String, Any>> = checkTrialOrIntroductoryPriceEligibility(
            productIdentifiers,
        )
    }

    fun checkInvalidateCustomerInfoCache() {
        invalidateCustomerInfoCache()
    }

    fun checkCanMakePayments(
        context: Context,
        features: List<Int>,
        onResult: OnResultAny<Boolean>,
    ) {
        canMakePayments(context, features, onResult)
    }

    fun checkShowInAppMessagesIfNeeded(activity: Activity?) {
        showInAppMessagesIfNeeded(activity)
        showInAppMessagesIfNeeded(activity, listOf(InAppMessageType.BILLING_ISSUES))
        showInAppMessagesIfNeeded(activity, null)
    }

    fun checkConfigure(
        context: Context,
        apiKey: String,
        appUserID: String?,
        purchasesAreCompletedBy: String?,
        platformInfo: PlatformInfo,
        store: Store,
        dangerousSettings: DangerousSettings,
        shouldShowInAppMessagesAutomatically: Boolean?,
        verificationMode: String?,
        pendingTransactionsForPrepaidPlansEnabled: Boolean?,
        diagnosticsEnabled: Boolean?,
        automaticDeviceIdentifierCollectionEnabled: Boolean?,
        preferredLocale: String?,
        galaxyBillingMode: String?,
    ) {
        configure(context, apiKey, appUserID, purchasesAreCompletedBy, platformInfo)
        configure(context, apiKey, appUserID, purchasesAreCompletedBy, platformInfo, store, dangerousSettings)
        configure(
            context,
            apiKey,
            appUserID,
            purchasesAreCompletedBy,
            platformInfo,
            store,
            dangerousSettings,
            shouldShowInAppMessagesAutomatically,
        )
        configure(
            context,
            apiKey,
            appUserID,
            purchasesAreCompletedBy,
            platformInfo,
            store,
            dangerousSettings,
            shouldShowInAppMessagesAutomatically,
            verificationMode,
            pendingTransactionsForPrepaidPlansEnabled = pendingTransactionsForPrepaidPlansEnabled,
            diagnosticsEnabled = diagnosticsEnabled,
        )
        configure(
            context,
            apiKey,
            appUserID,
            purchasesAreCompletedBy,
            platformInfo,
            store,
            dangerousSettings,
            shouldShowInAppMessagesAutomatically,
            verificationMode,
            pendingTransactionsForPrepaidPlansEnabled = pendingTransactionsForPrepaidPlansEnabled,
            diagnosticsEnabled = diagnosticsEnabled,
            automaticDeviceIdentifierCollectionEnabled = automaticDeviceIdentifierCollectionEnabled,
        )
        configure(
            context,
            apiKey,
            appUserID,
            purchasesAreCompletedBy,
            platformInfo,
            store,
            dangerousSettings,
            shouldShowInAppMessagesAutomatically,
            verificationMode,
            pendingTransactionsForPrepaidPlansEnabled = pendingTransactionsForPrepaidPlansEnabled,
            diagnosticsEnabled = diagnosticsEnabled,
            automaticDeviceIdentifierCollectionEnabled = automaticDeviceIdentifierCollectionEnabled,
            preferredLocale = preferredLocale,
            galaxyBillingMode = galaxyBillingMode,
        )
    }

    fun checkConfigureWithIamEnabled(
        context: Context,
        apiKey: String,
        appUserID: String?,
        platformInfo: PlatformInfo,
        iamEnabled: Boolean?,
    ) {
        configure(context, apiKey, appUserID, platformInfo = platformInfo, iamEnabled = iamEnabled)
    }

    fun checkConfigureWithDeviceIdentifierCollectionMode(
        context: Context,
        apiKey: String,
        appUserID: String?,
        platformInfo: PlatformInfo,
        deviceIdentifierCollectionMode: String?,
    ) {
        configure(
            context,
            apiKey,
            appUserID,
            platformInfo = platformInfo,
            deviceIdentifierCollectionMode = deviceIdentifierCollectionMode,
        )
    }

    fun checkConfigureWithAdTracking(context: Context, apiKey: String, platformInfo: PlatformInfo) {
        configure(context, apiKey, appUserID = null, platformInfo = platformInfo, adTrackingEnabled = false)
        val enabled: Boolean = isAdTrackingEnabled
        isAdTrackingEnabled = enabled
    }

    fun checkGetPromotionalOffer() {
        val errorContainer: ErrorContainer = getPromotionalOffer()
    }

    fun checkErrorContainer(code: Int, message: String, info: Map<String, Any?>) {
        val errorContainer = ErrorContainer(code, message, info)
        val storedCode = errorContainer.code
        val storedMessage = errorContainer.message
        val storedInfo = errorContainer.info
    }

    private fun checkGetVirtualCurrencies(onResult: OnResult) {
        getVirtualCurrencies(onResult)
    }

    private fun checkInvalidateVirtualCurrenciesCache() {
        invalidateVirtualCurrenciesCache()
    }

    private fun checkGetCachedVirtualCurrencies() {
        val cachedVirtualCurrencies: Map<String, Any?>? = getCachedVirtualCurrencies()
    }

    private fun checkSpendVirtualCurrencies(amounts: Map<String, Any?>, reference: String?, onResult: OnResult) {
        spendVirtualCurrencies(amounts, reference, onResult)
    }

    private fun checkOverridePreferredLocale(locale: String?) {
        overridePreferredLocale(locale)
    }

    private fun checkSetAppstackAttributionParams(data: Map<String, Any>, onResult: OnResult) {
        setAppstackAttributionParams(data, onResult)
    }

    private fun checkGenerateRewardVerificationToken(impressionId: String) {
        val token: Map<String, Any> = generateRewardVerificationToken(impressionId)
    }

    private fun checkPollRewardVerification(
        clientTransactionId: String,
        onResult: OnResult,
        trackingMetadata: Map<String, Any?>?,
    ) {
        pollRewardVerification(clientTransactionId, onResult)
        pollRewardVerification(clientTransactionId, onResult, trackingMetadata)
    }

    private fun checkAdTracking(adData: Map<String, Any?>) {
        trackAdDisplayed(adData)
        trackAdOpened(adData)
        trackAdRevenue(adData)
        trackAdLoaded(adData)
        trackAdFailedToLoad(adData)
        trackAdRewardEarnedUnverified(adData)
        trackRewardedAdPromptShown(adData)
        trackRewardedAdPromptAccepted(adData)
    }
}
