const productChangeFields = ['subscriptionId', 'productIdentifier', 'subscriberToken'] as const;

type ProductChangeField = (typeof productChangeFields)[number];

export type WebProductChangeInfo = Partial<Record<ProductChangeField, string>>;

/**
 * Keeps the Web Billing fields purchases-js reads. Play replacement fields
 * and blank values are dropped so they are not sent as a product change.
 */
export function normalizeWebProductChangeInfo(value: unknown): WebProductChangeInfo | undefined {
  if (value == null || typeof value !== 'object' || Array.isArray(value)) {
    return undefined;
  }

  const record = value as Record<string, unknown>;
  const normalized: WebProductChangeInfo = {};
  for (const field of productChangeFields) {
    const raw = record[field];
    if (typeof raw !== 'string') {
      continue;
    }
    const trimmed = raw.trim();
    if (trimmed.length === 0) {
      continue;
    }
    normalized[field] = trimmed;
  }

  return Object.keys(normalized).length === 0 ? undefined : normalized;
}
