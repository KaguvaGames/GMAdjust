// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;
import java.util.List;

public record AdjustAdRevenue(String source, java.util.Optional<Double> revenue, java.util.Optional<String> currency, java.util.Optional<Integer> ad_impressions_count, java.util.Optional<String> network, java.util.Optional<String> unit, java.util.Optional<String> placement, java.util.Optional<java.util.List<String>> callback_params, java.util.Optional<java.util.List<String>> partner_params) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 2;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        AdjustAdRevenueCodec.write(b, this);
    }
}
