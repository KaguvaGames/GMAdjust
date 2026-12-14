// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.records;

import ${YYAndroidPackageName}.GMExtWire;
import ${YYAndroidPackageName}.GMExtWire.GMValue;
import ${YYAndroidPackageName}.codecs.*;

import java.nio.ByteBuffer;
import java.util.Optional;
import java.util.List;

public record AdjustThirdPartySharing(java.util.Optional<Boolean> enabled, java.util.Optional<java.util.List<String>> granular_options, java.util.Optional<java.util.List<String>> partner_sharing_settings) implements GMExtWire.ITypedStruct
{
    public static final int CODEC_ID = 3;
    @Override
    public void encode(GMExtWire.IByteWriter b)
    {
        AdjustThirdPartySharingCodec.write(b, this);
    }
}
