// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum AdjustListener
{
    Attribution((int)0),
    Event((int)1),
    Session((int)2),
    DeferredDeeplink((int)3),
    Deeplink((int)4),
    Skan((int)5),
    RemoteTrigger((int)6),
    ThirdPartySharing((int)7);

    private final int value;
    private AdjustListener(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static AdjustListener from(int v)
    {
        switch (v)
        {
            case 0:
                return AdjustListener.Attribution;
            case 1:
                return AdjustListener.Event;
            case 2:
                return AdjustListener.Session;
            case 3:
                return AdjustListener.DeferredDeeplink;
            case 4:
                return AdjustListener.Deeplink;
            case 5:
                return AdjustListener.Skan;
            case 6:
                return AdjustListener.RemoteTrigger;
            case 7:
                return AdjustListener.ThirdPartySharing;
            default:
                return null;
        }
    }
}