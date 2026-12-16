import {
  DEVICE_IDENTIFIER_COLLECTION_MODE,
  ENTITLEMENT_VERIFICATION_MODE,
  STOREKIT_VERSION,
  PurchasesAreCompletedBy,
} from "./enums";

/**
 * Holds parameters to initialize the SDK.
 * @public
 */
export interface PurchasesConfiguration {
  /**
   * RevenueCat API Key. Needs to be a string
   */
  apiKey: string;
  /**
   * A unique id for identifying the user
   */
  appUserID?: string | null;
  /**
   * Set this to MY_APP and provide a STOREKIT_VERSION if you have your own IAP implementation and
   * want to only use RevenueCat's backend. Defaults to PURCHASES_ARE_COMPLETED_BY_TYPE.REVENUECAT.
   *
   * If you are on Android and setting this to MY_APP, will have to acknowledge the purchases yourself.
   * If your app is only on Android, you may specify any StoreKit version, as it is ignored by the
   * Android SDK.
   */
  purchasesAreCompletedBy?: PurchasesAreCompletedBy;
  /**
   * An optional string. iOS-only, will be ignored for Android.
   * Set this if you would like the RevenueCat SDK to store its preferences in a different NSUserDefaults
   * suite, otherwise it will use standardUserDefaults. Default is null, which will make the SDK use standardUserDefaults.
   */
  userDefaultsSuiteName?: string;
  /**
   * iOS-only, will be ignored for Android.
   *
   * By selecting the DEFAULT value, RevenueCat will automatically select the most appropriate StoreKit version
   * for the app's runtime environment.
   *
   * - Warning: Make sure you have an In-App Purchase Key configured in your app.
   * Please see https://rev.cat/in-app-purchase-key-configuration for more info.
   *
   * - Note: StoreKit 2 is only available on iOS 16+. StoreKit 1 will be used for previous iOS versions
   * regardless of this setting.
   */
  storeKitVersion?: STOREKIT_VERSION;
  /**
   * An optional boolean. Android only. Required to configure the plugin to be used in the Amazon Appstore.
   */
  useAmazon?: boolean;
  /**
   * Whether we should show store in-app messages automatically. Both Google Play and the App Store provide in-app
   * messages for some situations like billing issues. By default, those messages will be shown automatically.
   * This allows to disable that behavior, so you can display those messages at your convenience. For more information,
   * check: https://rev.cat/storekit-message and https://rev.cat/googleplayinappmessaging
   */
  shouldShowInAppMessagesAutomatically?: boolean;

  /**
   * Verification strictness levels for [EntitlementInfo].
   * See https://rev.cat/trusted-entitlements for more info.
   */
  entitlementVerificationMode?: ENTITLEMENT_VERIFICATION_MODE;

  /**
   * Enable this setting if you want to allow pending purchases for prepaid subscriptions (only supported
   * in Google Play). Note that entitlements are not granted until payment is done.
   * Disabled by default.
   */
  pendingTransactionsForPrepaidPlansEnabled?: boolean;

  /**
   * Enabling diagnostics will send some performance and debugging information from the SDK to RevenueCat's servers.
   * Examples of this information include response times, cache hits or error codes.
   * No personal identifiable information will be collected.
   * The default value is false.
   */
  diagnosticsEnabled?: boolean;

  /**
   * Initial setting for recording new ad events reported through RevenueCat's ad tracking APIs,
   * either directly or through a RevenueCat ad integration. Defaults to `true`.
   * Pass the app's current choice on each launch.
   * Available on Android and on iOS 15 or later.
   */
  adTrackingEnabled?: boolean;

  /**
   * Enable this setting to allow the collection of identifiers when setting the identifier for an
   * attribution network. For example, when calling `Purchases.setAdjustID` or `Purchases.setAppsflyerID`,
   * the SDK would collect some device identifiers, if available, and send them
   * to RevenueCat. This is required by some attribution networks to attribute installs and re-installs.
   *
   * Enabling this setting does NOT mean we will always collect the identifiers. We will only do so when
   * setting an attribution network ID AND the user has not limited ad tracking on their device.
   *
   * Default is enabled.
   *
   * @deprecated Use `deviceIdentifierCollectionMode`: `AUTOMATIC` for true, `FUNCTIONAL` for false.
   */
  automaticDeviceIdentifierCollectionEnabled?: boolean;

  /**
   * Which device identifiers the SDK collects and sends on its own. See {@link DEVICE_IDENTIFIER_COLLECTION_MODE}.
   * Takes precedence over `automaticDeviceIdentifierCollectionEnabled`.
   *
   * Default is `AUTOMATIC`.
   */
  deviceIdentifierCollectionMode?: DEVICE_IDENTIFIER_COLLECTION_MODE;

  /**
   * Override the preferred UI locale for RevenueCat UI components at runtime. This affects both API requests and UI rendering.
   * This will automatically clear the offerings cache and trigger a background refetch to get paywall templates with the correct localizations.
   *
   * @param localeString - The locale string (e.g., "es-ES", "en-US") or null to use system default
   */
  preferredUILocaleOverride?: string;

  /**
   * iOS-only, will be ignored for Android.
   *
   * Whether a web purchase button that opens its link in the external browser goes through Apple's
   * external purchase custom link flow: the customer is shown Apple's disclosure notice, and the
   * purchase is reported to Apple.
   *
   * Disabled by default. Enabling it requires the app to carry Apple's external purchase link
   * entitlement, otherwise no purchase can be made outside the App Store.
   *
   * @experimental This API is experimental and may be changed or removed in a future release.
   */
  useExternalPurchaseCustomLinks?: boolean;

  /**
   * iOS-only, will be ignored for Android.
   *
   * Whether the simulator offers external purchases in any storefront. When disabled, the simulator
   * behaves as a device does for a customer who is not eligible.
   *
   * Enabled by default. Has no effect on a physical device, nor while `useExternalPurchaseCustomLinks`
   * is disabled.
   *
   * @experimental This API is experimental and may be changed or removed in a future release.
   */
  enableExternalPurchasesInSimulator?: boolean;

  /**
   * Whether the SDK prefers token-based (IAM) user sessions. Required for logging in with an
   * {@link IdentityCredential}.
   *
   * Disabled by default.
   *
   * @experimental This API is experimental and may be changed or removed in a future release.
   */
  iamEnabled?: boolean;

  /**
   * iOS-only, will be ignored for Android.
   *
   * The keychain access group IAM tokens are stored in, to share them with app extensions. Ignored
   * unless `iamEnabled` is `true`.
   *
   * @experimental This API is experimental and may be changed or removed in a future release.
   */
  keychainAccessGroup?: string;

  /**
   * Settings that turn off safeguards of the SDK. See {@link DangerousSettings}.
   *
   * Hybrid SDKs that don't pass these settings on to the native SDK yet ignore them.
   */
  dangerousSettings?: DangerousSettings;
}

/**
 * Settings that turn off safeguards of the SDK. Only enable a setting in the situations its
 * documentation describes.
 * @public
 */
export interface DangerousSettings {
  /**
   * Forces the SDK to allow using a Test Store API key in release builds. By default, configuring
   * the SDK with a Test Store API key in a release build crashes the app, so that no build using the
   * Test Store reaches the stores.
   *
   * Avoid enabling this except when necessary, e.g. for internal builds compiled in release mode
   * that are never uploaded to the stores.
   *
   * Disabled by default.
   */
  forceAllowTestStoreInReleaseBuilds?: boolean;
}
