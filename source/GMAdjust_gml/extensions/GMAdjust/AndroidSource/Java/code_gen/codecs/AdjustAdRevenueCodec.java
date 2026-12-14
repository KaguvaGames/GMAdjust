// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class AdjustAdRevenueCodec {
    private AdjustAdRevenueCodec()
    {
    }
    public static AdjustAdRevenue read(ByteBuffer b)
    {
        String source = GMExtWire.readString(b);

        java.util.Optional<Double> revenue = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_revenue = GMExtWire.readF64(b);
            revenue = java.util.Optional.of(__opt_revenue);
        }

        java.util.Optional<String> currency = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_currency = GMExtWire.readString(b);
            currency = java.util.Optional.of(__opt_currency);
        }

        java.util.Optional<Integer> ad_impressions_count = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            int __opt_ad_impressions_count = GMExtWire.readI32(b);
            ad_impressions_count = java.util.Optional.of(__opt_ad_impressions_count);
        }

        java.util.Optional<String> network = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_network = GMExtWire.readString(b);
            network = java.util.Optional.of(__opt_network);
        }

        java.util.Optional<String> unit = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_unit = GMExtWire.readString(b);
            unit = java.util.Optional.of(__opt_unit);
        }

        java.util.Optional<String> placement = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_placement = GMExtWire.readString(b);
            placement = java.util.Optional.of(__opt_placement);
        }

        java.util.Optional<java.util.List<String>> callback_params = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            java.util.List<String> __opt_callback_params = GMExtWire.readList(b, bb -> GMExtWire.readString(bb));
            callback_params = java.util.Optional.of(__opt_callback_params);
        }

        java.util.Optional<java.util.List<String>> partner_params = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            java.util.List<String> __opt_partner_params = GMExtWire.readList(b, bb -> GMExtWire.readString(bb));
            partner_params = java.util.Optional.of(__opt_partner_params);
        }

        return new AdjustAdRevenue(source, revenue, currency, ad_impressions_count, network, unit, placement, callback_params, partner_params);
    }

    public static void write(GMExtWire.IByteWriter b, AdjustAdRevenue obj)
    {
        GMExtWire.writeString(b, obj.source());

        GMExtWire.writeBool(b, obj.revenue() != null && obj.revenue().isPresent());
        if (obj.revenue() != null && obj.revenue().isPresent())
        {
            GMExtWire.writeF64(b, obj.revenue().get());
        }

        GMExtWire.writeBool(b, obj.currency() != null && obj.currency().isPresent());
        if (obj.currency() != null && obj.currency().isPresent())
        {
            GMExtWire.writeString(b, obj.currency().get());
        }

        GMExtWire.writeBool(b, obj.ad_impressions_count() != null && obj.ad_impressions_count().isPresent());
        if (obj.ad_impressions_count() != null && obj.ad_impressions_count().isPresent())
        {
            GMExtWire.writeI32(b, obj.ad_impressions_count().get());
        }

        GMExtWire.writeBool(b, obj.network() != null && obj.network().isPresent());
        if (obj.network() != null && obj.network().isPresent())
        {
            GMExtWire.writeString(b, obj.network().get());
        }

        GMExtWire.writeBool(b, obj.unit() != null && obj.unit().isPresent());
        if (obj.unit() != null && obj.unit().isPresent())
        {
            GMExtWire.writeString(b, obj.unit().get());
        }

        GMExtWire.writeBool(b, obj.placement() != null && obj.placement().isPresent());
        if (obj.placement() != null && obj.placement().isPresent())
        {
            GMExtWire.writeString(b, obj.placement().get());
        }

        GMExtWire.writeBool(b, obj.callback_params() != null && obj.callback_params().isPresent());
        if (obj.callback_params() != null && obj.callback_params().isPresent())
        {
            GMExtWire.writeList(b, obj.callback_params().get(), (bb, x) -> GMExtWire.writeString(bb, x));
        }

        GMExtWire.writeBool(b, obj.partner_params() != null && obj.partner_params().isPresent());
        if (obj.partner_params() != null && obj.partner_params().isPresent())
        {
            GMExtWire.writeList(b, obj.partner_params().get(), (bb, x) -> GMExtWire.writeString(bb, x));
        }

    }
}