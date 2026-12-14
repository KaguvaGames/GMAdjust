// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName};
import ${YYAndroidPackageName}.GMExtWire.GMFunction;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.enums.*;
import ${YYAndroidPackageName}.records.*;

import java.util.Optional;
import java.util.List;

public interface GMAdjustInterface {
    public boolean adjust_is_supported();
    public String adjust_get_version();
    public String adjust_get_last_error();
    public AdjustStatus adjust_init(AdjustConfig config);
    public boolean adjust_is_initialized();
    public void adjust_shutdown();
    public AdjustStatus adjust_set_attribution_listener(GMFunction callback);
    public AdjustStatus adjust_set_event_listener(GMFunction callback);
    public AdjustStatus adjust_set_session_listener(GMFunction callback);
    public AdjustStatus adjust_set_deferred_deeplink_listener(GMFunction callback);
    public AdjustStatus adjust_set_deeplink_listener(GMFunction callback);
    public AdjustStatus adjust_set_skan_listener(GMFunction callback);
    public AdjustStatus adjust_set_remote_trigger_listener(GMFunction callback);
    public AdjustStatus adjust_set_third_party_sharing_listener(GMFunction callback);
    public AdjustStatus adjust_remove_listener(AdjustListener listener);
    public AdjustStatus adjust_track_event(AdjustEvent event);
    public AdjustStatus adjust_track_ad_revenue(AdjustAdRevenue ad_revenue);
    public AdjustStatus adjust_track_subscription(AdjustSubscription subscription);
    public AdjustStatus adjust_verify_purchase(AdjustPurchase purchase, GMFunction callback);
    public AdjustStatus adjust_verify_and_track_purchase(AdjustEvent event, GMFunction callback);
    public AdjustStatus adjust_add_global_callback_parameter(String key, String value);
    public AdjustStatus adjust_remove_global_callback_parameter(String key);
    public AdjustStatus adjust_remove_global_callback_parameters();
    public AdjustStatus adjust_add_global_partner_parameter(String key, String value);
    public AdjustStatus adjust_remove_global_partner_parameter(String key);
    public AdjustStatus adjust_remove_global_partner_parameters();
    public AdjustStatus adjust_enable();
    public AdjustStatus adjust_disable();
    public AdjustStatus adjust_is_enabled(GMFunction callback);
    public AdjustStatus adjust_switch_to_offline_mode();
    public AdjustStatus adjust_switch_back_to_online_mode();
    public AdjustStatus adjust_gdpr_forget_me();
    public AdjustStatus adjust_track_third_party_sharing(AdjustThirdPartySharing sharing);
    public AdjustStatus adjust_set_google_dma_consent(boolean eea, boolean ad_personalization, boolean ad_user_data);
    public AdjustStatus adjust_track_measurement_consent(boolean enabled);
    public AdjustStatus adjust_set_push_token(String token);
    public AdjustStatus adjust_set_referrer(String referrer);
    public AdjustStatus adjust_end_first_session_delay();
    public AdjustStatus adjust_set_coppa_compliance_in_delay(boolean enabled);
    public AdjustStatus adjust_set_play_store_kids_compliance_in_delay(boolean enabled);
    public AdjustStatus adjust_set_external_device_id_in_delay(String external_device_id);
    public AdjustStatus adjust_process_deeplink(String url, String referrer);
    public AdjustStatus adjust_process_and_resolve_deeplink(String url, GMFunction callback);
    public AdjustStatus adjust_get_last_deeplink(GMFunction callback);
    public AdjustStatus adjust_get_adid(GMFunction callback);
    public AdjustStatus adjust_get_attribution(GMFunction callback);
    public AdjustStatus adjust_get_advertising_id(GMFunction callback);
    public AdjustStatus adjust_get_vendor_id(GMFunction callback);
    public AdjustStatus adjust_get_sdk_version(GMFunction callback);
    public AdjustStatus adjust_request_tracking_authorization(GMFunction callback);
    public AdjustAttStatus adjust_get_tracking_authorization_status();
    public AdjustStatus adjust_update_skan_conversion_value(int conversion_value, String coarse_value, boolean lock_window, GMFunction callback);
}