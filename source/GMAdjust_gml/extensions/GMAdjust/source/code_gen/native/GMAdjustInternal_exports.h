// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMAdjust_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

GMEXPORT double __EXT_NATIVE__adjust_is_supported();
GMEXPORT char* __EXT_NATIVE__adjust_get_version();
GMEXPORT char* __EXT_NATIVE__adjust_get_last_error();
GMEXPORT double __EXT_NATIVE__adjust_init(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_is_initialized();
GMEXPORT double __EXT_NATIVE__adjust_shutdown();
GMEXPORT double __EXT_NATIVE__adjust_set_attribution_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_event_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_session_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_deferred_deeplink_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_deeplink_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_skan_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_remote_trigger_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_third_party_sharing_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_remove_listener(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_track_event(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_track_ad_revenue(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_track_subscription(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_verify_purchase(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_verify_and_track_purchase(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_add_global_callback_parameter(char* key, char* value, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_remove_global_callback_parameter(char* key, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_remove_global_callback_parameters(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_add_global_partner_parameter(char* key, char* value, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_remove_global_partner_parameter(char* key, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_remove_global_partner_parameters(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_enable(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_disable(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_is_enabled(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_switch_to_offline_mode(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_switch_back_to_online_mode(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_gdpr_forget_me(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_track_third_party_sharing(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_google_dma_consent(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_track_measurement_consent(double enabled, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_push_token(char* token, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_referrer(char* referrer, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_end_first_session_delay(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_coppa_compliance_in_delay(double enabled, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_play_store_kids_compliance_in_delay(double enabled, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_set_external_device_id_in_delay(char* external_device_id, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_process_deeplink(char* url, char* referrer, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_process_and_resolve_deeplink(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_get_last_deeplink(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_get_adid(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_get_attribution(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_get_advertising_id(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_get_vendor_id(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_get_sdk_version(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_request_tracking_authorization(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_get_tracking_authorization_status(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__adjust_update_skan_conversion_value(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);

