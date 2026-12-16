//
//  RCCommonFunctionalityAPITest.m
//  RCCommonFunctionalityAPITest
//
//  Created by Andrés Boedo on 4/13/22.
//  Copyright © 2022 RevenueCat. All rights reserved.
//

#import <Foundation/Foundation.h>
@import PurchasesHybridCommon;
@import PurchasesHybridCommonUI;
@import RevenueCat;

NS_ASSUME_NONNULL_BEGIN
@interface RCCommonFunctionalityAPITest: NSObject
@end

@implementation RCCommonFunctionalityAPITest
#if TARGET_OS_IOS
- (void)testPurchaseAPIWithScene:(UIWindowScene *)scene API_AVAILABLE(ios(17.0)) {
    void (^completion)(NSDictionary * _Nullable, RCErrorContainer * _Nullable) =
        ^(NSDictionary * _Nullable result, RCErrorContainer * _Nullable error) {};

    [RCCommonFunctionality purchaseProduct:@""
                   signedDiscountTimestamp:nil
                            confirmInScene:scene
                           completionBlock:completion];
    [RCCommonFunctionality purchasePackage:@""
                  presentedOfferingContext:@{}
                   signedDiscountTimestamp:nil
                            confirmInScene:scene
                           completionBlock:completion];

    if (@available(iOS 18.0, *)) {
        [RCCommonFunctionality purchaseProduct:@"" winBackOfferID:@"" confirmInScene:scene completionBlock:completion];
        [RCCommonFunctionality purchasePackage:@"" presentedOfferingContext:@{} winBackOfferID:@""
                                confirmInScene:scene completionBlock:completion];
    }
}
#endif

- (void)testAPI {
    NSString *proxyURL __unused = [RCCommonFunctionality proxyURLString];
    BOOL simulatesAskToBuyInSandbox __unused = [RCCommonFunctionality simulatesAskToBuyInSandbox];


    [RCCommonFunctionality getProductInfo:@[]
                          completionBlock:^(NSArray<NSDictionary *> * _Nonnull products) {
    }];

    [RCCommonFunctionality restorePurchasesWithCompletionBlock:^(NSDictionary * _Nullable customerInfo,
                                                                 RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality syncPurchasesWithCompletionBlock:^(NSDictionary * _Nullable customerInfo,
                                                              RCErrorContainer * _Nullable error) {
    }];

    NSString *appUserID __unused = [RCCommonFunctionality appUserID];
    [RCCommonFunctionality getStorefrontWithCompletion:^(NSDictionary<NSString *,id> * _Nullable storefront) {
    }];
    [RCCommonFunctionality logInWithAppUserID:@""
                              completionBlock:^(NSDictionary * _Nullable customerInfo,
                                                RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality logOutWithCompletionBlock:^(NSDictionary * _Nullable customerInfo,
                                                       RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality logInWithIdentity:@{@"source": @"google", @"token": @"token"}
                             completionBlock:^(NSDictionary * _Nullable customerInfo,
                                               RCErrorContainer * _Nullable error) {
    }];
    NSString * _Nullable accessToken __unused = RCCommonFunctionality.currentAccessToken;
    [RCCommonFunctionality setAuthenticationListenerWithOnError:^(RCErrorContainer * _Nonnull error) {
    } onAccessTokenUpdated:^(NSString * _Nullable newAccessToken) {
    }];
    [RCCommonFunctionality removeAuthenticationListener];

    [RCCommonFunctionality setDebugLogsEnabled:NO];
    [RCCommonFunctionality setLogLevel:@"WARN"];
    [RCCommonFunctionality setLogHanderOnLogReceived:^(NSDictionary<NSString *,NSString *> * _Nonnull logDetails) {
    }];
    [RCCommonFunctionality setTrackedEventListenerOnEventReceived:^(NSDictionary<NSString *, id> * _Nonnull event) {
    }];
    [RCCommonFunctionality getCustomerInfoWithCompletionBlock:^(NSDictionary * _Nullable customerInfo,
                                                                RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality getOfferingsWithCompletionBlock:^(NSDictionary * _Nullable offerings,
                                                             RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality getCurrentOfferingForPlacement:@"" completionBlock:^(NSDictionary<NSString *,id> * _Nullable offering, RCErrorContainer * _Nullable error) {

    }];

    [RCCommonFunctionality syncAttributesAndOfferingsIfNeededWithCompletionBlock:^(NSDictionary<NSString *,id> * _Nullable offerings, RCErrorContainer * _Nullable error) {

    }];

    [RCCommonFunctionality setAppstackAttributionParams:@{} completionBlock:^(NSDictionary<NSString *,id> * _Nullable offerings, RCErrorContainer * _Nullable error) {

    }];

    BOOL isAnonymous __unused = RCCommonFunctionality.isAnonymous;
    NSString *version __unused = RCCommonFunctionality.hybridCommonVersion;

    [RCCommonFunctionality purchaseProduct:@""
                   signedDiscountTimestamp:@""
                           completionBlock:^(NSDictionary * _Nullable customerInfo,
                                             RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality purchasePackage:@""
                  presentedOfferingContext:@{}
                   signedDiscountTimestamp:@""
                           completionBlock:^(NSDictionary * _Nullable customerInfo,
                                             RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality purchase:@{@"productIdentifier": @"product"}
        introductoryOfferEligibilityJWS:@"header.payload.signature"
        completionBlock:^(NSDictionary * _Nullable result, RCErrorContainer * _Nullable error) {}];

    [RCCommonFunctionality purchase:@{} completionBlock:^(NSDictionary * _Nullable customerInfo,
                                                          RCErrorContainer * _Nullable error) {
    }];

    // Win-Back Offers
    [RCCommonFunctionality eligibleWinBackOffersForProductIdentifier:@"" completionBlock:^(NSArray<NSDictionary *> * _Nullable offers, RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality purchaseProduct:@""
                            winBackOfferID:@""
                           completionBlock:^(NSDictionary * _Nullable customerInfo,
                                             RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality purchasePackage:@""
                  presentedOfferingContext:@{}
                            winBackOfferID:@""
                           completionBlock:^(NSDictionary * _Nullable customerInfo,
                                             RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality makeDeferredPurchase:^(void (^ _Nonnull startDeferredPurchase)
                                                  (RCStoreTransaction * _Nullable storeTransaction,
                                                   RCCustomerInfo * _Nullable customerInfo,
                                                   NSError * _Nullable error,
                                                   BOOL userCancelled)) {

    }
                                completionBlock:^(NSDictionary<NSString *,id> * _Nullable customerInfo,
                                                  RCErrorContainer * _Nullable error) {

    }];

    [RCCommonFunctionality setPurchasesAreCompletedBy:RCPurchasesAreCompletedByRevenueCat];
    [RCCommonFunctionality checkTrialOrIntroductoryPriceEligibility:@[@""]
                                                    completionBlock:^(NSDictionary<NSString *, NSObject *>
                                                                      * _Nonnull eligibilities) {
    }];
    [RCCommonFunctionality promotionalOfferForProductIdentifier:@""
                                                       discount:@""
                                                completionBlock:^(NSDictionary * _Nullable discount,
                                                                  RCErrorContainer * _Nullable error) {
    }];

    if (@available(iOS 14.0, *)) {
        [RCCommonFunctionality presentCodeRedemptionSheet];
    }
    [RCCommonFunctionality invalidateCustomerInfoCache];
    BOOL canMakePayments __unused = [RCCommonFunctionality canMakePaymentsWithFeatures:@[]];

    if (@available(iOS 15.0, *)) {
        [RCCommonFunctionality beginRefundRequestProductId:@""
                                           completionBlock:^(RCErrorContainer * _Nullable error) {
        }];
        [RCCommonFunctionality beginRefundRequestEntitlementId:@""
                                               completionBlock:^(RCErrorContainer * _Nullable error) {
        }];
        [RCCommonFunctionality beginRefundRequestForActiveEntitlementCompletion:^(RCErrorContainer * _Nullable error) {
        }];
    }

    RCCustomerInfo *info;
    NSDictionary<NSString *, NSObject *> __unused *dictionary = [RCCommonFunctionality encodeCustomerInfo:info];

    [RCCommonFunctionality getVirtualCurrenciesWithCompletion:^(
                                                             NSDictionary<NSString *, NSObject *> * _Nullable virtualCurrencies,
                                                             RCErrorContainer * _Nullable errorContainer) {}];

    NSDictionary<NSString *, NSObject *> __unused  * _Nullable vcDictionary = [RCCommonFunctionality getCachedVirtualCurrencies];
    [RCCommonFunctionality spendVirtualCurrenciesWithAmounts:@{@"GLD": @5}
                                                   reference:nil
                                                  completion:^(NSDictionary * _Nullable virtualCurrencies,
                                                               RCErrorContainer * _Nullable error) {
    }];

    [RCCommonFunctionality invalidateVirtualCurrenciesCache];

    [RCCommonFunctionality overridePreferredLocale:@"en-US"];

    NSDictionary<NSString *, NSObject *> __unused *tokenDictionary =
        [RCCommonFunctionality generateRewardVerificationTokenWithImpressionId:@""];

    [RCCommonFunctionality getAdRewardsWithAdUnitId:@"ad-unit"
                                       completion:^(NSDictionary<NSString *, id> * _Nullable result,
                                                    RCErrorContainer * _Nullable error) {}];

    [RCCommonFunctionality pollRewardVerificationWithClientTransactionId:@""
                                                        trackingMetadata:nil
                                                                completion:^(
                                                                    NSDictionary<NSString *, NSObject *> * _Nullable result,
                                                                    RCErrorContainer * _Nullable error) {}];

    [RCCommonFunctionality pollRewardVerificationWithClientTransactionId:@""
                                                                completion:^(
                                                                    NSDictionary<NSString *, NSObject *> * _Nullable result,
                                                                    RCErrorContainer * _Nullable error) {}];
}

- (void)testDeprecatedAPI {
    [RCCommonFunctionality setAllowSharingStoreAccount:NO];
    
    if (@available(iOS 14.3, *)) {
        [RCCommonFunctionality enableAdServicesAttributionTokenCollection];
    }
}

- (void)testSubscriberAttributes {
    [RCCommonFunctionality setAttributes:@{}];
    NSArray<NSDictionary<NSString *, id> *> *attributes __unused = [RCCommonFunctionality getAttributesForCurrentUser];
    [RCCommonFunctionality setEmail:@""];
    [RCCommonFunctionality setEmail:nil];
    [RCCommonFunctionality setPhoneNumber:@""];
    [RCCommonFunctionality setPhoneNumber:nil];
    [RCCommonFunctionality setDisplayName:@""];
    [RCCommonFunctionality setDisplayName:nil];
    [RCCommonFunctionality setPushToken:@""];
    [RCCommonFunctionality setPushToken:nil];
    [RCCommonFunctionality collectDeviceIdentifiers];
    [RCCommonFunctionality setAdjustID:@""];
    [RCCommonFunctionality setAdjustID:nil];
    [RCCommonFunctionality setAppsflyerID:@""];
    [RCCommonFunctionality setAppsflyerID:nil];
    [RCCommonFunctionality setFBAnonymousID:@""];
    [RCCommonFunctionality setFBAnonymousID:nil];
    [RCCommonFunctionality setMparticleID:@""];
    [RCCommonFunctionality setMparticleID:nil];
    [RCCommonFunctionality setOnesignalID:@""];
    [RCCommonFunctionality setOnesignalID:nil];
    [RCCommonFunctionality setOnesignalUserID:@""];
    [RCCommonFunctionality setOnesignalUserID:nil];
    [RCCommonFunctionality setAirshipChannelID:@""];
    [RCCommonFunctionality setAirshipChannelID:nil];
    [RCCommonFunctionality setPostHogUserID:@""];
    [RCCommonFunctionality setPostHogUserID:nil];
    [RCCommonFunctionality setAirbridgeDeviceID:@""];
    [RCCommonFunctionality setAirbridgeDeviceID:nil];
    [RCCommonFunctionality setTenjinAnalyticsInstallationID:@""];
    [RCCommonFunctionality setTenjinAnalyticsInstallationID:nil];
    [RCCommonFunctionality setKochavaDeviceID:@""];
    [RCCommonFunctionality setKochavaDeviceID:nil];
    [RCCommonFunctionality setSingularDeviceID:@""];
    [RCCommonFunctionality setSingularDeviceID:nil];
    [RCCommonFunctionality setMediaSource:@""];
    [RCCommonFunctionality setMediaSource:nil];
    [RCCommonFunctionality setCampaign:@""];
    [RCCommonFunctionality setCampaign:nil];
    [RCCommonFunctionality setAdGroup:@""];
    [RCCommonFunctionality setAdGroup:nil];
    [RCCommonFunctionality setAd:@""];
    [RCCommonFunctionality setAd:nil];
    [RCCommonFunctionality setKeyword:@""];
    [RCCommonFunctionality setKeyword:nil];
    [RCCommonFunctionality setCreative:@""];
    [RCCommonFunctionality setCreative:nil];
    [RCCommonFunctionality setAppsFlyerConversionData:@{@"media_source": @"", @"campaign": @""}];
    [RCCommonFunctionality setAppsFlyerConversionData:nil];
}

- (void)testAdTrackingAPIs {
    // Test Ad Tracking APIs
    if (@available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)) {
        BOOL adTrackingEnabled = [RCCommonFunctionality adTrackingEnabled];
        [RCCommonFunctionality setAdTrackingEnabled:adTrackingEnabled];
        NSDictionary *adData = @{
            @"networkName": @"AdMob",
            @"mediatorName": @"admob",
            @"adFormat": @"banner",
            @"placement": @"home_screen",
            @"adUnitId": @"unit123",
            @"impressionId": @"imp123",
            @"revenueMicros": @(1000000),
            @"currency": @"USD",
            @"precision": @"estimated",
            @"mediatorErrorCode": @(404)
        };

        [RCCommonFunctionality trackAdDisplayed:adData];
        [RCCommonFunctionality trackAdOpened:adData];
        [RCCommonFunctionality trackAdRevenue:adData];
        [RCCommonFunctionality trackAdLoaded:adData];
        [RCCommonFunctionality trackAdFailedToLoad:adData];
        [RCCommonFunctionality trackAdRewardEarnedUnverified:adData];
        [RCCommonFunctionality trackRewardedAdPromptShown:adData];
        [RCCommonFunctionality trackRewardedAdPromptAccepted:adData];
    }

    // Test Custom Paywall Tracking
    if (@available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *)) {
        [RCCommonFunctionality trackCustomPaywallImpression:@{@"paywallId": @"my-paywall"}];
    }

    // Test IOSAPIAvailabilityChecker
    IOSAPIAvailabilityChecker *checker = [[IOSAPIAvailabilityChecker alloc] init];
    BOOL isAdTrackingAvailable __unused = [checker isAdTrackingAPIAvailable];
    BOOL isWinBackOfferAvailable __unused = [checker isWinBackOfferAPIAvailable];
    BOOL isEnableAdServicesAvailable __unused = [checker isEnableAdServicesAttributionTokenCollectionAPIAvailable];
    BOOL isCodeRedemptionSheetAvailable __unused = [checker isCodeRedemptionSheetAPIAvailable];
    BOOL isCustomPaywallTrackingAvailable __unused = [checker isCustomPaywallTrackingAPIAvailable];
}

#if TARGET_OS_IPHONE && !TARGET_OS_TV && !TARGET_OS_WATCH
- (void)testPresentPaywallAPIs {
    if (@available(iOS 15, *)) {
        BOOL ok __unused = [RCCommonFunctionality presentPaywallFromURL: @"test"];
    }
}
#endif

@end

NS_ASSUME_NONNULL_END
