//
//  Purchases+HybridAdditions.swift
//  PurchasesHybridCommon
//
//  Created by Andrés Boedo on 4/13/22.
//  Copyright © 2022 RevenueCat. All rights reserved.
//

import Foundation
@_spi(Experimental) @_spi(Internal) import RevenueCat

@objc public extension Purchases {

    /// - Parameter useExternalPurchaseCustomLinks: Experimental. Whether a web purchase button that opens its link
    /// in the external browser goes through Apple's external purchase custom link flow.
    /// - Parameter enableExternalPurchasesInSimulator: Experimental. Whether the simulator offers external purchases
    /// in any storefront. Has no effect on a physical device, nor while `useExternalPurchaseCustomLinks` is `false`.
    /// - Parameter iamEnabled: Experimental. Whether the SDK prefers token-based (IAM) user sessions.
    /// - Parameter keychainAccessGroup: Experimental. The keychain access group for IAM tokens, to share them with
    /// app extensions. Ignored unless `iamEnabled` is `true`.
    /// - Parameter automaticDeviceIdentifierCollectionEnabled: Deprecated. `nil` keeps the SDK default.
    /// - Parameter deviceIdentifierCollectionMode: `AUTOMATIC`, `FUNCTIONAL` or `MANUAL_ONLY`. `nil` keeps the SDK
    /// default. Takes precedence over `automaticDeviceIdentifierCollectionEnabled`.
    /// - Parameter adTrackingEnabled: Initial setting for recording new events reported through RevenueCat's
    /// ad tracking APIs. `nil` uses the native default.
    @objc(configureWithAPIKey:appUserID:purchasesAreCompletedBy:userDefaultsSuiteName:platformFlavor:
            platformFlavorVersion:storeKitVersion:dangerousSettings:shouldShowInAppMessagesAutomatically:
            verificationMode:diagnosticsEnabled:automaticDeviceIdentifierCollectionEnabled:preferredLocale:
            useExternalPurchaseCustomLinks:enableExternalPurchasesInSimulator:iamEnabled:keychainAccessGroup:
            deviceIdentifierCollectionMode:adTrackingEnabled:)
    static func configure(apiKey: String,
                          appUserID: String?,
                          purchasesAreCompletedBy: String?,
                          userDefaultsSuiteName: String?,
                          platformFlavor: String?,
                          platformFlavorVersion: String?,
                          storeKitVersion: String = "DEFAULT",
                          dangerousSettings: DangerousSettings?,
                          shouldShowInAppMessagesAutomatically: Bool = true,
                          verificationMode: String?,
                          diagnosticsEnabled: Bool = false,
                          automaticDeviceIdentifierCollectionEnabled: NSNumber?,
                          preferredLocale: String? = nil,
                          useExternalPurchaseCustomLinks: Bool,
                          enableExternalPurchasesInSimulator: Bool,
                          iamEnabled: Bool,
                          keychainAccessGroup: String?,
                          deviceIdentifierCollectionMode: String?,
                          adTrackingEnabled: NSNumber?) -> Purchases {
        var userDefaults: UserDefaults?
        if let userDefaultsSuiteName = userDefaultsSuiteName {
            userDefaults = UserDefaults(suiteName: userDefaultsSuiteName)
            guard userDefaults != nil else {
                fatalError("Could not create an instance of UserDefaults with suite name \(userDefaultsSuiteName)")
            }
        }

        var configurationBuilder: Configuration.Builder = .init(withAPIKey: apiKey)
        if let appUserID = appUserID {
            configurationBuilder = configurationBuilder.with(appUserID: appUserID)
        }

        let storeKitVersion = StoreKitVersion(name: storeKitVersion) ?? .default
        configurationBuilder = configurationBuilder.with(storeKitVersion: storeKitVersion)

        if let purchasesAreCompletedBy = purchasesAreCompletedBy {
            if let actualPurchasesAreCompletedBy = PurchasesAreCompletedBy(name: purchasesAreCompletedBy) {
                configurationBuilder = configurationBuilder.with(
                    purchasesAreCompletedBy: actualPurchasesAreCompletedBy,
                    storeKitVersion: storeKitVersion
                )
            }
        }

        if let userDefaults = userDefaults {
            configurationBuilder = configurationBuilder.with(userDefaults: userDefaults)
        }
        if let dangerousSettings = dangerousSettings {
            configurationBuilder = configurationBuilder.with(dangerousSettings: dangerousSettings)
        }
        if let platformFlavor = platformFlavor, let platformFlavorVersion = platformFlavorVersion {
            let platformInfo = Purchases.PlatformInfo(flavor: platformFlavor, version: platformFlavorVersion)
            configurationBuilder = configurationBuilder.with(platformInfo: platformInfo)
        }
        configurationBuilder = configurationBuilder.with(showStoreMessagesAutomatically:
                                                            shouldShowInAppMessagesAutomatically)

        if #available(iOS 15.0, tvOS 15.0, macOS 12.0, watchOS 8.0, *) {
            configurationBuilder = configurationBuilder.with(diagnosticsEnabled: diagnosticsEnabled)
            if let adTrackingEnabled {
                configurationBuilder = configurationBuilder.with(adTrackingEnabled: adTrackingEnabled.boolValue)
            }
        }

        if let automaticDeviceIdentifierCollectionEnabled {
            configurationBuilder = (configurationBuilder as ConfigurationBuilderDeprecatable).with(
                automaticDeviceIdentifierCollectionEnabled: automaticDeviceIdentifierCollectionEnabled.boolValue
            )
        }

        if let deviceIdentifierCollectionMode {
            if let mode = DeviceIdentifierCollectionMode.named(deviceIdentifierCollectionMode) {
                configurationBuilder = configurationBuilder.with(deviceIdentifierCollectionMode: mode)
            } else {
                NSLog("Attempted to configure with unknown device identifier collection mode: " +
                      "'\(deviceIdentifierCollectionMode)'")
            }
        }

        if let verificationMode {
            if let mode = Configuration.EntitlementVerificationMode(name: verificationMode) {
                if #available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.2, *) {
                    configurationBuilder = configurationBuilder.with(entitlementVerificationMode: mode)
                }
            } else {
                NSLog("Attempted to configure with unknown verification mode: '\(verificationMode)'")
            }
        }

        if let preferredLocale {
            configurationBuilder = configurationBuilder.with(preferredUILocaleOverride: preferredLocale)
        }

        configurationBuilder = configurationBuilder.with(
            useExternalPurchaseCustomLinks: useExternalPurchaseCustomLinks,
            enableExternalPurchasesInSimulator: enableExternalPurchasesInSimulator
        )

        if let keychainAccessGroup, iamEnabled {
            configurationBuilder = configurationBuilder.with(iamEnabled: iamEnabled,
                                                             keychainAccessGroup: keychainAccessGroup)
        } else {
            configurationBuilder = configurationBuilder.with(iamEnabled: iamEnabled)
        }

        let purchases = self.configure(with: configurationBuilder.build())
        CommonFunctionality.sharedInstance = purchases

        return purchases
    }

    @available(*, deprecated, message: "Use the configure overload with adTrackingEnabled. Pass nil for the default.")
    @objc(configureWithAPIKey:appUserID:purchasesAreCompletedBy:userDefaultsSuiteName:platformFlavor:
            platformFlavorVersion:storeKitVersion:dangerousSettings:shouldShowInAppMessagesAutomatically:
            verificationMode:diagnosticsEnabled:automaticDeviceIdentifierCollectionEnabled:preferredLocale:
            useExternalPurchaseCustomLinks:enableExternalPurchasesInSimulator:iamEnabled:keychainAccessGroup:
            deviceIdentifierCollectionMode:)
    static func configure(apiKey: String,
                          appUserID: String?,
                          purchasesAreCompletedBy: String?,
                          userDefaultsSuiteName: String?,
                          platformFlavor: String?,
                          platformFlavorVersion: String?,
                          storeKitVersion: String = "DEFAULT",
                          dangerousSettings: DangerousSettings?,
                          shouldShowInAppMessagesAutomatically: Bool = true,
                          verificationMode: String?,
                          diagnosticsEnabled: Bool = false,
                          automaticDeviceIdentifierCollectionEnabled: NSNumber?,
                          preferredLocale: String? = nil,
                          useExternalPurchaseCustomLinks: Bool,
                          enableExternalPurchasesInSimulator: Bool,
                          iamEnabled: Bool,
                          keychainAccessGroup: String?,
                          deviceIdentifierCollectionMode: String?) -> Purchases {
        return configure(apiKey: apiKey,
                         appUserID: appUserID,
                         purchasesAreCompletedBy: purchasesAreCompletedBy,
                         userDefaultsSuiteName: userDefaultsSuiteName,
                         platformFlavor: platformFlavor,
                         platformFlavorVersion: platformFlavorVersion,
                         storeKitVersion: storeKitVersion,
                         dangerousSettings: dangerousSettings,
                         shouldShowInAppMessagesAutomatically: shouldShowInAppMessagesAutomatically,
                         verificationMode: verificationMode,
                         diagnosticsEnabled: diagnosticsEnabled,
                         automaticDeviceIdentifierCollectionEnabled: automaticDeviceIdentifierCollectionEnabled,
                         preferredLocale: preferredLocale,
                         useExternalPurchaseCustomLinks: useExternalPurchaseCustomLinks,
                         enableExternalPurchasesInSimulator: enableExternalPurchasesInSimulator,
                         iamEnabled: iamEnabled,
                         keychainAccessGroup: keychainAccessGroup,
                         deviceIdentifierCollectionMode: deviceIdentifierCollectionMode,
                         adTrackingEnabled: nil)
    }

    @available(*, deprecated, message: "Use the full configure method instead")
    @objc(configureWithAPIKey:appUserID:purchasesAreCompletedBy:userDefaultsSuiteName:platformFlavor:
            platformFlavorVersion:storeKitVersion:dangerousSettings:shouldShowInAppMessagesAutomatically:
            verificationMode:diagnosticsEnabled:automaticDeviceIdentifierCollectionEnabled:preferredLocale:
            useExternalPurchaseCustomLinks:enableExternalPurchasesInSimulator:iamEnabled:keychainAccessGroup:)
    static func configure(apiKey: String,
                          appUserID: String?,
                          purchasesAreCompletedBy: String?,
                          userDefaultsSuiteName: String?,
                          platformFlavor: String?,
                          platformFlavorVersion: String?,
                          storeKitVersion: String = "DEFAULT",
                          dangerousSettings: DangerousSettings?,
                          shouldShowInAppMessagesAutomatically: Bool = true,
                          verificationMode: String?,
                          diagnosticsEnabled: Bool = false,
                          automaticDeviceIdentifierCollectionEnabled: Bool = true,
                          preferredLocale: String? = nil,
                          useExternalPurchaseCustomLinks: Bool,
                          enableExternalPurchasesInSimulator: Bool,
                          iamEnabled: Bool,
                          keychainAccessGroup: String?) -> Purchases {
        return configure(apiKey: apiKey,
                         appUserID: appUserID,
                         purchasesAreCompletedBy: purchasesAreCompletedBy,
                         userDefaultsSuiteName: userDefaultsSuiteName,
                         platformFlavor: platformFlavor,
                         platformFlavorVersion: platformFlavorVersion,
                         storeKitVersion: storeKitVersion,
                         dangerousSettings: dangerousSettings,
                         shouldShowInAppMessagesAutomatically: shouldShowInAppMessagesAutomatically,
                         verificationMode: verificationMode,
                         diagnosticsEnabled: diagnosticsEnabled,
                         automaticDeviceIdentifierCollectionEnabled:
                            NSNumber(value: automaticDeviceIdentifierCollectionEnabled),
                         preferredLocale: preferredLocale,
                         useExternalPurchaseCustomLinks: useExternalPurchaseCustomLinks,
                         enableExternalPurchasesInSimulator: enableExternalPurchasesInSimulator,
                         iamEnabled: iamEnabled,
                         keychainAccessGroup: keychainAccessGroup,
                         deviceIdentifierCollectionMode: nil)
    }

    @available(*, deprecated, message: "Use the full configure method instead")
    @objc(configureWithAPIKey:appUserID:purchasesAreCompletedBy:userDefaultsSuiteName:platformFlavor:
            platformFlavorVersion:storeKitVersion:dangerousSettings:shouldShowInAppMessagesAutomatically:
            verificationMode:diagnosticsEnabled:automaticDeviceIdentifierCollectionEnabled:preferredLocale:
            useExternalPurchaseCustomLinks:enableExternalPurchasesInSimulator:)
    static func configure(apiKey: String,
                          appUserID: String?,
                          purchasesAreCompletedBy: String?,
                          userDefaultsSuiteName: String?,
                          platformFlavor: String?,
                          platformFlavorVersion: String?,
                          storeKitVersion: String = "DEFAULT",
                          dangerousSettings: DangerousSettings?,
                          shouldShowInAppMessagesAutomatically: Bool = true,
                          verificationMode: String?,
                          diagnosticsEnabled: Bool = false,
                          automaticDeviceIdentifierCollectionEnabled: Bool = true,
                          preferredLocale: String? = nil,
                          useExternalPurchaseCustomLinks: Bool,
                          enableExternalPurchasesInSimulator: Bool) -> Purchases {
        return configure(apiKey: apiKey,
                         appUserID: appUserID,
                         purchasesAreCompletedBy: purchasesAreCompletedBy,
                         userDefaultsSuiteName: userDefaultsSuiteName,
                         platformFlavor: platformFlavor,
                         platformFlavorVersion: platformFlavorVersion,
                         storeKitVersion: storeKitVersion,
                         dangerousSettings: dangerousSettings,
                         shouldShowInAppMessagesAutomatically: shouldShowInAppMessagesAutomatically,
                         verificationMode: verificationMode,
                         diagnosticsEnabled: diagnosticsEnabled,
                         automaticDeviceIdentifierCollectionEnabled: automaticDeviceIdentifierCollectionEnabled,
                         preferredLocale: preferredLocale,
                         useExternalPurchaseCustomLinks: useExternalPurchaseCustomLinks,
                         enableExternalPurchasesInSimulator: enableExternalPurchasesInSimulator,
                         iamEnabled: false,
                         keychainAccessGroup: nil)
    }

    @available(*, deprecated, message: "Use the full configure method instead")
    @objc(configureWithAPIKey:appUserID:purchasesAreCompletedBy:userDefaultsSuiteName:platformFlavor:
            platformFlavorVersion:storeKitVersion:dangerousSettings:shouldShowInAppMessagesAutomatically:
            verificationMode:diagnosticsEnabled:automaticDeviceIdentifierCollectionEnabled:preferredLocale:)
    static func configure(apiKey: String,
                          appUserID: String?,
                          purchasesAreCompletedBy: String?,
                          userDefaultsSuiteName: String?,
                          platformFlavor: String?,
                          platformFlavorVersion: String?,
                          storeKitVersion: String = "DEFAULT",
                          dangerousSettings: DangerousSettings?,
                          shouldShowInAppMessagesAutomatically: Bool = true,
                          verificationMode: String?,
                          diagnosticsEnabled: Bool = false,
                          automaticDeviceIdentifierCollectionEnabled: Bool = true,
                          preferredLocale: String? = nil) -> Purchases {
        return configure(apiKey: apiKey,
                         appUserID: appUserID,
                         purchasesAreCompletedBy: purchasesAreCompletedBy,
                         userDefaultsSuiteName: userDefaultsSuiteName,
                         platformFlavor: platformFlavor,
                         platformFlavorVersion: platformFlavorVersion,
                         storeKitVersion: storeKitVersion,
                         dangerousSettings: dangerousSettings,
                         shouldShowInAppMessagesAutomatically: shouldShowInAppMessagesAutomatically,
                         verificationMode: verificationMode,
                         diagnosticsEnabled: diagnosticsEnabled,
                         automaticDeviceIdentifierCollectionEnabled: automaticDeviceIdentifierCollectionEnabled,
                         preferredLocale: preferredLocale,
                         useExternalPurchaseCustomLinks: false,
                         enableExternalPurchasesInSimulator: true,
                         iamEnabled: false,
                         keychainAccessGroup: nil)
    }

    @available(*, deprecated, message: "Use the full configure method instead")
    @objc(configureWithAPIKey:appUserID:purchasesAreCompletedBy:userDefaultsSuiteName:platformFlavor:
            platformFlavorVersion:storeKitVersion:dangerousSettings:shouldShowInAppMessagesAutomatically:
            verificationMode:diagnosticsEnabled:automaticDeviceIdentifierCollectionEnabled:)
    static func configure(apiKey: String,
                          appUserID: String?,
                          purchasesAreCompletedBy: String?,
                          userDefaultsSuiteName: String?,
                          platformFlavor: String?,
                          platformFlavorVersion: String?,
                          storeKitVersion: String = "DEFAULT",
                          dangerousSettings: DangerousSettings?,
                          shouldShowInAppMessagesAutomatically: Bool = true,
                          verificationMode: String?,
                          diagnosticsEnabled: Bool = false,
                          automaticDeviceIdentifierCollectionEnabled: Bool = true) -> Purchases {
        return configure(apiKey: apiKey,
                         appUserID: appUserID,
                         purchasesAreCompletedBy: purchasesAreCompletedBy,
                         userDefaultsSuiteName: userDefaultsSuiteName,
                         platformFlavor: platformFlavor,
                         platformFlavorVersion: platformFlavorVersion,
                         storeKitVersion: storeKitVersion,
                         dangerousSettings: dangerousSettings,
                         shouldShowInAppMessagesAutomatically: shouldShowInAppMessagesAutomatically,
                         verificationMode: verificationMode,
                         diagnosticsEnabled: diagnosticsEnabled,
                         automaticDeviceIdentifierCollectionEnabled: automaticDeviceIdentifierCollectionEnabled,
                         preferredLocale: nil)
    }

    @available(*, deprecated, message: "Use the full configure method instead")
    @objc(configureWithAPIKey:appUserID:purchasesAreCompletedBy:userDefaultsSuiteName:platformFlavor:
            platformFlavorVersion:storeKitVersion:dangerousSettings:shouldShowInAppMessagesAutomatically:
            verificationMode:diagnosticsEnabled:)
    static func configure(apiKey: String,
                          appUserID: String?,
                          purchasesAreCompletedBy: String?,
                          userDefaultsSuiteName: String?,
                          platformFlavor: String?,
                          platformFlavorVersion: String?,
                          storeKitVersion: String = "DEFAULT",
                          dangerousSettings: DangerousSettings?,
                          shouldShowInAppMessagesAutomatically: Bool = true,
                          verificationMode: String?,
                          diagnosticsEnabled: Bool = false) -> Purchases {
        return configure(apiKey: apiKey,
                         appUserID: appUserID,
                         purchasesAreCompletedBy: purchasesAreCompletedBy,
                         userDefaultsSuiteName: userDefaultsSuiteName,
                         platformFlavor: platformFlavor,
                         platformFlavorVersion: platformFlavorVersion,
                         storeKitVersion: storeKitVersion,
                         dangerousSettings: dangerousSettings,
                         shouldShowInAppMessagesAutomatically: shouldShowInAppMessagesAutomatically,
                         verificationMode: verificationMode,
                         diagnosticsEnabled: diagnosticsEnabled,
                         automaticDeviceIdentifierCollectionEnabled: true)
    }

    @available(*, deprecated, message: "Use the full configure method instead")
    @objc(configureWithAPIKey:appUserID:purchasesAreCompletedBy:userDefaultsSuiteName:platformFlavor:
            platformFlavorVersion:storeKitVersion:dangerousSettings:shouldShowInAppMessagesAutomatically:
            verificationMode:)
    static func configure(apiKey: String,
                          appUserID: String?,
                          purchasesAreCompletedBy: String?,
                          userDefaultsSuiteName: String?,
                          platformFlavor: String?,
                          platformFlavorVersion: String?,
                          storeKitVersion: String = "DEFAULT",
                          dangerousSettings: DangerousSettings?,
                          shouldShowInAppMessagesAutomatically: Bool = true,
                          verificationMode: String?) -> Purchases {
        return configure(apiKey: apiKey,
                         appUserID: appUserID,
                         purchasesAreCompletedBy: purchasesAreCompletedBy,
                         userDefaultsSuiteName: userDefaultsSuiteName,
                         platformFlavor: platformFlavor,
                         platformFlavorVersion: platformFlavorVersion,
                         storeKitVersion: storeKitVersion,
                         dangerousSettings: dangerousSettings,
                         shouldShowInAppMessagesAutomatically: shouldShowInAppMessagesAutomatically,
                         verificationMode: verificationMode,
                         diagnosticsEnabled: false)
    }

    @available(*, deprecated, message: "Use the full configure method instead")
    @objc(configureWithAPIKey:appUserID:purchasesAreCompletedBy:userDefaultsSuiteName:platformFlavor:
            platformFlavorVersion:storeKitVersion:dangerousSettings:shouldShowInAppMessagesAutomatically:)
    static func configure(apiKey: String,
                          appUserID: String?,
                          purchasesAreCompletedBy: String?,
                          userDefaultsSuiteName: String?,
                          platformFlavor: String?,
                          platformFlavorVersion: String?,
                          storeKitVersion: String = "DEFAULT",
                          dangerousSettings: DangerousSettings?,
                          shouldShowInAppMessagesAutomatically: Bool = true) -> Purchases {
        return configure(apiKey: apiKey,
                         appUserID: appUserID,
                         purchasesAreCompletedBy: purchasesAreCompletedBy,
                         userDefaultsSuiteName: userDefaultsSuiteName,
                         platformFlavor: platformFlavor,
                         platformFlavorVersion: platformFlavorVersion,
                         storeKitVersion: storeKitVersion,
                         dangerousSettings: dangerousSettings,
                         shouldShowInAppMessagesAutomatically: shouldShowInAppMessagesAutomatically,
                         verificationMode: nil)
    }
}

extension LogLevel {

    static let levels: Set<LogLevel> = [
        .verbose,
        .debug,
        .info,
        .warn,
        .error,
    ]

    static let levelsByDescription: [String: LogLevel] = .init(
        uniqueKeysWithValues: LogLevel.levels.map { ($0.description, $0) }
    )
}

// MARK: - Deprecations

protocol ConfigurationBuilderDeprecatable {

    func with(usesStoreKit2IfAvailable: Bool) -> Configuration.Builder

    func with(automaticDeviceIdentifierCollectionEnabled: Bool) -> Configuration.Builder

}

extension Configuration.Builder: ConfigurationBuilderDeprecatable {}

private extension DeviceIdentifierCollectionMode {

    static func named(_ name: String) -> DeviceIdentifierCollectionMode? {
        switch name {
        case "AUTOMATIC": return .automatic
        case "FUNCTIONAL": return .functional
        case "MANUAL_ONLY": return .manualOnly
        default: return nil
        }
    }

}
