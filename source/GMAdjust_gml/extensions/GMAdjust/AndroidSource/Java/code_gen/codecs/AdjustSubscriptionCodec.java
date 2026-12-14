// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class AdjustSubscriptionCodec {
    private AdjustSubscriptionCodec()
    {
    }
    public static AdjustSubscription read(ByteBuffer b)
    {
        double price = GMExtWire.readF64(b);

        String currency = GMExtWire.readString(b);

        String transaction_id = GMExtWire.readString(b);

        java.util.Optional<String> product_id = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_product_id = GMExtWire.readString(b);
            product_id = java.util.Optional.of(__opt_product_id);
        }

        java.util.Optional<String> signature = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_signature = GMExtWire.readString(b);
            signature = java.util.Optional.of(__opt_signature);
        }

        java.util.Optional<String> purchase_token = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_purchase_token = GMExtWire.readString(b);
            purchase_token = java.util.Optional.of(__opt_purchase_token);
        }

        java.util.Optional<Double> purchase_time_ms = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            double __opt_purchase_time_ms = GMExtWire.readF64(b);
            purchase_time_ms = java.util.Optional.of(__opt_purchase_time_ms);
        }

        java.util.Optional<String> sales_region = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_sales_region = GMExtWire.readString(b);
            sales_region = java.util.Optional.of(__opt_sales_region);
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

        return new AdjustSubscription(price, currency, transaction_id, product_id, signature, purchase_token, purchase_time_ms, sales_region, callback_params, partner_params);
    }

    public static void write(GMExtWire.IByteWriter b, AdjustSubscription obj)
    {
        GMExtWire.writeF64(b, obj.price());

        GMExtWire.writeString(b, obj.currency());

        GMExtWire.writeString(b, obj.transaction_id());

        GMExtWire.writeBool(b, obj.product_id() != null && obj.product_id().isPresent());
        if (obj.product_id() != null && obj.product_id().isPresent())
        {
            GMExtWire.writeString(b, obj.product_id().get());
        }

        GMExtWire.writeBool(b, obj.signature() != null && obj.signature().isPresent());
        if (obj.signature() != null && obj.signature().isPresent())
        {
            GMExtWire.writeString(b, obj.signature().get());
        }

        GMExtWire.writeBool(b, obj.purchase_token() != null && obj.purchase_token().isPresent());
        if (obj.purchase_token() != null && obj.purchase_token().isPresent())
        {
            GMExtWire.writeString(b, obj.purchase_token().get());
        }

        GMExtWire.writeBool(b, obj.purchase_time_ms() != null && obj.purchase_time_ms().isPresent());
        if (obj.purchase_time_ms() != null && obj.purchase_time_ms().isPresent())
        {
            GMExtWire.writeF64(b, obj.purchase_time_ms().get());
        }

        GMExtWire.writeBool(b, obj.sales_region() != null && obj.sales_region().isPresent());
        if (obj.sales_region() != null && obj.sales_region().isPresent())
        {
            GMExtWire.writeString(b, obj.sales_region().get());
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