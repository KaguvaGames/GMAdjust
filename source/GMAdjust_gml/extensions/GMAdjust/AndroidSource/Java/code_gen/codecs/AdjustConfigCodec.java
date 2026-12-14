// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.records.*;

public final class AdjustConfigCodec {
    private AdjustConfigCodec()
    {
    }
    public static AdjustConfig read(ByteBuffer b)
    {
        String app_token = GMExtWire.readString(b);

        int environment = GMExtWire.readI32(b);

        java.util.Optional<Integer> log_level = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_log_level = GMExtWire.readI32(b);
            log_level = java.util.Optional.of(__opt_log_level);
        }

        java.util.Optional<Integer> url_strategy = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_url_strategy = GMExtWire.readI32(b);
            url_strategy = java.util.Optional.of(__opt_url_strategy);
        }

        java.util.Optional<String> default_tracker = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_default_tracker = GMExtWire.readString(b);
            default_tracker = java.util.Optional.of(__opt_default_tracker);
        }

        java.util.Optional<String> external_device_id = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_external_device_id = GMExtWire.readString(b);
            external_device_id = java.util.Optional.of(__opt_external_device_id);
        }

        java.util.Optional<Boolean> send_in_background = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_send_in_background = GMExtWire.readBool(b);
            send_in_background = java.util.Optional.of(__opt_send_in_background);
        }

        java.util.Optional<Boolean> cost_data_in_attribution = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_cost_data_in_attribution = GMExtWire.readBool(b);
            cost_data_in_attribution = java.util.Optional.of(__opt_cost_data_in_attribution);
        }

        java.util.Optional<Boolean> coppa_compliance = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_coppa_compliance = GMExtWire.readBool(b);
            coppa_compliance = java.util.Optional.of(__opt_coppa_compliance);
        }

        java.util.Optional<Boolean> play_store_kids_compliance = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_play_store_kids_compliance = GMExtWire.readBool(b);
            play_store_kids_compliance = java.util.Optional.of(__opt_play_store_kids_compliance);
        }

        java.util.Optional<Boolean> device_ids_reading_once = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_device_ids_reading_once = GMExtWire.readBool(b);
            device_ids_reading_once = java.util.Optional.of(__opt_device_ids_reading_once);
        }

        java.util.Optional<Boolean> first_session_delay = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_first_session_delay = GMExtWire.readBool(b);
            first_session_delay = java.util.Optional.of(__opt_first_session_delay);
        }

        java.util.Optional<Integer> event_deduplication_ids_max_size = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_event_deduplication_ids_max_size = GMExtWire.readI32(b);
            event_deduplication_ids_max_size = java.util.Optional.of(__opt_event_deduplication_ids_max_size);
        }

        java.util.Optional<Boolean> launch_deferred_deeplink = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_launch_deferred_deeplink = GMExtWire.readBool(b);
            launch_deferred_deeplink = java.util.Optional.of(__opt_launch_deferred_deeplink);
        }

        java.util.Optional<Boolean> process_deeplinks = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_process_deeplinks = GMExtWire.readBool(b);
            process_deeplinks = java.util.Optional.of(__opt_process_deeplinks);
        }

        java.util.Optional<String> store_name = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_store_name = GMExtWire.readString(b);
            store_name = java.util.Optional.of(__opt_store_name);
        }

        java.util.Optional<String> store_app_id = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_store_app_id = GMExtWire.readString(b);
            store_app_id = java.util.Optional.of(__opt_store_app_id);
        }

        java.util.Optional<String> fb_app_id = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_fb_app_id = GMExtWire.readString(b);
            fb_app_id = java.util.Optional.of(__opt_fb_app_id);
        }

        java.util.Optional<Boolean> preinstall_tracking = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_preinstall_tracking = GMExtWire.readBool(b);
            preinstall_tracking = java.util.Optional.of(__opt_preinstall_tracking);
        }

        java.util.Optional<Boolean> disable_idfa_reading = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_disable_idfa_reading = GMExtWire.readBool(b);
            disable_idfa_reading = java.util.Optional.of(__opt_disable_idfa_reading);
        }

        java.util.Optional<Boolean> disable_ad_services = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_disable_ad_services = GMExtWire.readBool(b);
            disable_ad_services = java.util.Optional.of(__opt_disable_ad_services);
        }

        java.util.Optional<Boolean> disable_skan_attribution = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_disable_skan_attribution = GMExtWire.readBool(b);
            disable_skan_attribution = java.util.Optional.of(__opt_disable_skan_attribution);
        }

        java.util.Optional<Boolean> link_me = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_link_me = GMExtWire.readBool(b);
            link_me = java.util.Optional.of(__opt_link_me);
        }

        java.util.Optional<Integer> att_consent_waiting_interval = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_att_consent_waiting_interval = GMExtWire.readI32(b);
            att_consent_waiting_interval = java.util.Optional.of(__opt_att_consent_waiting_interval);
        }

        java.util.Optional<Boolean> disable_att_usage = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_disable_att_usage = GMExtWire.readBool(b);
            disable_att_usage = java.util.Optional.of(__opt_disable_att_usage);
        }

        return new AdjustConfig(app_token, environment, log_level, url_strategy, default_tracker, external_device_id, send_in_background, cost_data_in_attribution, coppa_compliance, play_store_kids_compliance, device_ids_reading_once, first_session_delay, event_deduplication_ids_max_size, launch_deferred_deeplink, process_deeplinks, store_name, store_app_id, fb_app_id, preinstall_tracking, disable_idfa_reading, disable_ad_services, disable_skan_attribution, link_me, att_consent_waiting_interval, disable_att_usage);
    }

    public static void write(GMExtWire.IByteWriter b, AdjustConfig obj)
    {
        GMExtWire.writeString(b, obj.app_token());

        GMExtWire.writeI32(b, obj.environment());

        GMExtWire.writeBool(b, obj.log_level() != null && obj.log_level().isPresent());
        if (obj.log_level() != null && obj.log_level().isPresent())
        {
            GMExtWire.writeI32(b, obj.log_level().get());
        }

        GMExtWire.writeBool(b, obj.url_strategy() != null && obj.url_strategy().isPresent());
        if (obj.url_strategy() != null && obj.url_strategy().isPresent())
        {
            GMExtWire.writeI32(b, obj.url_strategy().get());
        }

        GMExtWire.writeBool(b, obj.default_tracker() != null && obj.default_tracker().isPresent());
        if (obj.default_tracker() != null && obj.default_tracker().isPresent())
        {
            GMExtWire.writeString(b, obj.default_tracker().get());
        }

        GMExtWire.writeBool(b, obj.external_device_id() != null && obj.external_device_id().isPresent());
        if (obj.external_device_id() != null && obj.external_device_id().isPresent())
        {
            GMExtWire.writeString(b, obj.external_device_id().get());
        }

        GMExtWire.writeBool(b, obj.send_in_background() != null && obj.send_in_background().isPresent());
        if (obj.send_in_background() != null && obj.send_in_background().isPresent())
        {
            GMExtWire.writeBool(b, obj.send_in_background().get());
        }

        GMExtWire.writeBool(b, obj.cost_data_in_attribution() != null && obj.cost_data_in_attribution().isPresent());
        if (obj.cost_data_in_attribution() != null && obj.cost_data_in_attribution().isPresent())
        {
            GMExtWire.writeBool(b, obj.cost_data_in_attribution().get());
        }

        GMExtWire.writeBool(b, obj.coppa_compliance() != null && obj.coppa_compliance().isPresent());
        if (obj.coppa_compliance() != null && obj.coppa_compliance().isPresent())
        {
            GMExtWire.writeBool(b, obj.coppa_compliance().get());
        }

        GMExtWire.writeBool(b, obj.play_store_kids_compliance() != null && obj.play_store_kids_compliance().isPresent());
        if (obj.play_store_kids_compliance() != null && obj.play_store_kids_compliance().isPresent())
        {
            GMExtWire.writeBool(b, obj.play_store_kids_compliance().get());
        }

        GMExtWire.writeBool(b, obj.device_ids_reading_once() != null && obj.device_ids_reading_once().isPresent());
        if (obj.device_ids_reading_once() != null && obj.device_ids_reading_once().isPresent())
        {
            GMExtWire.writeBool(b, obj.device_ids_reading_once().get());
        }

        GMExtWire.writeBool(b, obj.first_session_delay() != null && obj.first_session_delay().isPresent());
        if (obj.first_session_delay() != null && obj.first_session_delay().isPresent())
        {
            GMExtWire.writeBool(b, obj.first_session_delay().get());
        }

        GMExtWire.writeBool(b, obj.event_deduplication_ids_max_size() != null && obj.event_deduplication_ids_max_size().isPresent());
        if (obj.event_deduplication_ids_max_size() != null && obj.event_deduplication_ids_max_size().isPresent())
        {
            GMExtWire.writeI32(b, obj.event_deduplication_ids_max_size().get());
        }

        GMExtWire.writeBool(b, obj.launch_deferred_deeplink() != null && obj.launch_deferred_deeplink().isPresent());
        if (obj.launch_deferred_deeplink() != null && obj.launch_deferred_deeplink().isPresent())
        {
            GMExtWire.writeBool(b, obj.launch_deferred_deeplink().get());
        }

        GMExtWire.writeBool(b, obj.process_deeplinks() != null && obj.process_deeplinks().isPresent());
        if (obj.process_deeplinks() != null && obj.process_deeplinks().isPresent())
        {
            GMExtWire.writeBool(b, obj.process_deeplinks().get());
        }

        GMExtWire.writeBool(b, obj.store_name() != null && obj.store_name().isPresent());
        if (obj.store_name() != null && obj.store_name().isPresent())
        {
            GMExtWire.writeString(b, obj.store_name().get());
        }

        GMExtWire.writeBool(b, obj.store_app_id() != null && obj.store_app_id().isPresent());
        if (obj.store_app_id() != null && obj.store_app_id().isPresent())
        {
            GMExtWire.writeString(b, obj.store_app_id().get());
        }

        GMExtWire.writeBool(b, obj.fb_app_id() != null && obj.fb_app_id().isPresent());
        if (obj.fb_app_id() != null && obj.fb_app_id().isPresent())
        {
            GMExtWire.writeString(b, obj.fb_app_id().get());
        }

        GMExtWire.writeBool(b, obj.preinstall_tracking() != null && obj.preinstall_tracking().isPresent());
        if (obj.preinstall_tracking() != null && obj.preinstall_tracking().isPresent())
        {
            GMExtWire.writeBool(b, obj.preinstall_tracking().get());
        }

        GMExtWire.writeBool(b, obj.disable_idfa_reading() != null && obj.disable_idfa_reading().isPresent());
        if (obj.disable_idfa_reading() != null && obj.disable_idfa_reading().isPresent())
        {
            GMExtWire.writeBool(b, obj.disable_idfa_reading().get());
        }

        GMExtWire.writeBool(b, obj.disable_ad_services() != null && obj.disable_ad_services().isPresent());
        if (obj.disable_ad_services() != null && obj.disable_ad_services().isPresent())
        {
            GMExtWire.writeBool(b, obj.disable_ad_services().get());
        }

        GMExtWire.writeBool(b, obj.disable_skan_attribution() != null && obj.disable_skan_attribution().isPresent());
        if (obj.disable_skan_attribution() != null && obj.disable_skan_attribution().isPresent())
        {
            GMExtWire.writeBool(b, obj.disable_skan_attribution().get());
        }

        GMExtWire.writeBool(b, obj.link_me() != null && obj.link_me().isPresent());
        if (obj.link_me() != null && obj.link_me().isPresent())
        {
            GMExtWire.writeBool(b, obj.link_me().get());
        }

        GMExtWire.writeBool(b, obj.att_consent_waiting_interval() != null && obj.att_consent_waiting_interval().isPresent());
        if (obj.att_consent_waiting_interval() != null && obj.att_consent_waiting_interval().isPresent())
        {
            GMExtWire.writeI32(b, obj.att_consent_waiting_interval().get());
        }

        GMExtWire.writeBool(b, obj.disable_att_usage() != null && obj.disable_att_usage().isPresent());
        if (obj.disable_att_usage() != null && obj.disable_att_usage().isPresent())
        {
            GMExtWire.writeBool(b, obj.disable_att_usage().get());
        }

    }
}