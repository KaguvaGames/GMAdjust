// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#import <Foundation/Foundation.h>

#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class AdjustStatus : std::int32_t
    {
        Ok = 0,
        NotInitialized = -1,
        NotSupported = -2,
        InvalidArgument = -3,
        AlreadyInitialized = -4,
        NoActivity = -5,
        Busy = -6,
        SdkError = -100
    };

    enum class AdjustEnvironment : std::int32_t
    {
        Sandbox = 0,
        Production = 1
    };

    enum class AdjustLogLevel : std::int32_t
    {
        Verbose = 0,
        Debug = 1,
        Info = 2,
        Warn = 3,
        Error = 4,
        Assert = 5,
        Suppress = 6
    };

    enum class AdjustUrlStrategy : std::int32_t
    {
        Default = 0,
        India = 1,
        China = 2,
        Cn = 3,
        DataResidencyEU = 4,
        DataResidencyTR = 5,
        DataResidencyUS = 6
    };

    enum class AdjustAttStatus : std::int32_t
    {
        Unavailable = -1,
        NotDetermined = 0,
        Restricted = 1,
        Denied = 2,
        Authorized = 3
    };

    enum class AdjustListener : std::int32_t
    {
        Attribution = 0,
        Event = 1,
        Session = 2,
        DeferredDeeplink = 3,
        Deeplink = 4,
        Skan = 5,
        RemoteTrigger = 6,
        ThirdPartySharing = 7
    };

}


namespace gm_structs
{
    struct AdjustConfig;
    struct AdjustEvent;
    struct AdjustAdRevenue;
    struct AdjustThirdPartySharing;
    struct AdjustPurchase;
    struct AdjustSubscription;

    struct AdjustConfig
    {
        std::string app_token;
        std::int32_t environment;
        std::optional<std::int32_t> log_level;
        std::optional<std::int32_t> url_strategy;
        std::optional<std::string> default_tracker;
        std::optional<std::string> external_device_id;
        std::optional<bool> send_in_background;
        std::optional<bool> cost_data_in_attribution;
        std::optional<bool> coppa_compliance;
        std::optional<bool> play_store_kids_compliance;
        std::optional<bool> device_ids_reading_once;
        std::optional<bool> first_session_delay;
        std::optional<std::int32_t> event_deduplication_ids_max_size;
        std::optional<bool> launch_deferred_deeplink;
        std::optional<bool> process_deeplinks;
        std::optional<std::string> store_name;
        std::optional<std::string> store_app_id;
        std::optional<std::string> fb_app_id;
        std::optional<bool> preinstall_tracking;
        std::optional<bool> disable_idfa_reading;
        std::optional<bool> disable_ad_services;
        std::optional<bool> disable_skan_attribution;
        std::optional<bool> link_me;
        std::optional<std::int32_t> att_consent_waiting_interval;
        std::optional<bool> disable_att_usage;
    };

    struct AdjustEvent
    {
        std::string event_token;
        std::optional<double> revenue;
        std::optional<std::string> currency;
        std::optional<std::string> deduplication_id;
        std::optional<std::string> callback_id;
        std::optional<std::string> product_id;
        std::optional<std::string> transaction_id;
        std::optional<std::string> purchase_token;
        std::optional<std::vector<std::string>> callback_params;
        std::optional<std::vector<std::string>> partner_params;
    };

    struct AdjustAdRevenue
    {
        std::string source;
        std::optional<double> revenue;
        std::optional<std::string> currency;
        std::optional<std::int32_t> ad_impressions_count;
        std::optional<std::string> network;
        std::optional<std::string> unit;
        std::optional<std::string> placement;
        std::optional<std::vector<std::string>> callback_params;
        std::optional<std::vector<std::string>> partner_params;
    };

    struct AdjustThirdPartySharing
    {
        std::optional<bool> enabled;
        std::optional<std::vector<std::string>> granular_options;
        std::optional<std::vector<std::string>> partner_sharing_settings;
    };

    struct AdjustPurchase
    {
        std::string product_id;
        std::optional<std::string> transaction_id;
        std::optional<std::string> purchase_token;
    };

    struct AdjustSubscription
    {
        double price;
        std::string currency;
        std::string transaction_id;
        std::optional<std::string> product_id;
        std::optional<std::string> signature;
        std::optional<std::string> purchase_token;
        std::optional<double> purchase_time_ms;
        std::optional<std::string> sales_region;
        std::optional<std::vector<std::string>> callback_params;
        std::optional<std::vector<std::string>> partner_params;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::AdjustConfig>(gm::byteio::IByteWriter& _buf, const gm_structs::AdjustConfig& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.app_token);
        gm::wire::codec::writeValue(_buf, obj.environment);
        gm::wire::codec::writeValue(_buf, obj.log_level);
        gm::wire::codec::writeValue(_buf, obj.url_strategy);
        gm::wire::codec::writeValue(_buf, obj.default_tracker);
        gm::wire::codec::writeValue(_buf, obj.external_device_id);
        gm::wire::codec::writeValue(_buf, obj.send_in_background);
        gm::wire::codec::writeValue(_buf, obj.cost_data_in_attribution);
        gm::wire::codec::writeValue(_buf, obj.coppa_compliance);
        gm::wire::codec::writeValue(_buf, obj.play_store_kids_compliance);
        gm::wire::codec::writeValue(_buf, obj.device_ids_reading_once);
        gm::wire::codec::writeValue(_buf, obj.first_session_delay);
        gm::wire::codec::writeValue(_buf, obj.event_deduplication_ids_max_size);
        gm::wire::codec::writeValue(_buf, obj.launch_deferred_deeplink);
        gm::wire::codec::writeValue(_buf, obj.process_deeplinks);
        gm::wire::codec::writeValue(_buf, obj.store_name);
        gm::wire::codec::writeValue(_buf, obj.store_app_id);
        gm::wire::codec::writeValue(_buf, obj.fb_app_id);
        gm::wire::codec::writeValue(_buf, obj.preinstall_tracking);
        gm::wire::codec::writeValue(_buf, obj.disable_idfa_reading);
        gm::wire::codec::writeValue(_buf, obj.disable_ad_services);
        gm::wire::codec::writeValue(_buf, obj.disable_skan_attribution);
        gm::wire::codec::writeValue(_buf, obj.link_me);
        gm::wire::codec::writeValue(_buf, obj.att_consent_waiting_interval);
        gm::wire::codec::writeValue(_buf, obj.disable_att_usage);
    }

    template<>
    inline gm_structs::AdjustConfig readValue<gm_structs::AdjustConfig>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::AdjustConfig obj;
        obj.app_token = gm::wire::codec::readValue<std::string>(_buf);
        obj.environment = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.log_level = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.url_strategy = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.default_tracker = gm::wire::codec::readOptional<std::string>(_buf);
        obj.external_device_id = gm::wire::codec::readOptional<std::string>(_buf);
        obj.send_in_background = gm::wire::codec::readOptional<bool>(_buf);
        obj.cost_data_in_attribution = gm::wire::codec::readOptional<bool>(_buf);
        obj.coppa_compliance = gm::wire::codec::readOptional<bool>(_buf);
        obj.play_store_kids_compliance = gm::wire::codec::readOptional<bool>(_buf);
        obj.device_ids_reading_once = gm::wire::codec::readOptional<bool>(_buf);
        obj.first_session_delay = gm::wire::codec::readOptional<bool>(_buf);
        obj.event_deduplication_ids_max_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.launch_deferred_deeplink = gm::wire::codec::readOptional<bool>(_buf);
        obj.process_deeplinks = gm::wire::codec::readOptional<bool>(_buf);
        obj.store_name = gm::wire::codec::readOptional<std::string>(_buf);
        obj.store_app_id = gm::wire::codec::readOptional<std::string>(_buf);
        obj.fb_app_id = gm::wire::codec::readOptional<std::string>(_buf);
        obj.preinstall_tracking = gm::wire::codec::readOptional<bool>(_buf);
        obj.disable_idfa_reading = gm::wire::codec::readOptional<bool>(_buf);
        obj.disable_ad_services = gm::wire::codec::readOptional<bool>(_buf);
        obj.disable_skan_attribution = gm::wire::codec::readOptional<bool>(_buf);
        obj.link_me = gm::wire::codec::readOptional<bool>(_buf);
        obj.att_consent_waiting_interval = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.disable_att_usage = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::AdjustEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::AdjustEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.event_token);
        gm::wire::codec::writeValue(_buf, obj.revenue);
        gm::wire::codec::writeValue(_buf, obj.currency);
        gm::wire::codec::writeValue(_buf, obj.deduplication_id);
        gm::wire::codec::writeValue(_buf, obj.callback_id);
        gm::wire::codec::writeValue(_buf, obj.product_id);
        gm::wire::codec::writeValue(_buf, obj.transaction_id);
        gm::wire::codec::writeValue(_buf, obj.purchase_token);
        gm::wire::codec::writeValue(_buf, obj.callback_params);
        gm::wire::codec::writeValue(_buf, obj.partner_params);
    }

    template<>
    inline gm_structs::AdjustEvent readValue<gm_structs::AdjustEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::AdjustEvent obj;
        obj.event_token = gm::wire::codec::readValue<std::string>(_buf);
        obj.revenue = gm::wire::codec::readOptional<double>(_buf);
        obj.currency = gm::wire::codec::readOptional<std::string>(_buf);
        obj.deduplication_id = gm::wire::codec::readOptional<std::string>(_buf);
        obj.callback_id = gm::wire::codec::readOptional<std::string>(_buf);
        obj.product_id = gm::wire::codec::readOptional<std::string>(_buf);
        obj.transaction_id = gm::wire::codec::readOptional<std::string>(_buf);
        obj.purchase_token = gm::wire::codec::readOptional<std::string>(_buf);
        obj.callback_params = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.partner_params = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::AdjustAdRevenue>(gm::byteio::IByteWriter& _buf, const gm_structs::AdjustAdRevenue& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.source);
        gm::wire::codec::writeValue(_buf, obj.revenue);
        gm::wire::codec::writeValue(_buf, obj.currency);
        gm::wire::codec::writeValue(_buf, obj.ad_impressions_count);
        gm::wire::codec::writeValue(_buf, obj.network);
        gm::wire::codec::writeValue(_buf, obj.unit);
        gm::wire::codec::writeValue(_buf, obj.placement);
        gm::wire::codec::writeValue(_buf, obj.callback_params);
        gm::wire::codec::writeValue(_buf, obj.partner_params);
    }

    template<>
    inline gm_structs::AdjustAdRevenue readValue<gm_structs::AdjustAdRevenue>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::AdjustAdRevenue obj;
        obj.source = gm::wire::codec::readValue<std::string>(_buf);
        obj.revenue = gm::wire::codec::readOptional<double>(_buf);
        obj.currency = gm::wire::codec::readOptional<std::string>(_buf);
        obj.ad_impressions_count = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.network = gm::wire::codec::readOptional<std::string>(_buf);
        obj.unit = gm::wire::codec::readOptional<std::string>(_buf);
        obj.placement = gm::wire::codec::readOptional<std::string>(_buf);
        obj.callback_params = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.partner_params = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::AdjustThirdPartySharing>(gm::byteio::IByteWriter& _buf, const gm_structs::AdjustThirdPartySharing& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.enabled);
        gm::wire::codec::writeValue(_buf, obj.granular_options);
        gm::wire::codec::writeValue(_buf, obj.partner_sharing_settings);
    }

    template<>
    inline gm_structs::AdjustThirdPartySharing readValue<gm_structs::AdjustThirdPartySharing>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::AdjustThirdPartySharing obj;
        obj.enabled = gm::wire::codec::readOptional<bool>(_buf);
        obj.granular_options = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.partner_sharing_settings = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::AdjustPurchase>(gm::byteio::IByteWriter& _buf, const gm_structs::AdjustPurchase& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.product_id);
        gm::wire::codec::writeValue(_buf, obj.transaction_id);
        gm::wire::codec::writeValue(_buf, obj.purchase_token);
    }

    template<>
    inline gm_structs::AdjustPurchase readValue<gm_structs::AdjustPurchase>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::AdjustPurchase obj;
        obj.product_id = gm::wire::codec::readValue<std::string>(_buf);
        obj.transaction_id = gm::wire::codec::readOptional<std::string>(_buf);
        obj.purchase_token = gm::wire::codec::readOptional<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::AdjustSubscription>(gm::byteio::IByteWriter& _buf, const gm_structs::AdjustSubscription& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.price);
        gm::wire::codec::writeValue(_buf, obj.currency);
        gm::wire::codec::writeValue(_buf, obj.transaction_id);
        gm::wire::codec::writeValue(_buf, obj.product_id);
        gm::wire::codec::writeValue(_buf, obj.signature);
        gm::wire::codec::writeValue(_buf, obj.purchase_token);
        gm::wire::codec::writeValue(_buf, obj.purchase_time_ms);
        gm::wire::codec::writeValue(_buf, obj.sales_region);
        gm::wire::codec::writeValue(_buf, obj.callback_params);
        gm::wire::codec::writeValue(_buf, obj.partner_params);
    }

    template<>
    inline gm_structs::AdjustSubscription readValue<gm_structs::AdjustSubscription>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::AdjustSubscription obj;
        obj.price = gm::wire::codec::readValue<double>(_buf);
        obj.currency = gm::wire::codec::readValue<std::string>(_buf);
        obj.transaction_id = gm::wire::codec::readValue<std::string>(_buf);
        obj.product_id = gm::wire::codec::readOptional<std::string>(_buf);
        obj.signature = gm::wire::codec::readOptional<std::string>(_buf);
        obj.purchase_token = gm::wire::codec::readOptional<std::string>(_buf);
        obj.purchase_time_ms = gm::wire::codec::readOptional<double>(_buf);
        obj.sales_region = gm::wire::codec::readOptional<std::string>(_buf);
        obj.callback_params = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.partner_params = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::AdjustConfig>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::AdjustEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::AdjustAdRevenue>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::AdjustThirdPartySharing>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::AdjustPurchase>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::AdjustSubscription>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

}

@protocol GMAdjustInterface <NSObject>
- (bool)adjust_is_supported;
- (std::string)adjust_get_version;
- (std::string)adjust_get_last_error;
- (gm_enums::AdjustStatus)adjust_init:(const gm_structs::AdjustConfig&)config;
- (bool)adjust_is_initialized;
- (void)adjust_shutdown;
- (gm_enums::AdjustStatus)adjust_set_attribution_listener:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_set_event_listener:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_set_session_listener:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_set_deferred_deeplink_listener:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_set_deeplink_listener:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_set_skan_listener:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_set_remote_trigger_listener:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_set_third_party_sharing_listener:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_remove_listener:(gm_enums::AdjustListener)listener;
- (gm_enums::AdjustStatus)adjust_track_event:(const gm_structs::AdjustEvent&)event;
- (gm_enums::AdjustStatus)adjust_track_ad_revenue:(const gm_structs::AdjustAdRevenue&)ad_revenue;
- (gm_enums::AdjustStatus)adjust_track_subscription:(const gm_structs::AdjustSubscription&)subscription;
- (gm_enums::AdjustStatus)adjust_verify_purchase:(const gm_structs::AdjustPurchase&)purchase callback:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_verify_and_track_purchase:(const gm_structs::AdjustEvent&)event callback:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_add_global_callback_parameter:(std::string_view)key value:(std::string_view)value;
- (gm_enums::AdjustStatus)adjust_remove_global_callback_parameter:(std::string_view)key;
- (gm_enums::AdjustStatus)adjust_remove_global_callback_parameters;
- (gm_enums::AdjustStatus)adjust_add_global_partner_parameter:(std::string_view)key value:(std::string_view)value;
- (gm_enums::AdjustStatus)adjust_remove_global_partner_parameter:(std::string_view)key;
- (gm_enums::AdjustStatus)adjust_remove_global_partner_parameters;
- (gm_enums::AdjustStatus)adjust_enable;
- (gm_enums::AdjustStatus)adjust_disable;
- (gm_enums::AdjustStatus)adjust_is_enabled:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_switch_to_offline_mode;
- (gm_enums::AdjustStatus)adjust_switch_back_to_online_mode;
- (gm_enums::AdjustStatus)adjust_gdpr_forget_me;
- (gm_enums::AdjustStatus)adjust_track_third_party_sharing:(const gm_structs::AdjustThirdPartySharing&)sharing;
- (gm_enums::AdjustStatus)adjust_set_google_dma_consent:(bool)eea ad_personalization:(bool)ad_personalization ad_user_data:(bool)ad_user_data;
- (gm_enums::AdjustStatus)adjust_track_measurement_consent:(bool)enabled;
- (gm_enums::AdjustStatus)adjust_set_push_token:(std::string_view)token;
- (gm_enums::AdjustStatus)adjust_set_referrer:(std::string_view)referrer;
- (gm_enums::AdjustStatus)adjust_end_first_session_delay;
- (gm_enums::AdjustStatus)adjust_set_coppa_compliance_in_delay:(bool)enabled;
- (gm_enums::AdjustStatus)adjust_set_play_store_kids_compliance_in_delay:(bool)enabled;
- (gm_enums::AdjustStatus)adjust_set_external_device_id_in_delay:(std::string_view)external_device_id;
- (gm_enums::AdjustStatus)adjust_process_deeplink:(std::string_view)url referrer:(std::string_view)referrer;
- (gm_enums::AdjustStatus)adjust_process_and_resolve_deeplink:(std::string_view)url callback:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_get_last_deeplink:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_get_adid:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_get_attribution:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_get_advertising_id:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_get_vendor_id:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_get_sdk_version:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustStatus)adjust_request_tracking_authorization:(gm::wire::GMFunction)callback;
- (gm_enums::AdjustAttStatus)adjust_get_tracking_authorization_status;
- (gm_enums::AdjustStatus)adjust_update_skan_conversion_value:(std::int32_t)conversion_value coarse_value:(std::string_view)coarse_value lock_window:(bool)lock_window callback:(gm::wire::GMFunction)callback;
@end


@interface GMAdjustInternal : NSObject
- (double)__EXT_NATIVE__adjust_is_supported;
- (char*)__EXT_NATIVE__adjust_get_version;
- (char*)__EXT_NATIVE__adjust_get_last_error;
- (double)__EXT_NATIVE__adjust_init:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_is_initialized;
- (double)__EXT_NATIVE__adjust_shutdown;
- (double)__EXT_NATIVE__adjust_set_attribution_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_event_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_session_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_deferred_deeplink_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_deeplink_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_skan_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_remote_trigger_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_third_party_sharing_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_remove_listener:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_track_event:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_track_ad_revenue:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_track_subscription:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_verify_purchase:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_verify_and_track_purchase:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_add_global_callback_parameter:(char*)key arg1:(char*)value arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_remove_global_callback_parameter:(char*)key arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_remove_global_callback_parameters:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_add_global_partner_parameter:(char*)key arg1:(char*)value arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_remove_global_partner_parameter:(char*)key arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_remove_global_partner_parameters:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_enable:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_disable:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_is_enabled:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_switch_to_offline_mode:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_switch_back_to_online_mode:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_gdpr_forget_me:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_track_third_party_sharing:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_google_dma_consent:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_track_measurement_consent:(double)enabled arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_push_token:(char*)token arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_referrer:(char*)referrer arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_end_first_session_delay:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_coppa_compliance_in_delay:(double)enabled arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_play_store_kids_compliance_in_delay:(double)enabled arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_set_external_device_id_in_delay:(char*)external_device_id arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_process_deeplink:(char*)url arg1:(char*)referrer arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_process_and_resolve_deeplink:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_get_last_deeplink:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_get_adid:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_get_attribution:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_get_advertising_id:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_get_vendor_id:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_get_sdk_version:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_request_tracking_authorization:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_get_tracking_authorization_status:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__adjust_update_skan_conversion_value:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMAdjust_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
@end


