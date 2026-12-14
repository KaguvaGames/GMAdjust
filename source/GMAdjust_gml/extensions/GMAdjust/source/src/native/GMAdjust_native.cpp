// GMAdjust desktop build (Windows, macOS, Linux): Adjust has no desktop SDK, so every function is a safe stub.
// Each call returns AdjustStatus::NotSupported (after the same argument checks a phone makes), and each one-shot
// callback is still called exactly once, on a later frame, with { success: false, status: NotSupported, ... } and
// every field its phone version sends, so game code takes the same paths it takes on a phone.
// Listeners are accepted and dropped (nothing is ever attributed on a desktop).

#include "GMAdjust_native.h"
#include "common/GMAdjust_common.h"

#include <string>
#include <utility>

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

namespace
{
#if defined(_WIN32)
    constexpr const char* kPlatform = "Windows";
#elif defined(__APPLE__)
    constexpr const char* kPlatform = "macOS";
#else
    constexpr const char* kPlatform = "Linux";
#endif

    std::string unsupported_text(const char* fn)
    {
        return std::string(fn) + ": Adjust is not available on " + kPlatform + " (Android, iOS and HTML5 only)";
    }

    AdjustStatus unsupported(const char* fn)
    {
        gmadj::set_last_error(unsupported_text(fn));
        return AdjustStatus::NotSupported;
    }

    AdjustStatus invalid(const char* fn, const char* what)
    {
        gmadj::set_last_error(std::string(fn) + ": " + what);
        return AdjustStatus::InvalidArgument;
    }

    // Calls the callback with `status` plus `extra` fields, and returns status
    template <typename Extra>
    AdjustStatus answer(AdjustStatus status, const std::string& message, const GMFunction& callback, Extra&& extra)
    {
        StructStream r = gmadj::fail_result((std::int32_t)status, message);
        extra(r);
        callback.call(r);
        return status;
    }

    template <typename Extra>
    AdjustStatus unsupported_cb(const char* fn, const GMFunction& callback, Extra&& extra)
    {
        return answer(AdjustStatus::NotSupported, unsupported_text(fn), callback, std::forward<Extra>(extra));
    }

    template <typename Extra>
    AdjustStatus invalid_cb(const char* fn, const char* what, const GMFunction& callback, Extra&& extra)
    {
        return answer(AdjustStatus::InvalidArgument, std::string(fn) + ": " + what, callback, std::forward<Extra>(extra));
    }

    void x_none(StructStream&) {}
    void x_url(StructStream& r) { r.add("url", std::string()); }
    void x_verify(StructStream& r)
    {
        r.add("verification_status", std::string("not_verified"));
        r.add("code", (std::int32_t)0);
        r.add("message", std::string());
    }

    bool whole_groups(const std::optional<std::vector<std::string>>& v, size_t n)
    {
        return !v || (v->size() % n) == 0;
    }
}

// ============================================================ setup

bool adjust_is_supported() { return false; }

std::string adjust_get_version() { return std::string("GMAdjust " GMADJUST_VERSION " (") + kPlatform + " stub)"; }

std::string adjust_get_last_error() { return gmadj::last_error(); }

AdjustStatus adjust_init(const AdjustConfig& config)
{
    const char* fn = "adjust_init";
    if (config.app_token.empty()) return invalid(fn, "app_token is empty");
    if (config.environment != (std::int32_t)AdjustEnvironment::Sandbox && config.environment != (std::int32_t)AdjustEnvironment::Production)
        return invalid(fn, "environment must be an AdjustEnvironment");
    if (config.log_level && (*config.log_level < 0 || *config.log_level > 6)) return invalid(fn, "log_level must be an AdjustLogLevel");
    if (config.url_strategy && (*config.url_strategy < 0 || *config.url_strategy > 6))
        return invalid(fn, "url_strategy must be an AdjustUrlStrategy");
    return unsupported(fn);
}

bool adjust_is_initialized() { return false; }

void adjust_shutdown() {}

// ============================================================ listeners

AdjustStatus adjust_set_attribution_listener(const GMFunction&) { return unsupported("adjust_set_attribution_listener"); }
AdjustStatus adjust_set_event_listener(const GMFunction&) { return unsupported("adjust_set_event_listener"); }
AdjustStatus adjust_set_session_listener(const GMFunction&) { return unsupported("adjust_set_session_listener"); }
AdjustStatus adjust_set_deferred_deeplink_listener(const GMFunction&) { return unsupported("adjust_set_deferred_deeplink_listener"); }
AdjustStatus adjust_set_deeplink_listener(const GMFunction&) { return unsupported("adjust_set_deeplink_listener"); }
AdjustStatus adjust_set_skan_listener(const GMFunction&) { return unsupported("adjust_set_skan_listener"); }
AdjustStatus adjust_set_remote_trigger_listener(const GMFunction&) { return unsupported("adjust_set_remote_trigger_listener"); }
AdjustStatus adjust_set_third_party_sharing_listener(const GMFunction&) { return unsupported("adjust_set_third_party_sharing_listener"); }

AdjustStatus adjust_remove_listener(AdjustListener listener)
{
    if ((std::int32_t)listener < 0 || (std::int32_t)listener > 7) return invalid("adjust_remove_listener", "listener must be an AdjustListener");
    return unsupported("adjust_remove_listener");
}

// ============================================================ tracking

AdjustStatus adjust_track_event(const AdjustEvent& e)
{
    const char* fn = "adjust_track_event";
    if (e.event_token.empty()) return invalid(fn, "event_token is empty");
    if (e.revenue && (!e.currency || e.currency->empty())) return invalid(fn, "revenue needs a currency");
    if (!whole_groups(e.callback_params, 2) || !whole_groups(e.partner_params, 2)) return invalid(fn, "params must be [key, value, ...] pairs");
    return unsupported(fn);
}

AdjustStatus adjust_track_ad_revenue(const AdjustAdRevenue& a)
{
    const char* fn = "adjust_track_ad_revenue";
    if (a.source.empty()) return invalid(fn, "source is empty");
    if (a.revenue && (!a.currency || a.currency->empty())) return invalid(fn, "revenue needs a currency");
    if (!whole_groups(a.callback_params, 2) || !whole_groups(a.partner_params, 2)) return invalid(fn, "params must be [key, value, ...] pairs");
    return unsupported(fn);
}

AdjustStatus adjust_track_subscription(const AdjustSubscription& s)
{
    const char* fn = "adjust_track_subscription";
    if (s.currency.empty() || s.transaction_id.empty()) return invalid(fn, "currency and transaction_id are required");
    if (!whole_groups(s.callback_params, 2) || !whole_groups(s.partner_params, 2)) return invalid(fn, "params must be [key, value, ...] pairs");
    return unsupported(fn);
}

AdjustStatus adjust_verify_purchase(const AdjustPurchase& p, const GMFunction& callback)
{
    const char* fn = "adjust_verify_purchase";
    if (p.product_id.empty()) return invalid_cb(fn, "product_id is empty", callback, x_verify);
    return unsupported_cb(fn, callback, x_verify);
}

AdjustStatus adjust_verify_and_track_purchase(const AdjustEvent& e, const GMFunction& callback)
{
    const char* fn = "adjust_verify_and_track_purchase";
    if (e.event_token.empty()) return invalid_cb(fn, "event_token is empty", callback, x_verify);
    return unsupported_cb(fn, callback, x_verify);
}

AdjustStatus adjust_add_global_callback_parameter(std::string_view key, std::string_view)
{
    if (key.empty()) return invalid("adjust_add_global_callback_parameter", "key is empty");
    return unsupported("adjust_add_global_callback_parameter");
}

AdjustStatus adjust_remove_global_callback_parameter(std::string_view key)
{
    if (key.empty()) return invalid("adjust_remove_global_callback_parameter", "key is empty");
    return unsupported("adjust_remove_global_callback_parameter");
}

AdjustStatus adjust_remove_global_callback_parameters() { return unsupported("adjust_remove_global_callback_parameters"); }

AdjustStatus adjust_add_global_partner_parameter(std::string_view key, std::string_view)
{
    if (key.empty()) return invalid("adjust_add_global_partner_parameter", "key is empty");
    return unsupported("adjust_add_global_partner_parameter");
}

AdjustStatus adjust_remove_global_partner_parameter(std::string_view key)
{
    if (key.empty()) return invalid("adjust_remove_global_partner_parameter", "key is empty");
    return unsupported("adjust_remove_global_partner_parameter");
}

AdjustStatus adjust_remove_global_partner_parameters() { return unsupported("adjust_remove_global_partner_parameters"); }

// ============================================================ state, privacy, consent

AdjustStatus adjust_enable() { return unsupported("adjust_enable"); }
AdjustStatus adjust_disable() { return unsupported("adjust_disable"); }

AdjustStatus adjust_is_enabled(const GMFunction& callback)
{
    return unsupported_cb("adjust_is_enabled", callback, [](StructStream& r) { r.add("enabled", false); });
}

AdjustStatus adjust_switch_to_offline_mode() { return unsupported("adjust_switch_to_offline_mode"); }
AdjustStatus adjust_switch_back_to_online_mode() { return unsupported("adjust_switch_back_to_online_mode"); }
AdjustStatus adjust_gdpr_forget_me() { return unsupported("adjust_gdpr_forget_me"); }

AdjustStatus adjust_track_third_party_sharing(const AdjustThirdPartySharing& s)
{
    const char* fn = "adjust_track_third_party_sharing";
    if (!whole_groups(s.granular_options, 3) || !whole_groups(s.partner_sharing_settings, 3))
        return invalid(fn, "granular_options / partner_sharing_settings must be [partner, key, value, ...] triples");
    return unsupported(fn);
}

AdjustStatus adjust_set_google_dma_consent(bool, bool, bool) { return unsupported("adjust_set_google_dma_consent"); }
AdjustStatus adjust_track_measurement_consent(bool) { return unsupported("adjust_track_measurement_consent"); }

AdjustStatus adjust_set_push_token(std::string_view token)
{
    if (token.empty()) return invalid("adjust_set_push_token", "token is empty");
    return unsupported("adjust_set_push_token");
}

AdjustStatus adjust_set_referrer(std::string_view referrer)
{
    if (referrer.empty()) return invalid("adjust_set_referrer", "referrer is empty");
    return unsupported("adjust_set_referrer");
}

AdjustStatus adjust_end_first_session_delay() { return unsupported("adjust_end_first_session_delay"); }
AdjustStatus adjust_set_coppa_compliance_in_delay(bool) { return unsupported("adjust_set_coppa_compliance_in_delay"); }
AdjustStatus adjust_set_play_store_kids_compliance_in_delay(bool) { return unsupported("adjust_set_play_store_kids_compliance_in_delay"); }
AdjustStatus adjust_set_external_device_id_in_delay(std::string_view) { return unsupported("adjust_set_external_device_id_in_delay"); }

// ============================================================ deep links

AdjustStatus adjust_process_deeplink(std::string_view url, std::string_view)
{
    if (url.empty()) return invalid("adjust_process_deeplink", "url is empty");
    return unsupported("adjust_process_deeplink");
}

AdjustStatus adjust_process_and_resolve_deeplink(std::string_view url, const GMFunction& callback)
{
    const char* fn = "adjust_process_and_resolve_deeplink";
    if (url.empty()) return invalid_cb(fn, "url is empty", callback, x_url);
    return unsupported_cb(fn, callback, x_url);
}

AdjustStatus adjust_get_last_deeplink(const GMFunction& callback) { return unsupported_cb("adjust_get_last_deeplink", callback, x_url); }

// ============================================================ ids

AdjustStatus adjust_get_adid(const GMFunction& callback)
{
    return unsupported_cb("adjust_get_adid", callback, [](StructStream& r) { r.add("adid", std::string()); });
}

AdjustStatus adjust_get_attribution(const GMFunction& callback)
{
    return unsupported_cb("adjust_get_attribution", callback, [](StructStream& r) { gmadj::add_undefined(r, "attribution"); });
}

AdjustStatus adjust_get_advertising_id(const GMFunction& callback)
{
    return unsupported_cb("adjust_get_advertising_id", callback, [](StructStream& r) { r.add("advertising_id", std::string()); });
}

AdjustStatus adjust_get_vendor_id(const GMFunction& callback)
{
    return unsupported_cb("adjust_get_vendor_id", callback, [](StructStream& r) { r.add("vendor_id", std::string()); });
}

AdjustStatus adjust_get_sdk_version(const GMFunction& callback)
{
    return unsupported_cb("adjust_get_sdk_version", callback, [](StructStream& r) { r.add("sdk_version", std::string()); });
}

// ============================================================ iOS: ATT, SKAdNetwork

AdjustStatus adjust_request_tracking_authorization(const GMFunction& callback)
{
    return unsupported_cb("adjust_request_tracking_authorization", callback,
                          [](StructStream& r) { r.add("att_status", (std::int32_t)AdjustAttStatus::Unavailable); });
}

AdjustAttStatus adjust_get_tracking_authorization_status() { return AdjustAttStatus::Unavailable; }

AdjustStatus adjust_update_skan_conversion_value(std::int32_t conversion_value, std::string_view, bool, const GMFunction& callback)
{
    const char* fn = "adjust_update_skan_conversion_value";
    if (conversion_value < 0 || conversion_value > 63) return invalid_cb(fn, "conversion_value must be 0-63", callback, x_none);
    return unsupported_cb(fn, callback, x_none);
}
