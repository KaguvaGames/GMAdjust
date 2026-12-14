// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;

public record AdjustConfig(String app_token, int environment, java.util.Optional<Integer> log_level, java.util.Optional<Integer> url_strategy, java.util.Optional<String> default_tracker, java.util.Optional<String> external_device_id, java.util.Optional<Boolean> send_in_background, java.util.Optional<Boolean> cost_data_in_attribution, java.util.Optional<Boolean> coppa_compliance, java.util.Optional<Boolean> play_store_kids_compliance, java.util.Optional<Boolean> device_ids_reading_once, java.util.Optional<Boolean> first_session_delay, java.util.Optional<Integer> event_deduplication_ids_max_size, java.util.Optional<Boolean> launch_deferred_deeplink, java.util.Optional<Boolean> process_deeplinks, java.util.Optional<String> store_name, java.util.Optional<String> store_app_id, java.util.Optional<String> fb_app_id, java.util.Optional<Boolean> preinstall_tracking, java.util.Optional<Boolean> disable_idfa_reading, java.util.Optional<Boolean> disable_ad_services, java.util.Optional<Boolean> disable_skan_attribution, java.util.Optional<Boolean> link_me, java.util.Optional<Integer> att_consent_waiting_interval, java.util.Optional<Boolean> disable_att_usage) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 0;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        AdjustConfigCodec.write(b, this);
    }
}
