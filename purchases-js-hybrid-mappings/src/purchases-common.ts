import {
  ErrorCode,
  FlowEvent,
  HttpConfig,
  LogLevel,
  Offering,
  Offerings,
  Package,
  PaywallInteractionEvent,
  PresentedOfferingContext,
  PurchaseOption,
  PurchaseParams,
  PurchaseResult,
  Purchases,
  PurchasesConfig,
  PurchasesError,
  ReservedCustomerAttribute,
  TargetingContext,
} from '@revenuecat/purchases-js';
import { mapCustomerInfo } from './mappers/customer_info_mapper';
import { mapOffering, mapOfferings } from './mappers/offerings_mapper';
import { Logger } from './utils/logger';
import { mapPurchasesError } from './mappers/purchases_error_mapper';
import { mapPurchaseResult } from './mappers/purchase_result_mapper';
import { mapLogLevel } from './mappers/log_level_mapper';
import { mapVirtualCurrencies } from './mappers/virtual_currencies_mapper';
import { normalizeWebProductChangeInfo, type WebProductChangeInfo } from './web-product-change';

/** Parameters for fetching offerings. */
export interface GetOfferingsParams {
  /** ISO 4217 currency code to fetch product details for. */
  readonly currency?: string;
}

export class PurchasesCommon {
  private static instance: PurchasesCommon | null = null;
  private static proxyUrl: string | null = null;
  private static readonly APP_USER_ID_STORAGE_KEY = 'revenuecat_user_id';

  private purchases: Purchases;

  private offeringsCacheByCurrency = new Map<string | undefined, Offerings>();
  private latestOfferingsCacheKey: string | undefined | null = null;

  static configure(configuration: {
    apiKey: string;
    appUserId: string | undefined;
    flavor: string;
    flavorVersion: string;
  }): PurchasesCommon {
    if (PurchasesCommon.instance) {
      Logger.warn(
        'PurchasesCommon.configure() called more than once. Previous configuration will be overwritten.',
      );
    }
    Purchases.setPlatformInfo({
      flavor: configuration.flavor,
      version: configuration.flavorVersion,
    });

    let appUserId: string;
    if (configuration.appUserId !== undefined) {
      appUserId = configuration.appUserId;
      if (typeof localStorage !== 'undefined') {
        localStorage.setItem(PurchasesCommon.APP_USER_ID_STORAGE_KEY, appUserId);
      }
    } else {
      if (typeof localStorage !== 'undefined') {
        const storedUserId = localStorage.getItem(PurchasesCommon.APP_USER_ID_STORAGE_KEY);
        if (storedUserId) {
          appUserId = storedUserId;
        } else {
          appUserId = Purchases.generateRevenueCatAnonymousAppUserId();
          localStorage.setItem(PurchasesCommon.APP_USER_ID_STORAGE_KEY, appUserId);
        }
      } else {
        appUserId = Purchases.generateRevenueCatAnonymousAppUserId();
      }
    }

    let httpConfig: HttpConfig | undefined = undefined;
    if (PurchasesCommon.proxyUrl) {
      httpConfig = { proxyURL: PurchasesCommon.proxyUrl };
    }

    const purchasesConfig: PurchasesConfig = {
      apiKey: configuration.apiKey,
      appUserId: appUserId,
      httpConfig: httpConfig,
    };
    const purchasesInstance = Purchases.configure(purchasesConfig);
    PurchasesCommon.instance = new PurchasesCommon(purchasesInstance);
    return PurchasesCommon.instance;
  }

  static getInstance(): PurchasesCommon {
    if (!PurchasesCommon.instance) {
      throw new Error('Purchases not configured. Call configure() first.');
    }
    return PurchasesCommon.instance;
  }

  static setLogLevel(logLevel: string): void {
    const logLevelEnum = mapLogLevel(logLevel);
    if (logLevelEnum) {
      Purchases.setLogLevel(logLevelEnum);
    }
  }

  static setLogHandler(logHandler: (level: string, message: string) => void): void {
    const logLevelMap: Record<LogLevel, string> = {
      [LogLevel.Verbose]: 'VERBOSE',
      [LogLevel.Debug]: 'DEBUG',
      [LogLevel.Info]: 'INFO',
      [LogLevel.Warn]: 'WARN',
      [LogLevel.Error]: 'ERROR',
      [LogLevel.Silent]: 'SILENT',
    };

    Purchases.setLogHandler((logLevel: LogLevel, message: string): void => {
      const levelString = logLevelMap[logLevel];
      if (levelString) {
        logHandler(levelString, message);
      }
    });
  }

  static isConfigured(): boolean {
    return Purchases.isConfigured();
  }

  static setProxyUrl(proxyUrl: string | null): void {
    if (PurchasesCommon.proxyUrl !== proxyUrl) {
      PurchasesCommon.proxyUrl = proxyUrl;
    }
  }

  private constructor(purchasesInstance: Purchases) {
    this.purchases = purchasesInstance;
  }

  public getAppUserId(): string {
    return this.purchases.getAppUserId();
  }

  public isSandbox(): boolean {
    return this.purchases.isSandbox();
  }

  public isAnonymous(): boolean {
    return this.purchases.isAnonymous();
  }

  public async setAttributes(attributes: { [key: string]: string | null }): Promise<void> {
    try {
      await this.purchases.setAttributes(attributes);
    } catch (error) {
      this.handleError(error);
    }
  }

  public async setEmail(email: string | null): Promise<void> {
    await this.setReservedCustomerAttribute(ReservedCustomerAttribute.Email, email);
  }

  public async setPhoneNumber(phoneNumber: string | null): Promise<void> {
    await this.setReservedCustomerAttribute(ReservedCustomerAttribute.PhoneNumber, phoneNumber);
  }

  public async setDisplayName(displayName: string | null): Promise<void> {
    await this.setReservedCustomerAttribute(ReservedCustomerAttribute.DisplayName, displayName);
  }

  public async getCustomerInfo(): Promise<Record<string, unknown>> {
    try {
      const customerInfo = await this.purchases.getCustomerInfo();
      return mapCustomerInfo(customerInfo);
    } catch (error) {
      this.handleError(error);
    }
  }

  public async getOfferings(params?: GetOfferingsParams): Promise<Record<string, unknown>> {
    try {
      const offerings = await this.fetchOfferings(params?.currency);
      this.setLatestCachedOfferings(offerings, params?.currency);
      return mapOfferings(offerings);
    } catch (error) {
      this.handleError(error);
    }
  }

  public async getCurrentOfferingForPlacement(
    placementIdentifier: string,
  ): Promise<Record<string, unknown> | null> {
    try {
      const offering = await this.purchases.getCurrentOfferingForPlacement(placementIdentifier);
      return offering ? mapOffering(offering) : null;
    } catch (error) {
      this.handleError(error);
    }
  }

  public async logIn(appUserId: string): Promise<Record<string, unknown>> {
    try {
      const { customerInfo, wasCreated } = await this.purchases.identifyUser(appUserId);
      try {
        // A logIn from an instance that configure() has since replaced must not overwrite the
        // user ID stored by the newer instance.
        if (PurchasesCommon.instance === this && typeof localStorage !== 'undefined') {
          localStorage.setItem(
            PurchasesCommon.APP_USER_ID_STORAGE_KEY,
            this.purchases.getAppUserId(),
          );
        }
      } catch (error) {
        Logger.warn(`Could not persist the user ID on logIn: ${error}`);
      }
      return {
        customerInfo: mapCustomerInfo(customerInfo),
        created: wasCreated,
      };
    } catch (error) {
      this.handleError(error);
    }
  }

  public async logOut(): Promise<Record<string, unknown>> {
    try {
      const appUserId = Purchases.generateRevenueCatAnonymousAppUserId();
      try {
        if (typeof localStorage !== 'undefined') {
          localStorage.setItem(PurchasesCommon.APP_USER_ID_STORAGE_KEY, appUserId);
        }
      } catch (error) {
        Logger.warn(`Could not persist the anonymous user ID on logOut: ${error}`);
      }
      const customerInfo = await this.purchases.changeUser(appUserId);
      return mapCustomerInfo(customerInfo);
    } catch (error) {
      this.handleError(error);
    }
  }

  public async close(): Promise<void> {
    try {
      this.purchases.close();
    } catch (error) {
      this.handleError(error);
    }
  }

  public async purchasePackage(purchaseParams: {
    packageIdentifier: string;
    presentedOfferingContext: Record<string, unknown>;
    currency?: string;
    optionIdentifier?: string;
    customerEmail?: string;
    selectedLocale?: string;
    defaultLocale?: string;
    productChangeInfo?: {
      subscriptionId?: string;
      productIdentifier?: string;
      subscriberToken?: string;
    } | null;
  }): Promise<Record<string, unknown>> {
    try {
      const productChangeInfo = this.webProductChangeForPurchase(purchaseParams.productChangeInfo);
      const nativePurchaseParams: PurchaseParams =
        await this.createNativePurchaseParams(purchaseParams);
      const purchaseResult: PurchaseResult = await this.purchases.purchase(
        productChangeInfo
          ? Object.assign(nativePurchaseParams, { productChangeInfo })
          : nativePurchaseParams,
      );
      return mapPurchaseResult(purchaseResult);
    } catch (error) {
      this.handleError(error);
    }
  }

  /**
   * @internal
   */
  public async _purchaseSimulatedStorePackage(purchaseParams: {
    packageIdentifier: string;
    presentedOfferingContext: Record<string, unknown>;
    currency?: string;
  }): Promise<Record<string, unknown>> {
    try {
      const nativePurchaseParams: PurchaseParams =
        await this.createNativePurchaseParams(purchaseParams);
      const product = nativePurchaseParams.rcPackage.product;
      // @ts-expect-error using an internal method
      const purchaseResult = await this.purchases._postSimulatedStoreReceipt(product);
      return mapPurchaseResult(purchaseResult);
    } catch (error) {
      this.handleError(error);
    }
  }

  public async getVirtualCurrencies(): Promise<Record<string, unknown>> {
    try {
      const virtualCurrencies = await this.purchases.getVirtualCurrencies();
      return mapVirtualCurrencies(virtualCurrencies);
    } catch (error) {
      this.handleError(error);
    }
  }

  public invalidateVirtualCurrenciesCache(): void {
    this.purchases.invalidateVirtualCurrenciesCache();
  }

  public getCachedVirtualCurrencies(): Record<string, unknown> | null {
    const virtualCurrencies = this.purchases.getCachedVirtualCurrencies();
    return virtualCurrencies ? mapVirtualCurrencies(virtualCurrencies) : null;
  }

  public async presentPaywall(params?: {
    requiredEntitlementIdentifier?: string;
    offeringIdentifier?: string;
    presentedOfferingContext?: Record<string, unknown>;
    customerEmail?: string;
    onInteraction?: (event: PaywallInteractionEvent) => void;
    onFlowEvent?: (event: FlowEvent) => void;
  }): Promise<string> {
    if (params?.requiredEntitlementIdentifier) {
      const customerInfo = await this.purchases.getCustomerInfo();
      if (customerInfo.entitlements.active[params.requiredEntitlementIdentifier]) {
        return 'NOT_PRESENTED';
      }
    }
    let offering: Offering | null = null;
    if (params?.offeringIdentifier) {
      const cachedOfferings = this.getLatestCachedOfferings();
      if (cachedOfferings?.all[params.offeringIdentifier]) {
        offering = cachedOfferings.all[params.offeringIdentifier];
      } else {
        const offerings = await this.fetchOfferings();
        this.setLatestCachedOfferings(offerings);
        offering = offerings.all[params.offeringIdentifier];
      }
      if (offering && params.presentedOfferingContext) {
        offering = this.applyPresentedOfferingContextToOffering(
          offering,
          params.presentedOfferingContext,
        );
      }
    }

    try {
      await this.purchases.presentPaywall({
        offering: offering ? offering : undefined,
        customerEmail: params?.customerEmail,
        listener:
          params?.onInteraction || params?.onFlowEvent
            ? { onInteraction: params.onInteraction, onFlowEvent: params.onFlowEvent }
            : undefined,
      });
      return 'PURCHASED';
    } catch (e) {
      if (e instanceof PurchasesError && e.errorCode == ErrorCode.UserCancelledError) {
        return 'USER_CANCELLED';
      } else if (e instanceof PurchasesError) {
        Logger.error(
          `Error presenting paywall: ${e.message}. Underlying error: ${e.underlyingErrorMessage}`,
        );
        return 'ERROR';
      } else {
        Logger.error(String(e));
        return 'ERROR';
      }
    }
  }

  private applyPresentedOfferingContextToOffering(
    offering: Offering,
    presentedOfferingContext: Record<string, unknown>,
  ): Offering {
    const offeringIdentifier = presentedOfferingContext['offeringIdentifier'] as string | undefined;
    if (!offeringIdentifier) {
      Logger.error(
        'No offering identifier in presentedOfferingContext, returning original offering',
      );
      return offering;
    }
    if (offeringIdentifier !== offering.identifier) {
      Logger.error(
        'Offering identifier in presentedOfferingContext does not match offering identifier, returning original offering',
      );
      return offering;
    }
    const presentedOfferingContextObj = this.calculatePresentedOfferingContext(
      offeringIdentifier,
      presentedOfferingContext,
    );

    const updatePackage = (pkg: Package): Package => {
      const product = {
        ...pkg.product,
        presentedOfferingContext: presentedOfferingContextObj,
      };

      return {
        ...pkg,
        product,
        webBillingProduct: product,
        rcBillingProduct: product,
      };
    };

    const updatedPackages = offering.availablePackages.map(updatePackage);

    const updatedPackagesById: Record<string, Package> = {};
    for (const [key, pkg] of Object.entries(offering.packagesById)) {
      updatedPackagesById[key] = updatePackage(pkg);
    }

    return {
      ...offering,
      availablePackages: updatedPackages,
      packagesById: updatedPackagesById,
      lifetime: offering.lifetime ? updatePackage(offering.lifetime) : null,
      annual: offering.annual ? updatePackage(offering.annual) : null,
      sixMonth: offering.sixMonth ? updatePackage(offering.sixMonth) : null,
      threeMonth: offering.threeMonth ? updatePackage(offering.threeMonth) : null,
      twoMonth: offering.twoMonth ? updatePackage(offering.twoMonth) : null,
      monthly: offering.monthly ? updatePackage(offering.monthly) : null,
      weekly: offering.weekly ? updatePackage(offering.weekly) : null,
    };
  }

  private calculatePresentedOfferingContext(
    offeringIdentifier: string,
    presentedOfferingContext: Record<string, unknown>,
  ): PresentedOfferingContext {
    const placementIdentifier =
      (presentedOfferingContext['placementIdentifier'] as string | undefined) ?? null;
    const targetingContext = presentedOfferingContext['targetingContext'] as
      Record<string, unknown> | undefined;
    let targetingContextObj: TargetingContext | null = null;
    if (targetingContext) {
      const targetingRevision = targetingContext['revision'] as number | undefined;
      const targetingRuleId = targetingContext['ruleId'] as string | undefined;
      if (targetingRevision !== undefined && targetingRuleId !== undefined) {
        targetingContextObj = {
          revision: targetingRevision,
          ruleId: targetingRuleId,
        };
      }
    }
    return {
      offeringIdentifier: offeringIdentifier,
      placementIdentifier: placementIdentifier,
      targetingContext: targetingContextObj,
    };
  }

  private async findPackageToPurchase(
    packageIdentifier: string,
    offeringIdentifier: string,
    currency?: string,
  ): Promise<Package> {
    let rcPackage = this.findCachedPackage(packageIdentifier, offeringIdentifier, currency);
    if (!rcPackage) {
      try {
        const offerings = await this.fetchOfferings(currency);
        this.setCachedOfferings(offerings, currency);
        const offering: Offering = offerings.all[offeringIdentifier];
        if (!offering) {
          const purchasesError = new PurchasesError(
            ErrorCode.PurchaseInvalidError,
            'Could not find offering with identifier: ' +
              offeringIdentifier +
              '. Found offering ids: ' +
              Object.keys(offerings.all).join(', '),
          );
          this.handleError(purchasesError);
        }
        rcPackage =
          offering.availablePackages.find(
            currentPackage => currentPackage.identifier === packageIdentifier,
          ) ?? null;
      } catch (error) {
        this.handleError(error);
      }
      if (!rcPackage) {
        const purchasesError = new PurchasesError(
          ErrorCode.PurchaseInvalidError,
          'Could not find package with id: ' +
            packageIdentifier +
            ' in offering with id: ' +
            offeringIdentifier,
        );
        this.handleError(purchasesError);
      }
    }

    return rcPackage;
  }

  private findCachedPackage(
    packageIdentifier: string,
    offeringIdentifier: string,
    currency: unknown,
  ): Package | null {
    const normalizedCurrency = this.normalizeCurrency(currency);
    const offering = this.getCachedOfferings(normalizedCurrency)?.all[offeringIdentifier];
    return (
      offering?.availablePackages.find(
        currentPackage =>
          currentPackage.identifier === packageIdentifier &&
          (normalizedCurrency === undefined ||
            currentPackage.product.currentPrice.currency === normalizedCurrency),
      ) ?? null
    );
  }

  private getCachedOfferings(currency?: unknown): Offerings | undefined {
    const normalizedCurrency = this.normalizeCurrency(currency);
    const offerings = this.offeringsCacheByCurrency.get(normalizedCurrency);
    if (offerings || normalizedCurrency === undefined) {
      return offerings;
    }
    return this.offeringsCacheByCurrency.get(undefined);
  }

  private getLatestCachedOfferings(): Offerings | undefined {
    return this.latestOfferingsCacheKey === null
      ? undefined
      : this.offeringsCacheByCurrency.get(this.latestOfferingsCacheKey);
  }

  private setLatestCachedOfferings(offerings: Offerings, currency?: unknown): void {
    const normalizedCurrency = this.normalizeCurrency(currency);
    this.setCachedOfferings(offerings, normalizedCurrency);
    this.latestOfferingsCacheKey = normalizedCurrency;
  }

  private setCachedOfferings(offerings: Offerings, currency?: unknown): void {
    this.offeringsCacheByCurrency.set(this.normalizeCurrency(currency), offerings);
  }

  private fetchOfferings(currency?: unknown): Promise<Offerings> {
    const normalizedCurrency = this.normalizeCurrency(currency);
    return this.purchases.getOfferings(
      normalizedCurrency === undefined ? undefined : { currency: normalizedCurrency },
    );
  }

  private normalizeCurrency(currency: unknown): string | undefined {
    if (currency == null) {
      return undefined;
    }
    if (typeof currency !== 'string') {
      throw new TypeError('Currency must be a string.');
    }
    return currency;
  }

  private async setReservedCustomerAttribute(
    reservedCustomerAttribute: ReservedCustomerAttribute,
    value: string | null,
  ): Promise<void> {
    try {
      await this.purchases.setAttributes({ [reservedCustomerAttribute]: value });
    } catch (error) {
      this.handleError(error);
    }
  }

  private webProductChangeForPurchase(value: unknown): WebProductChangeInfo | undefined {
    if (value == null) {
      return undefined;
    }
    const productChangeInfo = normalizeWebProductChangeInfo(value);
    if (!productChangeInfo) {
      this.handleError(
        new PurchasesError(
          ErrorCode.PurchaseInvalidError,
          'productChangeInfo needs a subscriptionId, productIdentifier, or subscriberToken.',
        ),
      );
    }
    if (!this.installedPurchasesJsSupportsProductChange()) {
      this.handleError(
        new PurchasesError(
          ErrorCode.ConfigurationError,
          'This version of purchases-js cannot change an existing subscription, so the purchase was not started.',
        ),
      );
    }
    return productChangeInfo;
  }

  /**
   * Product changes shipped in purchases-js 1.51.1. The published PurchaseParams
   * type still omits the field, so the mappings look for the runtime method
   * that applies it instead of trusting the .d.ts.
   */
  private installedPurchasesJsSupportsProductChange(): boolean {
    const purchasesPrototype = Purchases.prototype as unknown as {
      resolveProductChange?: unknown;
    };
    return typeof purchasesPrototype.resolveProductChange === 'function';
  }

  private async createNativePurchaseParams(purchaseParams: {
    packageIdentifier: string;
    presentedOfferingContext: Record<string, unknown>;
    currency?: string;
    optionIdentifier?: string;
    customerEmail?: string;
    selectedLocale?: string;
    defaultLocale?: string;
    isSimulatedStoreProduct?: boolean;
  }): Promise<PurchaseParams> {
    const presentedOfferingIdentifier =
      purchaseParams.presentedOfferingContext['offeringIdentifier'];
    if (!presentedOfferingIdentifier || typeof presentedOfferingIdentifier !== 'string') {
      const purchasesError = new PurchasesError(
        ErrorCode.PurchaseInvalidError,
        'Need to provide a valid offering identifier',
      );
      this.handleError(purchasesError);
    }
    try {
      const rcPackage = await this.findPackageToPurchase(
        purchaseParams.packageIdentifier,
        presentedOfferingIdentifier,
        purchaseParams.currency,
      );
      let nativePurchaseOption: PurchaseOption | null = null;
      if (purchaseParams.optionIdentifier) {
        const product = rcPackage.product;
        const option = product.subscriptionOptions[purchaseParams.optionIdentifier];
        if (!option) {
          const purchasesError = new PurchasesError(
            ErrorCode.PurchaseInvalidError,
            'Could not find option with id: ' +
              purchaseParams.optionIdentifier +
              ' in package with id: ' +
              purchaseParams.packageIdentifier,
          );
          this.handleError(purchasesError);
        }
        nativePurchaseOption = option;
      }
      return {
        rcPackage: rcPackage,
        purchaseOption: nativePurchaseOption,
        customerEmail: purchaseParams.customerEmail,
        selectedLocale: purchaseParams.selectedLocale || navigator?.language,
        defaultLocale: purchaseParams.defaultLocale,
      } as PurchaseParams;
    } catch (error) {
      this.handleError(error);
    }
  }

  private handleError(error: unknown): never {
    if (error instanceof PurchasesError) {
      throw mapPurchasesError(error);
    }
    throw error;
  }
}
