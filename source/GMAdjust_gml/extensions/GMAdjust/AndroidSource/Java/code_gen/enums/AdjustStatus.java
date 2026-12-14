// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum AdjustStatus
{
    Ok((int)0),
    NotInitialized((int)-1),
    NotSupported((int)-2),
    InvalidArgument((int)-3),
    AlreadyInitialized((int)-4),
    NoActivity((int)-5),
    Busy((int)-6),
    SdkError((int)-100);

    private final int value;
    private AdjustStatus(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static AdjustStatus from(int v)
    {
        switch (v)
        {
            case 0:
                return AdjustStatus.Ok;
            case -1:
                return AdjustStatus.NotInitialized;
            case -2:
                return AdjustStatus.NotSupported;
            case -3:
                return AdjustStatus.InvalidArgument;
            case -4:
                return AdjustStatus.AlreadyInitialized;
            case -5:
                return AdjustStatus.NoActivity;
            case -6:
                return AdjustStatus.Busy;
            case -100:
                return AdjustStatus.SdkError;
            default:
                return null;
        }
    }
}