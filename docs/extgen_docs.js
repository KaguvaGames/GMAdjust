/**
 * @function_partial adjust_is_supported
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial adjust_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial adjust_get_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial adjust_init
 * @param {Struct.AdjustConfig} config
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_is_initialized
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial adjust_shutdown
 * @function_end
 */

/**
 * @function_partial adjust_set_attribution_listener
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_event_listener
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_session_listener
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_deferred_deeplink_listener
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_deeplink_listener
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_skan_listener
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_remote_trigger_listener
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_third_party_sharing_listener
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_remove_listener
 * @param {Enum.AdjustListener} listener
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_track_event
 * @param {Struct.AdjustEvent} event
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_track_ad_revenue
 * @param {Struct.AdjustAdRevenue} ad_revenue
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_track_subscription
 * @param {Struct.AdjustSubscription} subscription
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_verify_purchase
 * @param {Struct.AdjustPurchase} purchase
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_verify_and_track_purchase
 * @param {Struct.AdjustEvent} event
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_add_global_callback_parameter
 * @param {String} key
 * @param {String} value
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_remove_global_callback_parameter
 * @param {String} key
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_remove_global_callback_parameters
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_add_global_partner_parameter
 * @param {String} key
 * @param {String} value
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_remove_global_partner_parameter
 * @param {String} key
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_remove_global_partner_parameters
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_enable
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_disable
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_is_enabled
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_switch_to_offline_mode
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_switch_back_to_online_mode
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_gdpr_forget_me
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_track_third_party_sharing
 * @param {Struct.AdjustThirdPartySharing} sharing
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_google_dma_consent
 * @param {Bool} eea
 * @param {Bool} ad_personalization
 * @param {Bool} ad_user_data
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_track_measurement_consent
 * @param {Bool} enabled
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_push_token
 * @param {String} token
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_referrer
 * @param {String} referrer
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_end_first_session_delay
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_coppa_compliance_in_delay
 * @param {Bool} enabled
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_play_store_kids_compliance_in_delay
 * @param {Bool} enabled
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_set_external_device_id_in_delay
 * @param {String} external_device_id
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_process_deeplink
 * @param {String} url
 * @param {String} referrer
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_process_and_resolve_deeplink
 * @param {String} url
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_get_last_deeplink
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_get_adid
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_get_attribution
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_get_advertising_id
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_get_vendor_id
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_get_sdk_version
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_request_tracking_authorization
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @function_partial adjust_get_tracking_authorization_status
 * @returns {Enum.AdjustAttStatus}
 * @function_end
 */

/**
 * @function_partial adjust_update_skan_conversion_value
 * @param {Real} conversion_value
 * @param {String} coarse_value
 * @param {Bool} lock_window
 * @param {Function} callback
 * @returns {Enum.AdjustStatus}
 * @function_end
 */

/**
 * @struct_partial AdjustConfig
 * @member {String} app_token
 * @member {Real} environment
 * @member {Real} [log_level]
 * @member {Real} [url_strategy]
 * @member {String} [default_tracker]
 * @member {String} [external_device_id]
 * @member {Bool} [send_in_background]
 * @member {Bool} [cost_data_in_attribution]
 * @member {Bool} [coppa_compliance]
 * @member {Bool} [play_store_kids_compliance]
 * @member {Bool} [device_ids_reading_once]
 * @member {Bool} [first_session_delay]
 * @member {Real} [event_deduplication_ids_max_size]
 * @member {Bool} [launch_deferred_deeplink]
 * @member {Bool} [process_deeplinks]
 * @member {String} [store_name]
 * @member {String} [store_app_id]
 * @member {String} [fb_app_id]
 * @member {Bool} [preinstall_tracking]
 * @member {Bool} [disable_idfa_reading]
 * @member {Bool} [disable_ad_services]
 * @member {Bool} [disable_skan_attribution]
 * @member {Bool} [link_me]
 * @member {Real} [att_consent_waiting_interval]
 * @member {Bool} [disable_att_usage]
 * @struct_end
 */

/**
 * @struct_partial AdjustEvent
 * @member {String} event_token
 * @member {Real} [revenue]
 * @member {String} [currency]
 * @member {String} [deduplication_id]
 * @member {String} [callback_id]
 * @member {String} [product_id]
 * @member {String} [transaction_id]
 * @member {String} [purchase_token]
 * @member {Array[String]} [callback_params]
 * @member {Array[String]} [partner_params]
 * @struct_end
 */

/**
 * @struct_partial AdjustAdRevenue
 * @member {String} source
 * @member {Real} [revenue]
 * @member {String} [currency]
 * @member {Real} [ad_impressions_count]
 * @member {String} [network]
 * @member {String} [unit]
 * @member {String} [placement]
 * @member {Array[String]} [callback_params]
 * @member {Array[String]} [partner_params]
 * @struct_end
 */

/**
 * @struct_partial AdjustThirdPartySharing
 * @member {Bool} [enabled]
 * @member {Array[String]} [granular_options]
 * @member {Array[String]} [partner_sharing_settings]
 * @struct_end
 */

/**
 * @struct_partial AdjustPurchase
 * @member {String} product_id
 * @member {String} [transaction_id]
 * @member {String} [purchase_token]
 * @struct_end
 */

/**
 * @struct_partial AdjustSubscription
 * @member {Real} price
 * @member {String} currency
 * @member {String} transaction_id
 * @member {String} [product_id]
 * @member {String} [signature]
 * @member {String} [purchase_token]
 * @member {Real} [purchase_time_ms]
 * @member {String} [sales_region]
 * @member {Array[String]} [callback_params]
 * @member {Array[String]} [partner_params]
 * @struct_end
 */

/**
 * @enum_partial AdjustStatus
 * @member Ok
 * @member NotInitialized
 * @member NotSupported
 * @member InvalidArgument
 * @member AlreadyInitialized
 * @member NoActivity
 * @member Busy
 * @member SdkError
 * @enum_end
 */

/**
 * @enum_partial AdjustEnvironment
 * @member Sandbox
 * @member Production
 * @enum_end
 */

/**
 * @enum_partial AdjustLogLevel
 * @member Verbose
 * @member Debug
 * @member Info
 * @member Warn
 * @member Error
 * @member Assert
 * @member Suppress
 * @enum_end
 */

/**
 * @enum_partial AdjustUrlStrategy
 * @member Default
 * @member India
 * @member China
 * @member Cn
 * @member DataResidencyEU
 * @member DataResidencyTR
 * @member DataResidencyUS
 * @enum_end
 */

/**
 * @enum_partial AdjustAttStatus
 * @member Unavailable
 * @member NotDetermined
 * @member Restricted
 * @member Denied
 * @member Authorized
 * @enum_end
 */

/**
 * @enum_partial AdjustListener
 * @member Attribution
 * @member Event
 * @member Session
 * @member DeferredDeeplink
 * @member Deeplink
 * @member Skan
 * @member RemoteTrigger
 * @member ThirdPartySharing
 * @enum_end
 */

