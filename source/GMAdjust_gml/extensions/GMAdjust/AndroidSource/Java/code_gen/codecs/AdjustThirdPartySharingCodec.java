// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.codecs;

import java.nio.ByteBuffer;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import java.util.Optional;
import java.util.List;
import ${YYAndroidPackageName}.records.*;

public final class AdjustThirdPartySharingCodec {
    private AdjustThirdPartySharingCodec()
    {
    }
    public static AdjustThirdPartySharing read(ByteBuffer b)
    {
        java.util.Optional<Boolean> enabled = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            boolean __opt_enabled = GMExtWire.readBool(b);
            enabled = java.util.Optional.of(__opt_enabled);
        }

        java.util.Optional<java.util.List<String>> granular_options = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            java.util.List<String> __opt_granular_options = GMExtWire.readList(b, bb -> GMExtWire.readString(bb));
            granular_options = java.util.Optional.of(__opt_granular_options);
        }

        java.util.Optional<java.util.List<String>> partner_sharing_settings = java.util.Optional.empty();
        if (GMExtWire.readBool(b))
        {
            java.util.List<String> __opt_partner_sharing_settings = GMExtWire.readList(b, bb -> GMExtWire.readString(bb));
            partner_sharing_settings = java.util.Optional.of(__opt_partner_sharing_settings);
        }

        return new AdjustThirdPartySharing(enabled, granular_options, partner_sharing_settings);
    }

    public static void write(GMExtWire.IByteWriter b, AdjustThirdPartySharing obj)
    {
        GMExtWire.writeBool(b, obj.enabled() != null && obj.enabled().isPresent());
        if (obj.enabled() != null && obj.enabled().isPresent())
        {
            GMExtWire.writeBool(b, obj.enabled().get());
        }

        GMExtWire.writeBool(b, obj.granular_options() != null && obj.granular_options().isPresent());
        if (obj.granular_options() != null && obj.granular_options().isPresent())
        {
            GMExtWire.writeList(b, obj.granular_options().get(), (bb, x) -> GMExtWire.writeString(bb, x));
        }

        GMExtWire.writeBool(b, obj.partner_sharing_settings() != null && obj.partner_sharing_settings().isPresent());
        if (obj.partner_sharing_settings() != null && obj.partner_sharing_settings().isPresent())
        {
            GMExtWire.writeList(b, obj.partner_sharing_settings().get(), (bb, x) -> GMExtWire.writeString(bb, x));
        }

    }
}