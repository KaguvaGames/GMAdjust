// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;
import java.util.List;

public record AdjustSubscription(double price, String currency, String transaction_id, java.util.Optional<String> product_id, java.util.Optional<String> signature, java.util.Optional<String> purchase_token, java.util.Optional<Double> purchase_time_ms, java.util.Optional<String> sales_region, java.util.Optional<java.util.List<String>> callback_params, java.util.Optional<java.util.List<String>> partner_params) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 5;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        AdjustSubscriptionCodec.write(b, this);
    }
}
