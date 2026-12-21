import type { FlowEvent as PurchasesJsEvent } from '@revenuecat/purchases-js';
import type { FlowEvent as HybridEvent } from '../../typescript/src/flowEvent';

// Native SDKs also provide optional experiment fields, so compare the shared keys.
type Equals<A, B> =
  (<T>() => T extends A ? 1 : 2) extends <T>() => T extends B ? 1 : 2 ? true : false;
type Assert<T extends true> = T;
export type FlowEventParity = Assert<Equals<PurchasesJsEvent, Pick<HybridEvent, keyof PurchasesJsEvent>>>;
