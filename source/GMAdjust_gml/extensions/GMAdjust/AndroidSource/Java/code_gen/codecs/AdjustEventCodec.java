// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class AdjustEventCodec {
    private AdjustEventCodec()
    {
    }
    public static AdjustEvent read(ByteBuffer b)
    {
        String event_token = GMExtWire.readString(b);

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

        java.util.Optional<String> deduplication_id = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_deduplication_id = GMExtWire.readString(b);
            deduplication_id = java.util.Optional.of(__opt_deduplication_id);
        }

        java.util.Optional<String> callback_id = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_callback_id = GMExtWire.readString(b);
            callback_id = java.util.Optional.of(__opt_callback_id);
        }

        java.util.Optional<String> product_id = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_product_id = GMExtWire.readString(b);
            product_id = java.util.Optional.of(__opt_product_id);
        }

        java.util.Optional<String> transaction_id = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_transaction_id = GMExtWire.readString(b);
            transaction_id = java.util.Optional.of(__opt_transaction_id);
        }

        java.util.Optional<String> purchase_token = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            String __opt_purchase_token = GMExtWire.readString(b);
            purchase_token = java.util.Optional.of(__opt_purchase_token);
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

        return new AdjustEvent(event_token, revenue, currency, deduplication_id, callback_id, product_id, transaction_id, purchase_token, callback_params, partner_params);
    }

    public static void write(GMExtWire.IByteWriter b, AdjustEvent obj)
    {
        GMExtWire.writeString(b, obj.event_token());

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

        GMExtWire.writeBool(b, obj.deduplication_id() != null && obj.deduplication_id().isPresent());
        if (obj.deduplication_id() != null && obj.deduplication_id().isPresent())
        {
            GMExtWire.writeString(b, obj.deduplication_id().get());
        }

        GMExtWire.writeBool(b, obj.callback_id() != null && obj.callback_id().isPresent());
        if (obj.callback_id() != null && obj.callback_id().isPresent())
        {
            GMExtWire.writeString(b, obj.callback_id().get());
        }

        GMExtWire.writeBool(b, obj.product_id() != null && obj.product_id().isPresent());
        if (obj.product_id() != null && obj.product_id().isPresent())
        {
            GMExtWire.writeString(b, obj.product_id().get());
        }

        GMExtWire.writeBool(b, obj.transaction_id() != null && obj.transaction_id().isPresent());
        if (obj.transaction_id() != null && obj.transaction_id().isPresent())
        {
            GMExtWire.writeString(b, obj.transaction_id().get());
        }

        GMExtWire.writeBool(b, obj.purchase_token() != null && obj.purchase_token().isPresent());
        if (obj.purchase_token() != null && obj.purchase_token().isPresent())
        {
            GMExtWire.writeString(b, obj.purchase_token().get());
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