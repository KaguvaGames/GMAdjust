// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import ${YYAndroidPackageName}.records.*;

public final class AdjustPurchaseCodec {
    private AdjustPurchaseCodec()
    {
    }
    public static AdjustPurchase read(ByteBuffer b)
    {
        String product_id = GMExtWire.readString(b);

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

        return new AdjustPurchase(product_id, transaction_id, purchase_token);
    }

    public static void write(GMExtWire.IByteWriter b, AdjustPurchase obj)
    {
        GMExtWire.writeString(b, obj.product_id());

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

    }
}