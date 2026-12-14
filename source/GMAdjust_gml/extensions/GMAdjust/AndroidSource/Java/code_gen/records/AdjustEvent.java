// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;
import java.util.List;

public record AdjustEvent(String event_token, java.util.Optional<Double> revenue, java.util.Optional<String> currency, java.util.Optional<String> deduplication_id, java.util.Optional<String> callback_id, java.util.Optional<String> product_id, java.util.Optional<String> transaction_id, java.util.Optional<String> purchase_token, java.util.Optional<java.util.List<String>> callback_params, java.util.Optional<java.util.List<String>> partner_params) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 1;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        AdjustEventCodec.write(b, this);
    }
}
