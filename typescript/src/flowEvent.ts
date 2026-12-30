/**
 * A flow step event, a paywall lifecycle event or a control interaction, as passed to
 * `PaywallListener.onFlowEvent`. Keys that do not apply are omitted.
 *
 * A flow is the whole paywall experience, from one step to many. A paywall shown without a flow
 * reports only `paywall_impression`, `paywall_close` and `flow_component_interacted`.
 * @public
 */
export interface FlowEvent {
  /** One of {@link FLOW_EVENT_TYPES}. */
  readonly event_type: string;
  /**
   * A UUID string that identifies this event. A `flow_component_interacted` event and the
   * {@link PaywallInteractionEvent} for the same interaction have the same value.
   */
  readonly event_id?: string;
  readonly timestamp: number;
  readonly trace_id?: string;
  readonly flow_id?: string;
  readonly flow_name?: string;
  readonly step_id?: string;
  readonly step_type?: string;
  readonly screen_type?: readonly string[];
  readonly screen_name?: string;
  readonly locale?: string;
  readonly experiment_id?: string;
  readonly experiment_variant?: string;
  readonly from_step_id?: string;
  readonly to_step_id?: string;
  readonly entry_reason?: string;
  readonly is_first_step?: boolean;
  readonly is_last_step?: boolean;
  readonly paywall_id?: string;
  readonly offering_id?: string;
  readonly paywall_revision?: number;
  readonly session_id?: string;
  readonly display_mode?: string;
  readonly dark_mode?: boolean;
  readonly component_type?: string;
  readonly component_value?: string;
  readonly component_name?: string;
  readonly component_url?: string;
  readonly origin_index?: number;
  readonly destination_index?: number;
  readonly origin_context_name?: string;
  readonly destination_context_name?: string;
  readonly default_index?: number;
  readonly origin_package_id?: string;
  readonly destination_package_id?: string;
  readonly default_package_id?: string;
  readonly current_package_id?: string;
  readonly resulting_package_id?: string;
  readonly origin_product_id?: string;
  readonly destination_product_id?: string;
  readonly default_product_id?: string;
  readonly current_product_id?: string;
  readonly resulting_product_id?: string;
}

/**
 * Property keys for a {@link FlowEvent}.
 * @public
 */
export const FLOW_EVENT_KEYS = {
  EVENT_TYPE: "event_type",
  EVENT_ID: "event_id",
  TIMESTAMP: "timestamp",
  TRACE_ID: "trace_id",
  FLOW_ID: "flow_id",
  FLOW_NAME: "flow_name",
  STEP_ID: "step_id",
  STEP_TYPE: "step_type",
  SCREEN_TYPE: "screen_type",
  SCREEN_NAME: "screen_name",
  LOCALE: "locale",
  EXPERIMENT_ID: "experiment_id",
  EXPERIMENT_VARIANT: "experiment_variant",
  FROM_STEP_ID: "from_step_id",
  TO_STEP_ID: "to_step_id",
  ENTRY_REASON: "entry_reason",
  IS_FIRST_STEP: "is_first_step",
  IS_LAST_STEP: "is_last_step",
  PAYWALL_ID: "paywall_id",
  OFFERING_ID: "offering_id",
  PAYWALL_REVISION: "paywall_revision",
  SESSION_ID: "session_id",
  DISPLAY_MODE: "display_mode",
  DARK_MODE: "dark_mode",
  COMPONENT_TYPE: "component_type",
  COMPONENT_VALUE: "component_value",
  COMPONENT_NAME: "component_name",
  COMPONENT_URL: "component_url",
  ORIGIN_INDEX: "origin_index",
  DESTINATION_INDEX: "destination_index",
  ORIGIN_CONTEXT_NAME: "origin_context_name",
  DESTINATION_CONTEXT_NAME: "destination_context_name",
  DEFAULT_INDEX: "default_index",
  ORIGIN_PACKAGE_ID: "origin_package_id",
  DESTINATION_PACKAGE_ID: "destination_package_id",
  DEFAULT_PACKAGE_ID: "default_package_id",
  CURRENT_PACKAGE_ID: "current_package_id",
  RESULTING_PACKAGE_ID: "resulting_package_id",
  ORIGIN_PRODUCT_ID: "origin_product_id",
  DESTINATION_PRODUCT_ID: "destination_product_id",
  DEFAULT_PRODUCT_ID: "default_product_id",
  CURRENT_PRODUCT_ID: "current_product_id",
  RESULTING_PRODUCT_ID: "resulting_product_id",
} as const satisfies Record<string, keyof FlowEvent>;

/**
 * Known values of `event_type` in {@link FlowEvent}.
 * @public
 */
export const FLOW_EVENT_TYPES = {
  FLOW_STEP_STARTED: "flow_step_started",
  FLOW_STEP_COMPLETED: "flow_step_completed",
  FLOW_CLOSE: "flow_close",
  PAYWALL_IMPRESSION: "paywall_impression",
  PAYWALL_CLOSE: "paywall_close",
  FLOW_COMPONENT_INTERACTED: "flow_component_interacted",
} as const;
