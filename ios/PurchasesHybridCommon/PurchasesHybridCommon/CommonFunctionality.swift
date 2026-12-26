//
//  CommonFunctionality.swift
//  PurchasesHybridCommon
//
//  Created by Andrés Boedo on 4/19/22.
//  Copyright © 2022 RevenueCat. All rights reserved.
//

import Foundation
import StoreKit
#if os(iOS)
import UIKit
#endif
@_spi(Internal) import RevenueCat


@objc(RCCommonFunctionality) public class CommonFunctionality: NSObject {

    @_spi(Internal)
    public typealias InstanceType = PurchasesType & PurchasesSwiftType

    @_spi(Internal)
    public static var sharedInstance: InstanceType {
        get {
            guard let purchases = Self._sharedInstance else {
                fatalError("Purchases has not been configured. Please configure the SDK before calling this method")
            }

            return purchases
        }
        set {
            Self._sharedInstance = newValue
        }
    }

    private static var _sharedInstance: InstanceType?

    // MARK: properties and configuration

    @objc public static var simulatesAskToBuyInSandbox: Bool = false
    @objc public static var appUserID: String { Self.sharedInstance.appUserID }
    @objc public static var isAnonymous: Bool { Self.sharedInstance.isAnonymous }
    @objc public static var hybridCommonVersion: String { Constants.hybridCommonVersion }

    @objc public static var proxyURLString: String? {
        get { Purchases.proxyURL?.absoluteString }
        set {
            if let value = newValue {
                let url: URL?
                // Starting with iOS 17, URL(string:) returns a non-nil value from invalid URLs. 
                // So we use a new method to get the old behavior.
                // Since the new method isn't recognized by older Xcodes, we use Swift 5.9 as a proxy for Xcode 15+.
                // https://developer.apple.com/documentation/xcode-release-notes/xcode-15_0-release-notes
                #if swift(>=5.9)
                if #available(iOS 17.0, macCatalyst 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *) {
                    url = URL(string: value, encodingInvalidCharacters: false)
                } else {
                    url = URL(string: value)
                }
                #else
                url = URL(string: value)
                #endif
                guard let proxyURL = url else {
                    fatalError("could not set the proxyURL, provided value is not a valid URL: \(value)")
                }
                Purchases.proxyURL = proxyURL
            } else {
                Purchases.proxyURL = nil
            }
        }
    }

    @objc public var simulatesAskToBuyInSandbox: Bool {
        get {
            // all other platforms already support this feature
            if #available(macOS 10.14, *) {
                return Purchases.simulatesAskToBuyInSandbox
            } else {
                return false
            }
        }
        set {
            // all other platforms already support this feature
            if #available(macOS 10.14, *) {
                Purchases.simulatesAskToBuyInSandbox = newValue
            } else {
                NSLog("called setSimulatesAskToBuyInSandbox, but it's not available on this platform / OS version")
            }
        }
    }

    internal static var promoOffersByTimestamp: [String: PromotionalOffer] = [:]
    internal static var winBackOffersByID: [String: WinBackOffer] = [:]

    @available(*, deprecated, message: "Use the set<NetworkId> functions instead")
    @objc public static func setAllowSharingStoreAccount(_ allowSharingStoreAccount: Bool) {
        Self.sharedInstance.allowSharingAppStoreAccount = allowSharingStoreAccount
    }

    @available(*, deprecated, message: "Use setLogLevel instead")
    @objc public static func setDebugLogsEnabled(_ enabled: Bool) {
        Purchases.logLevel = enabled ? .debug : .info
    }

    @objc public static func setLogLevel(_ level: String) {
        guard let level = LogLevel.levelsByDescription[level] else {
            NSLog("Unrecognized log level '\(level)'")
            return
        }

        Purchases.logLevel = level
    }

    /**
     * Sets a log handler and forwards all logs to completion function.
     *
     * - Parameter onLogReceived: Gets a map with two keys: `logLevel` (``LogLevel``  name uppercased), and `message` (the log message)
     */
    @objc public static func setLogHander(onLogReceived: @escaping ([String: String]) -> Void) {
        Purchases.logHandler = { logLevel, message in
            let logDetails = [
                "logLevel": logLevel.description,
                "message": message
            ]
            onLogReceived(logDetails)
        }
    }

    @objc public static func setTrackedEventListener(onEventReceived: @escaping ([String: Any]) -> Void) {
        Purchases.shared.eventsListener = TrackedEventListener(callback: onEventReceived)
    }

    @available(iOS 14.3, macOS 11.1, macCatalyst 14.3, *)
    @available(tvOS, unavailable)
    @available(watchOS, unavailable)
    @objc public static func enableAdServicesAttributionTokenCollection() {
        Self.sharedInstance.attribution.enableAdServicesAttributionTokenCollection()
    }

    @objc public static func setPurchasesAreCompletedBy(_ purchasesAreCompletedBy: String) {
        if let actualPurchasesAreCompletedBy = PurchasesAreCompletedBy(name: purchasesAreCompletedBy) {
            Self.sharedInstance.purchasesAreCompletedBy = actualPurchasesAreCompletedBy
        }
    }

    @objc public static func invalidateCustomerInfoCache() {
        Self.sharedInstance.invalidateCustomerInfoCache()
    }

    @objc public static func getStorefront(completion: @escaping ([String: Any]?) -> Void) {
        Self.sharedInstance.getStorefront { storefront in
            var storefrontMap: [String: Any]? = nil
            if let storefront = storefront {
                storefrontMap = ["identifier": storefront.identifier, "countryCode": storefront.countryCode]
            }
            completion(storefrontMap)
        }
    }

#if os(iOS)
    @available(iOS 14.0, *)
    @available(tvOS, unavailable)
    @available(macOS, unavailable)
    @available(watchOS, unavailable)
    @available(macCatalyst, unavailable)
    @objc public static func presentCodeRedemptionSheet() {
        Self.sharedInstance.presentCodeRedemptionSheet()
    }
#endif

    @objc public static func canMakePaymentsWithFeatures(_ features: [Int]) -> Bool {
        // Features are for Google Play only, so we ignore them for iOS.
        // See https://sdk.revenuecat.com/android/5.1.1/purchases/com.revenuecat.purchases/-purchases/-companion/can-make-payments.html
        return Purchases.canMakePayments()
    }
}

// MARK: Refund request
@objc public extension CommonFunctionality {

#if os(iOS)
    @available(iOS 15.0, *)
    @available(tvOS, unavailable)
    @available(macOS, unavailable)
    @available(watchOS, unavailable)
    @objc(beginRefundRequestProductId:completionBlock:)
    static func beginRefundRequest(productId: String,
                                   completion: @escaping (ErrorContainer?) -> Void) {
        Self.sharedInstance.beginRefundRequest(forProduct: productId) { result in
            Self.processRefundRequestResultWithCompletion(refundRequestResult: result, completion: completion)
        }
    }

    @available(iOS 15.0, *)
    @available(tvOS, unavailable)
    @available(macOS, unavailable)
    @available(watchOS, unavailable)
    @objc(beginRefundRequestEntitlementId:completionBlock:)
    static func beginRefundRequest(entitlementId: String,
                                   completion: @escaping (ErrorContainer?) -> Void) {
        Self.sharedInstance.beginRefundRequest(forEntitlement: entitlementId) { result in
            Self.processRefundRequestResultWithCompletion(refundRequestResult: result, completion: completion)
        }
    }

    @available(iOS 15.0, *)
    @available(tvOS, unavailable)
    @available(macOS, unavailable)
    @available(watchOS, unavailable)
    @objc(beginRefundRequestForActiveEntitlementCompletion:)
    static func beginRefundRequestForActiveEntitlement(completion: @escaping (ErrorContainer?) -> Void) {
        Self.sharedInstance.beginRefundRequestForActiveEntitlement { result in
            Self.processRefundRequestResultWithCompletion(refundRequestResult: result, completion: completion)
        }
    }
#endif

}

#if os(iOS) || os(macOS) || VISION_OS

// MARK: Manage subscriptions
@objc public extension CommonFunctionality {

    @available(iOS 13.0, macOS 10.15, *)
    @available(watchOS, unavailable)
    @available(tvOS, unavailable)
    @objc(showManageSubscriptions:)
    static func showManageSubscriptions(completion: @escaping (ErrorContainer?) -> Void) {
        _ = Task<Void, Never> {
            do {
                try await Self.sharedInstance.showManageSubscriptions()
                completion(nil)
            } catch {
                completion(Self.createErrorContainer(error: error))
            }
        }
    }
}

#endif

// MARK: In app messages
@objc public extension CommonFunctionality {

#if os(iOS) || targetEnvironment(macCatalyst) || VISION_OS
    @available(iOS 16.0, *)
    @available(tvOS, unavailable)
    @available(macOS, unavailable)
    @available(watchOS, unavailable)
    @objc(showStoreMessagesCompletion:)
    static func showStoreMessages(completion: @escaping () -> Void) {
        _ = Task<Void, Never> {
            await Self.sharedInstance.showStoreMessages(for: Set(StoreMessageType.allCases))
            completion()
        }
    }

    @available(iOS 16.0, *)
    @available(tvOS, unavailable)
    @available(macOS, unavailable)
    @available(watchOS, unavailable)
    @objc(showStoreMessagesForTypes:completion:)
    static func showStoreMessages(forRawValues rawValues: Set<NSNumber>,
                                  completion: @escaping () -> Void) {
        let storeMessageTypes = rawValues.compactMap { number in
            StoreMessageType(rawValue: number.intValue)
        }
        _ = Task<Void, Never> {
            await Self.sharedInstance.showStoreMessages(for: Set(storeMessageTypes))
            completion()
        }
    }
#endif

}

// MARK: purchasing and restoring
@objc public extension CommonFunctionality {

    @objc(restorePurchasesWithCompletionBlock:)
    static func restorePurchases(completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        let customerInfoCompletion = customerInfoCompletionBlock(from: completion)
        Self.sharedInstance.restorePurchases(completion: customerInfoCompletion)
    }

    @objc(syncPurchasesWithCompletionBlock:)
    static func syncPurchases(completion: (([String: Any]?, ErrorContainer?) -> Void)?) {
        if let completion = completion {
            let customerInfoCompletion = customerInfoCompletionBlock(from: completion)
            Self.sharedInstance.syncPurchases(completion: customerInfoCompletion)
        } else {
            Self.sharedInstance.syncPurchases(completion: nil)
        }
    }

    @objc(purchase:completionBlock:)
    static func purchase(options: [String: Any],
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        do {
            let validatedParams = try Self.validatePurchaseParams(options)
            if validatedParams.introductoryOfferEligibilityJWS != nil {
                Self.purchaseWithIntroductoryOfferEligibility(validatedParams, completion: completion)
                return
            }
            switch validatedParams.purchasableItem {
            case let .package(packageIdentifier):
                if let presentedOfferingContext = validatedParams.presentedOfferingContext {
                    if let winBackOfferID = validatedParams.winBackOfferID {
                        Self.purchase(package: packageIdentifier,
                                      presentedOfferingContext: presentedOfferingContext,
                                      winBackOfferID: winBackOfferID,
                                      completion: completion)
                    } else {
                        Self.purchase(package: packageIdentifier,
                                      presentedOfferingContext: presentedOfferingContext,
                                      signedDiscountTimestamp: validatedParams.signedDiscountTimestamp,
                                      completion: completion)
                    }
                } else {
                    completion(nil,
                               Self.purchaseInvalidError("When purchasing a package, a presentedOfferingContext must be provided."))
                }
            case let .product(productIdentifier):
                if let winBackOfferID = validatedParams.winBackOfferID {
                    Self.purchase(product: productIdentifier,
                                  winBackOfferID: winBackOfferID,
                                  completion: completion)
                } else {
                    Self.purchase(product: productIdentifier,
                                  signedDiscountTimestamp: validatedParams.signedDiscountTimestamp,
                                  completion: completion)
                }
            }
        } catch {
            completion(nil, Self.createErrorContainer(error: error))
        }
    }

    /// Purchases with a developer-signed introductory offer eligibility JWS. Unsupported paths fail before purchase.
    /// This selector also lets hybrid bridges detect support in their installed PHC version.
    @objc(purchase:introductoryOfferEligibilityJWS:completionBlock:)
    static func purchase(options: [String: Any],
                         introductoryOfferEligibilityJWS: String,
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        var options = options
        options["introductoryOfferEligibilityJWS"] = introductoryOfferEligibilityJWS
        Self.purchase(options: options, completion: completion)
    }

    @nonobjc private static func purchaseWithIntroductoryOfferEligibility(
        _ params: CommonPurchaseParams,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        // Older native SDK builds and non-SK2 products can silently discard the JWS. Never fall back to a
        // regular purchase: the token may deny an introductory offer that StoreKit would otherwise grant.
        #if compiler(>=6.1)
        if #available(iOS 15.0, macOS 15.4, tvOS 18.4, watchOS 11.4, visionOS 2.4, *) {
            let purchase: (StoreProduct, Package?) -> Void = { product, package in
                guard product.sk2Product != nil else {
                    completion(nil, Self.createErrorContainer(error: ErrorCode.unsupportedError))
                    return
                }
                let builder = package.map { PurchaseParams.Builder(package: $0) }
                    ?? PurchaseParams.Builder(product: product)
                if let jws = params.introductoryOfferEligibilityJWS {
                    _ = builder.with(introductoryOfferEligibilityJWS: jws)
                }
                Self.sharedInstance.purchase(builder.build(),
                                             completion: Self.createPurchaseCompletionBlock(completion: completion))
            }
            switch params.purchasableItem {
            case let .product(identifier):
                Self.product(with: identifier) { product in
                    guard let product = product else {
                        completion(nil, Self.productNotFoundError(description: "Couldn't find product.", userCancelled: false))
                        return
                    }
                    purchase(product, nil)
                }
            case let .package(identifier):
                guard let context = params.presentedOfferingContext else {
                    completion(nil, Self.purchaseInvalidError(
                        "When purchasing a package, a presentedOfferingContext must be provided."
                    ))
                    return
                }
                Self.package(withIdentifier: identifier,
                             presentedOfferingContext: Self.toPresentedOfferingContext(presentedOfferingContext: context)) {
                    result in
                    switch result {
                    case let .failure(error):
                        completion(nil, ErrorContainer(error: error, extraPayload: [:]))
                    case .success(nil):
                        completion(nil, Self.productNotFoundError(description: "Couldn't find package", userCancelled: false))
                    case let .success(package?):
                        purchase(package.storeProduct, package)
                    }
                }
            }
            return
        }
        #endif
        completion(nil, Self.createErrorContainer(error: ErrorCode.unsupportedError))
    }

    @objc(purchaseProduct:signedDiscountTimestamp:completionBlock:)
    static func purchase(product productIdentifier: String,
                         signedDiscountTimestamp: String?,
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.purchase(product: productIdentifier,
                      signedDiscountTimestamp: signedDiscountTimestamp,
                      configure: nil,
                      completion: completion)
    }

    #if os(iOS) && compiler(>=5.9)
    /// The scene anchors StoreKit 2 confirmation UI and the RevenueCat Test Store dialog. StoreKit 1 ignores it.
    @available(iOS 17.0, *)
    @objc(purchaseProduct:signedDiscountTimestamp:confirmInScene:completionBlock:)
    static func purchase(product productIdentifier: String,
                         signedDiscountTimestamp: String?,
                         confirmInScene: UIWindowScene,
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.purchase(product: productIdentifier,
                      signedDiscountTimestamp: signedDiscountTimestamp,
                      configure: { _ = $0.with(confirmInScene: confirmInScene) },
                      completion: completion)
    }
    #endif

    @nonobjc private static func purchase(
        product productIdentifier: String,
        signedDiscountTimestamp: String?,
        configure: ((PurchaseParams.Builder) -> Void)?,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        self.product(with: productIdentifier) { storeProduct in
            guard let storeProduct = storeProduct else {
                completion(nil, productNotFoundError(description: "Couldn't find product.", userCancelled: false))
                return
            }

            Self.purchase(PurchaseParams.Builder(product: storeProduct),
                          signedDiscountTimestamp: signedDiscountTimestamp,
                          configure: configure,
                          completion: completion)
        }
    }

    @objc(purchasePackage:presentedOfferingContext:signedDiscountTimestamp:completionBlock:)
    static func purchase(package packageIdentifier: String,
                         presentedOfferingContext: [String: Any],
                         signedDiscountTimestamp: String?,
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.purchase(package: packageIdentifier,
                      presentedOfferingContext: presentedOfferingContext,
                      signedDiscountTimestamp: signedDiscountTimestamp,
                      configure: nil,
                      completion: completion)
    }

    #if os(iOS) && compiler(>=5.9)
    /// The scene anchors StoreKit 2 confirmation UI and the RevenueCat Test Store dialog. StoreKit 1 ignores it.
    @available(iOS 17.0, *)
    @objc(purchasePackage:presentedOfferingContext:signedDiscountTimestamp:confirmInScene:completionBlock:)
    static func purchase(package packageIdentifier: String,
                         presentedOfferingContext: [String: Any],
                         signedDiscountTimestamp: String?,
                         confirmInScene: UIWindowScene,
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.purchase(package: packageIdentifier,
                      presentedOfferingContext: presentedOfferingContext,
                      signedDiscountTimestamp: signedDiscountTimestamp,
                      configure: { _ = $0.with(confirmInScene: confirmInScene) },
                      completion: completion)
    }
    #endif

    @nonobjc private static func purchase(
        package packageIdentifier: String,
        presentedOfferingContext: [String: Any],
        signedDiscountTimestamp: String?,
        configure: ((PurchaseParams.Builder) -> Void)?,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        Self.package(
            withIdentifier: packageIdentifier,
            presentedOfferingContext: Self.toPresentedOfferingContext(presentedOfferingContext: presentedOfferingContext)
        ) { result in
            let package: Package
            switch result {
            case let .failure(error):
                completion(nil, ErrorContainer(error: error, extraPayload: [:]))
                return
            case .success(nil):
                let error = productNotFoundError(description: "Couldn't find package", userCancelled: false)
                completion(nil, error)
                return
            case let .success(foundPackage?):
                package = foundPackage
            }

            Self.purchase(PurchaseParams.Builder(package: package),
                          signedDiscountTimestamp: signedDiscountTimestamp,
                          configure: configure,
                          completion: completion)
        }
    }

    @nonobjc private static func purchase(
        _ builder: PurchaseParams.Builder,
        signedDiscountTimestamp: String?,
        configure: ((PurchaseParams.Builder) -> Void)?,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        let offer = signedDiscountTimestamp.flatMap { Self.promoOffersByTimestamp[$0] }
        if signedDiscountTimestamp != nil && offer == nil {
            completion(nil, productNotFoundError(description: "Couldn't find discount.", userCancelled: false))
            return
        }

        if let offer = offer {
            _ = builder.with(promotionalOffer: offer)
        }
        configure?(builder)
        Self.sharedInstance.purchase(builder.build(), completion: Self.createPurchaseCompletionBlock(completion: completion))
    }

    @objc(makeDeferredPurchase:completionBlock:)
    static func makeDeferredPurchase(_ startPurchase: StartPurchaseBlock,
                                     completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        startPurchase(Self.createPurchaseCompletionBlock(completion: completion))
    }

    private static func createPurchaseCompletionBlock(
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) -> @Sendable (StoreTransaction?,
                    CustomerInfo?,
                    Error?,
                    Bool) -> Void {
        return { transaction, customerInfo, error, userCancelled in
            if let error = error {
                completion(nil, Self.createErrorContainer(error: error, userCancelled: userCancelled))
            } else if let customerInfo = customerInfo,
                      let transaction = transaction {
                completion([
                    "customerInfo": customerInfo.dictionary,
                    "productIdentifier": transaction.productIdentifier,
                    "transaction": transaction.dictionary
                ], nil)
            } else {
                completion(
                    nil,
                    ErrorContainer(error: ErrorCode.unknownError as NSError, extraPayload: [:])
                )
            }
        }
    }

}

// MARK: identity
@objc public extension CommonFunctionality {

    @objc(logInWithAppUserID:completionBlock:)
    static func logIn(appUserID: String, completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.sharedInstance.logIn(appUserID) { customerInfo, created, error in
            if let error = error {
                completion(nil, ErrorContainer(error: error, extraPayload: [:]))
            } else if let customerInfo = customerInfo {
                completion([
                    "customerInfo": customerInfo.dictionary,
                    "created": created
                ], nil)
            } else {
                let error = ErrorCode.unknownError as NSError
                completion(nil, ErrorContainer(error: error, extraPayload: [:]))
            }
        }
    }

    @objc(logOutWithCompletionBlock:)
    static func logOut(completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.sharedInstance.logOut(completion: customerInfoCompletionBlock(from: completion))
    }

    @objc(getCustomerInfoWithCompletionBlock:)
    static func customerInfo(completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.customerInfo(fetchPolicy: .default, completion: completion)
    }

    internal static func customerInfo(
        fetchPolicy: CacheFetchPolicy,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        Self.sharedInstance.getCustomerInfo(fetchPolicy: fetchPolicy,
                                         completion: customerInfoCompletionBlock(from: completion))
    }

}

// MARK: offerings and eligibility
@objc public extension CommonFunctionality {

    @objc(getOfferingsWithCompletionBlock:)
    static func getOfferings(completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.sharedInstance.getOfferings { offerings, error in
            if let error = error {
                let errorContainer = ErrorContainer(error: error, extraPayload: [:])
                completion(nil, errorContainer)
            } else {
                completion(offerings?.dictionary, nil)
            }
        }
    }

    @objc(getCurrentOfferingForPlacement:completionBlock:)
    static func getCurrentOffering(
        forPlacement placementIdentifier: String,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        Self.sharedInstance.getOfferings { offerings, error in
            if let error = error {
                let errorContainer = ErrorContainer(error: error, extraPayload: [:])
                completion(nil, errorContainer)
            } else {
                let offering = offerings?.currentOffering(forPlacement: placementIdentifier)
                let dict = offering?.dictionary
                completion(dict, nil)
            }
        }
    }

    @objc(syncAttributesAndOfferingsIfNeededWithCompletionBlock:)
    static func syncAttributesAndOfferingsIfNeeded(completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.sharedInstance.syncAttributesAndOfferingsIfNeeded { offerings, error in
            if let error = error {
                let errorContainer = ErrorContainer(error: error, extraPayload: [:])
                completion(nil, errorContainer)
            } else {
                completion(offerings?.dictionary, nil)
            }
        }
    }

    @objc(setAppstackAttributionParams:completionBlock:)
    static func setAppstackAttributionParams(
        _ data: [String: Any],
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        Self.sharedInstance.attribution.setAppstackAttributionParams(data) { offerings, error in
            if let error = error {
                let errorContainer = ErrorContainer(error: error, extraPayload: [:])
                completion(nil, errorContainer)
            } else {
                completion(offerings?.dictionary, nil)
            }
        }
    }

    @objc(checkTrialOrIntroductoryPriceEligibility:completionBlock:)
    static func checkTrialOrIntroductoryPriceEligibility(
        for products: [String],
        completion: @escaping([String: Any]) -> Void) {
            Self.sharedInstance.checkTrialOrIntroDiscountEligibility(productIdentifiers: products) { eligibilityByProductId in
                completion(eligibilityByProductId.mapValues { [
                    "status": $0.status.rawValue,
                    "description": $0.description
                ] as [String: Any]
                })
            }
        }

    @objc static func getProductInfo(_ productIds: [String], completionBlock: @escaping([[String: Any]]) -> Void) {
        Self.sharedInstance.getProducts(productIds) { products in
            let productDictionaries = products
                .map { $0.rc_dictionary }
            completionBlock(productDictionaries)
        }
    }

    @objc(promotionalOfferForProductIdentifier:discount:completionBlock:)
    static func promotionalOffer(for productIdentifier: String,
                                 discountIdentifier: String?,
                                 completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        guard #available(iOS 12.2, macOS 10.14.4, tvOS 12.2, *) else {
            completion(
                nil,
                Self.createErrorContainer(error: ErrorCode.unsupportedError)
            )
            return
        }

        product(with: productIdentifier) { storeProduct in
            guard let storeProduct = storeProduct else {
                completion(nil, productNotFoundError(description: "Couldn't find product", userCancelled: false))
                return
            }

            guard let discountToUse = self.discount(with: discountIdentifier, for: storeProduct) else {
                completion(nil, productNotFoundError(description: "Couldn't find discount", userCancelled: false))
                return
            }

            let promotionalOfferCompletion: (PromotionalOffer?, Error?) -> Void = { promotionalOffer, error in
                guard let promotionalOffer = promotionalOffer else {
                    completion(
                        nil,
                        ErrorContainer(error: error ?? ErrorCode.unknownError as NSError,
                                       extraPayload: [:])
                    )
                    return
                }
                promoOffersByTimestamp["\(promotionalOffer.signedData.timestamp)"] = promotionalOffer
                completion(promotionalOffer.rc_dictionary, nil)
            }

            Self.sharedInstance.getPromotionalOffer(forProductDiscount: discountToUse,
                                                 product: storeProduct,
                                                 completion: promotionalOfferCompletion)
        }
    }

}

// MARK: StoreKit 2 Observer Mode
@objc public extension CommonFunctionality {

    @available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, *)
    @objc(recordPurchaseForProductID:completion:)
    static func recordPurchase(productID: String, completion: (([String: Any]?, ErrorContainer?) -> Void)?) {
        _ = Task<Void, Never> {
            let result = await StoreKit.Transaction.latest(for: productID)
            if let result = result {
                do {
                    let transaction = try await Self.sharedInstance.recordPurchase(.success(result))
                    completion?(transaction?.dictionary, nil)
                } catch {
                    completion?(nil, ErrorContainer(error: error, extraPayload: [:]))
                }
            } else {
                completion?(nil, transactionNotFoundError(
                    description: "Couldn't find transaction for product ID '\(productID)'.",
                    userCancelled: false
                ))
            }
        }
    }

}

// MARK: Subscriber attributes
@objc public extension CommonFunctionality {

    @objc static func setAttributes(_ attributes: [String: Any]) {
        Self.sharedInstance.attribution.setAttributes(attributes.mapValues { $0 as? String ?? "" })
    }

    /// Experimental. The current user's subscriber attributes, sorted by key, each a dictionary of `key`,
    /// `value` and `lastUpdatedDate` (ISO 8601). Deleted attributes aren't included.
    ///
    /// Usually only attributes set on this device. For a user logged in through IAM, all readable attributes on
    /// their customer profile.
    @objc static func getAttributesForCurrentUser() -> [[String: Any]] {
        return Self.sharedInstance.attribution.attributesForCurrentUser
            .sorted { $0.key < $1.key }
            .map(\.rc_dictionary)
    }

    @objc static func setEmail(_ email: String?) {
        Self.sharedInstance.attribution.setEmail(email)
    }

    @objc static func setPhoneNumber(_ phoneNumber: String?) {
        Self.sharedInstance.attribution.setPhoneNumber(phoneNumber)
    }

    @objc static func setDisplayName(_ displayName: String?) {
        Self.sharedInstance.attribution.setDisplayName(displayName)
    }

    @objc static func setPushToken(_ pushToken: String?) {
         Self.sharedInstance.attribution.setPushTokenString(pushToken)
    }

}

// MARK: Attribution IDs
@objc public extension CommonFunctionality {

    @objc static func collectDeviceIdentifiers() {
        Self.sharedInstance.attribution.collectDeviceIdentifiers()
    }
    @objc static func setAdjustID(_ adjustID: String?) {
        Self.sharedInstance.attribution.setAdjustID(adjustID)
    }
    @objc static func setCleverTapID(_ cleverTapID: String?) {
        Self.sharedInstance.attribution.setCleverTapID(cleverTapID)
    }
    @objc static func setAppsflyerID(_ appsflyerID: String?) {
        Self.sharedInstance.attribution.setAppsflyerID(appsflyerID)
    }
    @objc static func setFBAnonymousID(_ fbAnonymousID: String?) {
        Self.sharedInstance.attribution.setFBAnonymousID(fbAnonymousID)
    }
    @objc static func setMparticleID(_ mParticleID: String?) {
        Self.sharedInstance.attribution.setMparticleID(mParticleID)
    }
    @objc static func setMixpanelDistinctID(_ mixpanelDistinctID: String?) {
        Self.sharedInstance.attribution.setMixpanelDistinctID(mixpanelDistinctID)
    }
    @objc static func setFirebaseAppInstanceID(_ firebaseAppInstanceID: String?) {
        Self.sharedInstance.attribution.setFirebaseAppInstanceID(firebaseAppInstanceID)
    }
    @objc static func setTenjinAnalyticsInstallationID(_ tenjinAnalyticsInstallationID: String?) {
        Self.sharedInstance.attribution.setTenjinAnalyticsInstallationID(tenjinAnalyticsInstallationID)
    }
    @objc static func setKochavaDeviceID(_ kochavaDeviceID: String?) {
        Self.sharedInstance.attribution.setKochavaDeviceID(kochavaDeviceID)
    }
    @objc static func setOnesignalID(_ onesignalID: String?) {
        Self.sharedInstance.attribution.setOnesignalID(onesignalID)
    }
    @objc static func setOnesignalUserID(_ onesignalUserID: String?) {
        Self.sharedInstance.attribution.setOnesignalUserID(onesignalUserID)
    }
    @objc static func setAirshipChannelID(_ airshipChannelID: String?) {
        Self.sharedInstance.attribution.setAirshipChannelID(airshipChannelID)
    }
    @objc static func setPostHogUserID(_ postHogUserId: String?) {
        Self.sharedInstance.attribution.setPostHogUserID(postHogUserId)
    }
    @objc static func setAirbridgeDeviceID(_ airbridgeDeviceID: String?) {
        Self.sharedInstance.attribution.setAirbridgeDeviceID(airbridgeDeviceID)
    }
    @objc static func setSingularDeviceID(_ singularDeviceID: String?) {
        Self.sharedInstance.attribution.setSingularDeviceID(singularDeviceID)
    }

}

// MARK: Campaign parameters
@objc public extension CommonFunctionality {

    @objc static func setMediaSource(_ mediaSource: String?) {
        Self.sharedInstance.attribution.setMediaSource(mediaSource)
    }
    @objc static func setCampaign(_ campaign: String?) {
        Self.sharedInstance.attribution.setCampaign(campaign)
    }
    @objc static func setAdGroup(_ adGroup: String?) {
        Self.sharedInstance.attribution.setAdGroup(adGroup)
    }
    @objc static func setAd(_ ad: String?) {
        Self.sharedInstance.attribution.setAd(ad)
    }
    @objc static func setKeyword(_ keyword: String?) {
        Self.sharedInstance.attribution.setKeyword(keyword)
    }
    @objc static func setCreative(_ creative: String?) {
        Self.sharedInstance.attribution.setCreative(creative)
    }
    @objc static func setAppsFlyerConversionData(_ data: [AnyHashable: Any]?) {
        Self.sharedInstance.attribution.setAppsFlyerConversionData(data)
    }

}

// MARK: - Ad Tracking
private extension CommonFunctionality {

    /// Resolves the optional `captureMethod` key that the official RevenueCat hybrid AdMob adapters put
    /// in the ad data they bridge. Missing or unrecognized values fall back to `.manual`.
    static func adCaptureMethod(from data: [String: Any]?) -> AdEventCaptureMethod {
        guard let rawValue = data?["captureMethod"] as? String else { return .manual }
        guard let captureMethod = AdEventCaptureMethod(rawValue: rawValue) else {
            NSLog("[PurchasesHybridCommon] Unrecognized captureMethod '\(rawValue)', falling back to manual")
            return .manual
        }
        return captureMethod
    }

}

@objc public extension CommonFunctionality {

    /// Whether the configured SDK instance records new events reported through RevenueCat's ad tracking APIs.
    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static var adTrackingEnabled: Bool {
        get { Purchases.shared.adTracker.isEnabled }
        set { Purchases.shared.adTracker.isEnabled = newValue }
    }

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static func trackAdDisplayed(_ adData: [String: Any]) {
        guard let mediatorNameString = adData["mediatorName"] as? String,
              let adFormatString = adData["adFormat"] as? String,
              let adUnitId = adData["adUnitId"] as? String,
              let impressionId = adData["impressionId"] as? String else {
            NSLog("[PurchasesHybridCommon] trackAdDisplayed: Missing required parameters - mediatorName, adFormat, adUnitId, or impressionId")
            return
        }

        let networkName = adData["networkName"] as? String
        let placement = adData["placement"] as? String
        let mediatorName = MediatorName(rawValue: mediatorNameString)
        let adFormat = AdFormat(rawValue: adFormatString)
        let adDisplayed = AdDisplayed(
            networkName: networkName,
            mediatorName: mediatorName,
            adFormat: adFormat,
            placement: placement,
            adUnitId: adUnitId,
            impressionId: impressionId
        )

        Purchases.shared.adTracker.trackAdDisplayed(adDisplayed, captureMethod: Self.adCaptureMethod(from: adData))
    }

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static func trackAdOpened(_ adData: [String: Any]) {
        guard let mediatorNameString = adData["mediatorName"] as? String,
              let adFormatString = adData["adFormat"] as? String,
              let adUnitId = adData["adUnitId"] as? String,
              let impressionId = adData["impressionId"] as? String else {
            NSLog("[PurchasesHybridCommon] trackAdOpened: Missing required parameters - mediatorName, adFormat, adUnitId, or impressionId")
            return
        }

        let networkName = adData["networkName"] as? String
        let placement = adData["placement"] as? String
        let mediatorName = MediatorName(rawValue: mediatorNameString)
        let adFormat = AdFormat(rawValue: adFormatString)
        let adOpened = AdOpened(
            networkName: networkName,
            mediatorName: mediatorName,
            adFormat: adFormat,
            placement: placement,
            adUnitId: adUnitId,
            impressionId: impressionId
        )

        Purchases.shared.adTracker.trackAdOpened(adOpened, captureMethod: Self.adCaptureMethod(from: adData))
    }

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static func trackAdRevenue(_ adData: [String: Any]) {
        guard let mediatorNameString = adData["mediatorName"] as? String,
              let adFormatString = adData["adFormat"] as? String,
              let adUnitId = adData["adUnitId"] as? String,
              let impressionId = adData["impressionId"] as? String,
              let revenueMicros = adData["revenueMicros"] as? Int,
              let currency = adData["currency"] as? String,
              let precisionString = adData["precision"] as? String else {
            NSLog("[PurchasesHybridCommon] trackAdRevenue: Missing required parameters - mediatorName, adFormat, adUnitId, impressionId, revenueMicros, currency, or precision")
            return
        }

        let networkName = adData["networkName"] as? String
        let placement = adData["placement"] as? String
        let mediatorName = MediatorName(rawValue: mediatorNameString)
        let adFormat = AdFormat(rawValue: adFormatString)
        let precision = AdRevenue.Precision(rawValue: precisionString)
        let adRevenue = AdRevenue(
            networkName: networkName,
            mediatorName: mediatorName,
            adFormat: adFormat,
            placement: placement,
            adUnitId: adUnitId,
            impressionId: impressionId,
            revenueMicros: revenueMicros,
            currency: currency,
            precision: precision
        )

        Purchases.shared.adTracker.trackAdRevenue(adRevenue, captureMethod: Self.adCaptureMethod(from: adData))
    }

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static func trackAdLoaded(_ adData: [String: Any]) {
        guard let mediatorNameString = adData["mediatorName"] as? String,
              let adFormatString = adData["adFormat"] as? String,
              let adUnitId = adData["adUnitId"] as? String,
              let impressionId = adData["impressionId"] as? String else {
            NSLog("[PurchasesHybridCommon] trackAdLoaded: Missing required parameters - mediatorName, adFormat, adUnitId, or impressionId")
            return
        }

        let networkName = adData["networkName"] as? String
        let placement = adData["placement"] as? String
        let mediatorName = MediatorName(rawValue: mediatorNameString)
        let adFormat = AdFormat(rawValue: adFormatString)
        let adLoaded = AdLoaded(
            networkName: networkName,
            mediatorName: mediatorName,
            adFormat: adFormat,
            placement: placement,
            adUnitId: adUnitId,
            impressionId: impressionId
        )

        Purchases.shared.adTracker.trackAdLoaded(adLoaded, captureMethod: Self.adCaptureMethod(from: adData))
    }

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static func trackAdFailedToLoad(_ adData: [String: Any]) {
        guard let mediatorNameString = adData["mediatorName"] as? String,
              let adFormatString = adData["adFormat"] as? String,
              let adUnitId = adData["adUnitId"] as? String else {
            NSLog("[PurchasesHybridCommon] trackAdFailedToLoad: Missing required parameters - mediatorName, adFormat, or adUnitId")
            return
        }

        let placement = adData["placement"] as? String
        let mediatorErrorCode = (adData["mediatorErrorCode"] as? NSNumber)?.intValue
        let mediatorName = MediatorName(rawValue: mediatorNameString)
        let adFormat = AdFormat(rawValue: adFormatString)
        let adFailedToLoad = AdFailedToLoad(
            mediatorName: mediatorName,
            adFormat: adFormat,
            placement: placement,
            adUnitId: adUnitId,
            mediatorErrorCode: mediatorErrorCode
        )

        Purchases.shared.adTracker.trackAdFailedToLoad(adFailedToLoad, captureMethod: Self.adCaptureMethod(from: adData))
    }

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static func trackAdRewardEarnedUnverified(_ adData: [String: Any]) {
        guard let rewardEarned = Self.adRewardEarnedUnverified(from: adData) else {
            NSLog("[PurchasesHybridCommon] trackAdRewardEarnedUnverified: Missing required parameters - mediatorName, adFormat, adUnitId, or impressionId")
            return
        }

        Purchases.shared.adTracker.trackAdRewardEarnedUnverified(rewardEarned, captureMethod: Self.adCaptureMethod(from: adData))
    }

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @nonobjc internal static func adRewardEarnedUnverified(
        from adData: [String: Any]
    ) -> AdRewardEarnedUnverified? {
        guard let mediatorNameString = adData["mediatorName"] as? String,
              let adFormatString = adData["adFormat"] as? String,
              let adUnitId = adData["adUnitId"] as? String,
              let impressionId = adData["impressionId"] as? String else {
            return nil
        }
        let rewardVerificationEnabled: Bool
        if let number = adData["rewardVerificationEnabled"] as? NSNumber,
           CFGetTypeID(number) == CFBooleanGetTypeID() {
            rewardVerificationEnabled = number.boolValue
        } else {
            rewardVerificationEnabled = false
        }

        return AdRewardEarnedUnverified(
            networkName: adData["networkName"] as? String,
            mediatorName: MediatorName(rawValue: mediatorNameString),
            adFormat: AdFormat(rawValue: adFormatString),
            placement: adData["placement"] as? String,
            adUnitId: adUnitId,
            impressionId: impressionId,
            rewardVerificationEnabled: rewardVerificationEnabled
        )
    }

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static func trackRewardedAdPromptShown(_ adData: [String: Any]) {
        guard let mediatorNameString = adData["mediatorName"] as? String,
              let adUnitId = adData["adUnitId"] as? String else {
            NSLog("[PurchasesHybridCommon] trackRewardedAdPromptShown: Missing required parameters - mediatorName or adUnitId")
            return
        }

        let promptShown = AdRewardPromptShown(
            mediatorName: MediatorName(rawValue: mediatorNameString),
            placement: adData["placement"] as? String,
            adUnitId: adUnitId
        )

        Purchases.shared.adTracker.trackRewardedAdPromptShown(promptShown)
    }

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static func trackRewardedAdPromptAccepted(_ adData: [String: Any]) {
        guard let mediatorNameString = adData["mediatorName"] as? String,
              let adUnitId = adData["adUnitId"] as? String else {
            NSLog("[PurchasesHybridCommon] trackRewardedAdPromptAccepted: Missing required parameters - mediatorName or adUnitId")
            return
        }

        let promptAccepted = AdRewardPromptAccepted(
            mediatorName: MediatorName(rawValue: mediatorNameString),
            placement: adData["placement"] as? String,
            adUnitId: adUnitId
        )

        Purchases.shared.adTracker.trackRewardedAdPromptAccepted(promptAccepted)
    }

}

// MARK: - Custom Paywall Tracking
@objc public extension CommonFunctionality {

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @objc static func trackCustomPaywallImpression(_ data: [String: Any]) {
        let paywallId = data["paywallId"] as? String
        let offeringId = data["offeringId"] as? String
        let presentedOfferingContext = Self.toPresentedOfferingContext(
            presentedOfferingContext: data["presentedOfferingContext"] as? [String: Any]
        )
        let params = CustomPaywallImpressionParams(
            paywallId: paywallId,
            offeringId: offeringId,
            presentedOfferingContext: presentedOfferingContext
        )
        Purchases.shared.trackCustomPaywallImpression(params)
    }

}

// MARK: - Win-Back Offers
@objc public extension CommonFunctionality {

    /// Fetches and caches the eligible win-back offers for a given product identifier.
    ///
    /// - Parameters:
    ///   - productIdentifier: The identifier of the product to fetch win-back offers for.
    ///   - completion: A closure that receives an array of win-back offer dictionaries or an error container if something went wrong.
    @objc(eligibleWinBackOffersForProductIdentifier:completionBlock:)
    static func eligibleWinBackOffers(
        for productIdentifier: String,
        completion: @escaping ([[String: Any]]?, ErrorContainer?) -> Void
    ) {
        guard #available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) else {
            completion(
                nil,
                Self.createErrorContainer(error: ErrorCode.unsupportedError)
            )
            return
        }

        // Fetch the product
        product(with: productIdentifier) { storeProduct in
            guard let storeProduct = storeProduct else {
                completion(nil, productNotFoundError(description: "Couldn't find product", userCancelled: false))
                return
            }

            // Fetch the eligible win-back offers for the product
            Self.sharedInstance.eligibleWinBackOffers(forProduct: storeProduct) { eligibleWinBackOffers, error in
                if let error = error {
                    completion(
                        nil,
                        Self.createErrorContainer(error: error)
                    )
                    return
                }

                guard let eligibleWinBackOffers = eligibleWinBackOffers else {
                    completion(
                        [],
                        nil
                    )
                    return
                }

                // Cache the win-back offers
                for winBackOffer in eligibleWinBackOffers {
                    if let winBackOfferIdentifier = winBackOffer.discount.offerIdentifier {
                        self.winBackOffersByID[winBackOfferIdentifier] = winBackOffer
                    }
                }

                // Return the win-back offers
                let winBackDictionaries: [[String: Any]] = eligibleWinBackOffers.map { winBackOffer in
                    winBackOffer.rc_dictionary  // Returns the discount dictionary
                }

                completion(winBackDictionaries, nil)
            }
        }
    }

    @objc(purchaseProduct:winBackOfferID:completionBlock:)
    static func purchase(product productIdentifier: String,
                         winBackOfferID: String,
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.purchase(product: productIdentifier,
                      winBackOfferID: winBackOfferID,
                      configure: nil,
                      completion: completion)
    }

    #if os(iOS) && compiler(>=5.9)
    /// The scene anchors confirmation of the win-back purchase in the presenting window.
    @available(iOS 18.0, *)
    @objc(purchaseProduct:winBackOfferID:confirmInScene:completionBlock:)
    static func purchase(product productIdentifier: String,
                         winBackOfferID: String,
                         confirmInScene: UIWindowScene,
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.purchase(product: productIdentifier,
                      winBackOfferID: winBackOfferID,
                      configure: { _ = $0.with(confirmInScene: confirmInScene) },
                      completion: completion)
    }
    #endif

    @nonobjc private static func purchase(
        product productIdentifier: String,
        winBackOfferID: String,
        configure: ((PurchaseParams.Builder) -> Void)?,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        let hybridCompletion = Self.createPurchaseCompletionBlock(completion: completion)

        self.product(with: productIdentifier) { storeProduct in
            guard let storeProduct = storeProduct else {
                completion(nil, productNotFoundError(description: "Couldn't find product.", userCancelled: false))
                return
            }

            if #available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
                guard let winBackOffer: WinBackOffer = self.winBackOffersByID[winBackOfferID] else {
                    completion(
                        nil,
                        productNotFoundError(description: "Couldn't find win-back offer.", userCancelled: false)
                    )
                    return
                }

                let builder = PurchaseParams.Builder(product: storeProduct)
                    .with(winBackOffer: winBackOffer)
                configure?(builder)

                Self.sharedInstance.purchase(builder.build(), completion: hybridCompletion)
                return
            }

            Self.sharedInstance.purchase(product: storeProduct, completion: hybridCompletion)
        }
    }

    @objc(purchasePackage:presentedOfferingContext:winBackOfferID:completionBlock:)
    static func purchase(package packageIdentifier: String,
                         presentedOfferingContext: [String: Any],
                         winBackOfferID: String,
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.purchase(package: packageIdentifier,
                      presentedOfferingContext: presentedOfferingContext,
                      winBackOfferID: winBackOfferID,
                      configure: nil,
                      completion: completion)
    }

    #if os(iOS) && compiler(>=5.9)
    /// The scene anchors confirmation of the win-back purchase in the presenting window.
    @available(iOS 18.0, *)
    @objc(purchasePackage:presentedOfferingContext:winBackOfferID:confirmInScene:completionBlock:)
    static func purchase(package packageIdentifier: String,
                         presentedOfferingContext: [String: Any],
                         winBackOfferID: String,
                         confirmInScene: UIWindowScene,
                         completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        Self.purchase(package: packageIdentifier,
                      presentedOfferingContext: presentedOfferingContext,
                      winBackOfferID: winBackOfferID,
                      configure: { _ = $0.with(confirmInScene: confirmInScene) },
                      completion: completion)
    }
    #endif

    @nonobjc private static func purchase(
        package packageIdentifier: String,
        presentedOfferingContext: [String: Any],
        winBackOfferID: String,
        configure: ((PurchaseParams.Builder) -> Void)?,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        let hybridCompletion = Self.createPurchaseCompletionBlock(completion: completion)

        Self.package(
            withIdentifier: packageIdentifier,
            presentedOfferingContext: Self.toPresentedOfferingContext(presentedOfferingContext: presentedOfferingContext)
        ) { result in
            let package: Package
            switch result {
            case let .failure(error):
                completion(nil, ErrorContainer(error: error, extraPayload: [:]))
                return
            case .success(nil):
                let error = productNotFoundError(description: "Couldn't find package", userCancelled: false)
                completion(nil, error)
                return
            case let .success(foundPackage?):
                package = foundPackage
            }

            if #available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
                guard let winBackOffer: WinBackOffer = self.winBackOffersByID[winBackOfferID] else {
                    completion(
                        nil,
                        productNotFoundError(description: "Couldn't find win-back offer.", userCancelled: false)
                    )
                    return
                }

                let builder = PurchaseParams.Builder(package: package)
                    .with(winBackOffer: winBackOffer)
                configure?(builder)

                Self.sharedInstance.purchase(builder.build(), completion: hybridCompletion)
                return
            }

            Self.sharedInstance.purchase(package: package, completion: hybridCompletion)
        }
    }
}

// MARK: - Redemption links
@objc public extension CommonFunctionality {

    @objc static func parseAsWebPurchaseRedemption(urlString: String) -> WebPurchaseRedemption? {
        guard let url = URL(string: urlString) else {
            return nil
        }
        return url.asWebPurchaseRedemption
    }

    @objc(isWebPurchaseRedemptionURL:)
    static func isWebPurchaseRedemptionURL(urlString: String) -> Bool {
        guard let url = URL(string: urlString) else { return false }

        return url.asWebPurchaseRedemption != nil
    }

    @objc static func redeemWebPurchase(urlString: String,
                                        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void) {
        guard let url = URL(string: urlString), let webPurchaseRedemption = url.asWebPurchaseRedemption else {
            completion(nil, Self.createErrorContainer(error: ErrorCode.unsupportedError))
            return
        }

        _ = Task<Void, Never> {
            let result = await Self.sharedInstance.redeemWebPurchase(webPurchaseRedemption)
            var resultMap: [String: Any] = ["result": result.resultName]
            switch (result) {
            case let .success(customerInfo):
                resultMap["customerInfo"] = customerInfo.dictionary
            case let .error(error):
                resultMap["error"] = Self.createErrorContainer(error: error).info
            case let .expired(obfuscatedEmail):
                resultMap["obfuscatedEmail"] = obfuscatedEmail
            case .purchaseBelongsToOtherUser, .invalidToken:
                // Do nothing
                break
            }
            completion(resultMap, nil)
        }
    }

}

private extension WebPurchaseRedemptionResult {

    var resultName: String {
        switch self {
        case .success: return "SUCCESS"
        case .error: return "ERROR"
        case .purchaseBelongsToOtherUser: return "PURCHASE_BELONGS_TO_OTHER_USER"
        case .invalidToken: return "INVALID_TOKEN"
        case .expired: return "EXPIRED"
        }
    }
}

// MARK: - Virtual Currencies
@objc public extension CommonFunctionality {

    @objc static func getVirtualCurrencies(
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        Self.sharedInstance.getVirtualCurrencies { virtualCurrencies, error in
            if let error = error {
                completion(nil, Self.createErrorContainer(error: error))
            } else if let virtualCurrencies = virtualCurrencies {
                completion(virtualCurrencies.rc_dictionary, nil)
            } else {
                completion(
                    nil,
                    ErrorContainer(error: ErrorCode.unknownError as NSError, extraPayload: [:])
                )
            }
        }
    }

    @objc static func getCachedVirtualCurrencies() -> [String: Any]? {
        return Self.sharedInstance.cachedVirtualCurrencies?.rc_dictionary
    }

    @objc static func invalidateVirtualCurrenciesCache() {
        Self.sharedInstance.invalidateVirtualCurrenciesCache()
    }

    /// Experimental. Spends virtual currencies for the current user. Requires configuring with `iamEnabled`.
    ///
    /// - Parameters:
    ///   - amounts: Whole-number amounts keyed by currency code. Non-positive amounts are ignored; if none are
    ///   left, nothing is spent and the completion receives the current balances.
    ///   - reference: An optional app-specific reference for this transaction.
    ///   - completion: Receives the user's virtual currencies after the spend.
    @objc(spendVirtualCurrenciesWithAmounts:reference:completion:)
    static func spendVirtualCurrencies(
        amounts: [String: Any],
        reference: String?,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        guard let spendAmounts = Self.spendAmounts(from: amounts) else {
            completion(nil, Self.purchaseInvalidError("Virtual currency amounts must be whole numbers."))
            return
        }

        Self.sharedInstance.spendVirtualCurrencies(amounts: spendAmounts,
                                                   reference: reference) { virtualCurrencies, error in
            if let error = error {
                completion(nil, Self.createErrorContainer(error: error))
            } else if let virtualCurrencies = virtualCurrencies {
                completion(virtualCurrencies.rc_dictionary, nil)
            } else {
                completion(nil, ErrorContainer(error: ErrorCode.unknownError as NSError, extraPayload: [:]))
            }
        }
    }

    @objc static func overridePreferredLocale(_ locale: String?) {
        Purchases.shared.overridePreferredUILocale(locale)
    }
}

internal extension CommonFunctionality {

    static func customerInfoCompletionBlock(from block: @escaping ([String: Any]?, ErrorContainer?) -> Void)
    -> ((CustomerInfo?, Error?) -> Void) {
        return { customerInfo, error in
            if let error = error {
                let errorContainer = ErrorContainer(error: error, extraPayload: [:])
                block(nil, errorContainer)
            } else if let customerInfo = customerInfo {
                block(customerInfo.dictionary, nil)
            } else {
                block(nil, ErrorContainer(error: ErrorCode.unknownError as NSError, extraPayload: [:]))
            }
        }

    }

    static func product(with identifier: String, completion: @escaping (StoreProduct?) -> Void) {
        Self.sharedInstance.getProducts([identifier]) { products in
            completion(products.first { $0.id == identifier })
        }
    }

    static func productNotFoundError(description: String, userCancelled: Bool?) -> ErrorContainer {
        let error = NSError(domain: ErrorCode.errorDomain,
                            code: ErrorCode.productNotAvailableForPurchaseError.rawValue,
                            userInfo: [NSLocalizedDescriptionKey: description])
        return Self.createErrorContainer(error: error, userCancelled: userCancelled)
    }

    static func purchaseInvalidError(_ description: String) -> ErrorContainer {
        let error = NSError(domain: ErrorCode.errorDomain,
                            code: ErrorCode.purchaseInvalidError.rawValue,
                            userInfo: [NSLocalizedDescriptionKey: description])
        return Self.createErrorContainer(error: error)
    }

    static func toPresentedOfferingContext(presentedOfferingContext: [String: Any?]?) -> PresentedOfferingContext? {
        guard let presentedOfferingContext, let offeringIdentifier = presentedOfferingContext["offeringIdentifier"] as? String else {
            return nil
        }

        let placementIdentifier = presentedOfferingContext["placementIdentifier"] as? String

        let targetingContext: PresentedOfferingContext.TargetingContext?

        if let dict = presentedOfferingContext["targetingContext"] as? [String: Any?],
            let revision = dict["revision"] as? Int,
            let ruleId = dict["ruleId"] as? String {
            targetingContext = .init(revision: revision, ruleId: ruleId)
        } else {
            targetingContext = nil
        }

        return PresentedOfferingContext(
            offeringIdentifier: offeringIdentifier,
            placementIdentifier: placementIdentifier,
            targetingContext: targetingContext
        )
    }

    static func package(withIdentifier packageIdentifier: String,
                        presentedOfferingContext: PresentedOfferingContext?,
                        completion: @escaping(Result<Package?, PublicError>) -> Void) {
        guard let presentedOfferingContext else {
            return completion(.success(nil))
        }

        Self.sharedInstance.getOfferings { offerings, error in
            if let error {
                return completion(.failure(error))
            }

            let offering = offerings?.offering(identifier: presentedOfferingContext.offeringIdentifier)
            let foundPackage = offering?.package(identifier: packageIdentifier)

            let package = foundPackage.flatMap { pkg in
                Package(
                    identifier: pkg.identifier,
                    packageType: pkg.packageType,
                    storeProduct: pkg.storeProduct,
                    presentedOfferingContext: presentedOfferingContext,
                    webCheckoutUrl: pkg.webCheckoutUrl
                )
            }

            completion(.success(package))
        }
    }

    @available(iOS 12.2, macOS 10.14.4, tvOS 12.2, *)
    static func discount(with identifier: String?, for product: StoreProduct) -> StoreProductDiscount? {
        if identifier == nil {
            return product.discounts.first
        } else {
            return product.discounts.first { $0.offerIdentifier == identifier }
        }
    }

    static func transactionNotFoundError(description: String, userCancelled: Bool?) -> ErrorContainer {
        let error = NSError(domain: ErrorCode.errorDomain,
                            code: ErrorCode.unknownError.rawValue,
                            userInfo: [NSLocalizedDescriptionKey: description])
        return Self.createErrorContainer(error: error, userCancelled: userCancelled)
    }

    static func processRefundRequestResultWithCompletion(
        refundRequestResult: Result<RefundRequestStatus, PublicError>,
        completion: @escaping (ErrorContainer?) -> Void
    ) {
        switch refundRequestResult {
        case let .success(refundRequestStatus):
            switch refundRequestStatus {
            case .success:
                completion(nil)
            case .userCancelled:
                completion(Self.refundRequestError(description: "User cancelled refund request.", userCancelled: true))
            case .error:
                completion(Self.refundRequestError(description: "Error during refund request."))
            }
        case let .failure(error):
            completion(ErrorContainer(error: error, extraPayload: [:]))
        }
    }

    static func refundRequestError(description: String, userCancelled: Bool? = nil) -> ErrorContainer {
        let error = NSError(domain: ErrorCode.errorDomain,
                            code: ErrorCode.beginRefundRequestError.rawValue,
                            userInfo: [NSLocalizedDescriptionKey: description])
        return Self.createErrorContainer(error: error, userCancelled: userCancelled)
    }

    static func createErrorContainer(error: Error, userCancelled: Bool? = nil) -> ErrorContainer {
        var extraPayload: [String: Any] = [:]
        if let userCancelled = userCancelled {
            extraPayload["userCancelled"] = userCancelled
        }

        return ErrorContainer(error: error, extraPayload: extraPayload)
    }

}

// MARK: - Encoding

@objc public extension CommonFunctionality {

    // Note: see https://github.com/RevenueCat/purchases-hybrid-common/pull/485
    // `CustomerInfo.dictionary` can't be made an `@objc public` method while supporting iOS < 13.0
    @objc(encodeCustomerInfo:)
    static func encode(customerInfo: CustomerInfo) -> [String: Any] {
        return customerInfo.dictionary
    }

}

// MARK: Configured ad rewards

@objc public extension CommonFunctionality {

    /// Returns configured rewards for an exact, case-sensitive ad unit ID.
    /// A nil result means configuration is unavailable or malformed, or the ad unit ID is empty.
    /// A dictionary with a null reward and empty moreRewards means configuration resolved successfully with no reward.
    /// The native SDK uses cached configuration or fetches it on demand.
    /// On supported OS versions, reports a configuration error if Purchases has not been configured.
    /// The completion is called on the main thread.
    @objc(getAdRewardsWithAdUnitId:completion:)
    static func getAdRewards(
        adUnitId: String,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        guard #available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *) else {
            NSLog("[PurchasesHybridCommon] getAdRewards: Configured ad rewards require " +
                  "iOS 15.0, tvOS 15.0, macOS 12.0, or watchOS 8.0 or newer")
            DispatchQueue.main.async {
                completion(nil, nil)
            }
            return
        }
        Self.fetchAdRewards(adUnitId: adUnitId, completion: completion) { adUnitId in
            // The SDK can call a log handler while holding its singleton lock.
            guard Purchases.isConfigured else {
                throw NSError(
                    domain: ErrorCode.errorDomain,
                    code: ErrorCode.configurationError.rawValue,
                    userInfo: [NSLocalizedDescriptionKey: "Configure Purchases before calling getAdRewards."]
                )
            }
            return await Purchases.shared.adRewards(forAdUnitId: adUnitId)
        }
    }

}

internal extension CommonFunctionality {

    @available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)
    @nonobjc static func fetchAdRewards(
        adUnitId: String,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void,
        fetch: @escaping (String) async throws -> ConfiguredAdRewards?
    ) {
        _ = Task<Void, Never> {
            do {
                let rewards = try await fetch(adUnitId)
                await MainActor.run {
                    completion(rewards?.rc_dictionary, nil)
                }
            } catch {
                await MainActor.run {
                    completion(nil, Self.createErrorContainer(error: error))
                }
            }
        }
    }

}

// MARK: Reward verification

@objc public extension CommonFunctionality {

    @objc(generateRewardVerificationTokenWithImpressionId:)
    static func generateRewardVerificationToken(impressionId: String) -> [String: Any]? {
        guard #available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *) else {
            NSLog("[PurchasesHybridCommon] generateRewardVerificationToken: Reward verification requires " +
                  "iOS 15.0 or newer")
            return nil
        }
        return Purchases.shared.generateRewardVerificationToken(impressionId: impressionId).rc_dictionary
    }

    @objc(pollRewardVerificationWithClientTransactionId:completion:)
    static func pollRewardVerificationForObjC(
        clientTransactionId: String,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        pollRewardVerification(clientTransactionId: clientTransactionId, trackingMetadata: nil, completion: completion)
    }

    @objc(pollRewardVerificationWithClientTransactionId:trackingMetadata:completion:)
    static func pollRewardVerification(
        clientTransactionId: String,
        trackingMetadata: [String: Any]? = nil,
        completion: @escaping ([String: Any]?, ErrorContainer?) -> Void
    ) {
        guard #available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *) else {
            completion(nil, Self.createErrorContainer(error: ErrorCode.unsupportedError))
            return
        }
        let metadata = trackingMetadata.flatMap { data -> RewardedAdTrackingMetadata? in
            guard let mediatorNameString = data["mediatorName"] as? String,
                  let adFormatString = data["adFormat"] as? String,
                  let adUnitId = data["adUnitId"] as? String,
                  let impressionId = data["impressionId"] as? String else {
                NSLog("[PurchasesHybridCommon] pollRewardVerification: Missing required trackingMetadata " +
                      "parameters - mediatorName, adFormat, adUnitId, or impressionId")
                return nil
            }

            return RewardedAdTrackingMetadata(
                networkName: data["networkName"] as? String,
                mediatorName: MediatorName(rawValue: mediatorNameString),
                adFormat: AdFormat(rawValue: adFormatString),
                placement: data["placement"] as? String,
                adUnitId: adUnitId,
                impressionId: impressionId
            )
        }

        _ = Task<Void, Never> {
            let result = await Purchases.shared.pollRewardVerification(
                clientTransactionID: clientTransactionId,
                trackingMetadata: metadata,
                captureMethod: Self.adCaptureMethod(from: trackingMetadata)
            )
            completion(result.rc_dictionary, nil)
        }
    }

}

// MARK: - TrackedEventListener

private class TrackedEventListener: EventsListener {

    private let callback: ([String: Any]) -> Void

    init(callback: @escaping ([String: Any]) -> Void) {
        self.callback = callback
    }

    func onEventTracked(_ event: [String: Any]) {
        DispatchQueue.main.async { [callback] in
            callback(event)
        }
    }

}

// MARK: - Virtual currency amounts

private extension CommonFunctionality {

    /// Hybrid number types vary (e.g. React Native sends doubles), so accept any whole number. Booleans aren't
    /// amounts, even though they bridge to `NSNumber`.
    static func spendAmounts(from amounts: [String: Any]) -> [String: Int]? {
        var result: [String: Int] = [:]
        for (code, amount) in amounts {
            guard let number = amount as? NSNumber,
                  CFGetTypeID(number) != CFBooleanGetTypeID(),
                  let value = Int(exactly: number.doubleValue) else {
                return nil
            }
            result[code] = value
        }
        return result
    }

}
