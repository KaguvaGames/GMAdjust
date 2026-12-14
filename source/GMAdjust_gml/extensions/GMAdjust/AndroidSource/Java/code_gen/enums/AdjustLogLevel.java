// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum AdjustLogLevel
{
    Verbose((int)0),
    Debug((int)1),
    Info((int)2),
    Warn((int)3),
    Error((int)4),
    Assert((int)5),
    Suppress((int)6);

    private final int value;
    private AdjustLogLevel(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static AdjustLogLevel from(int v)
    {
        switch (v)
        {
            case 0:
                return AdjustLogLevel.Verbose;
            case 1:
                return AdjustLogLevel.Debug;
            case 2:
                return AdjustLogLevel.Info;
            case 3:
                return AdjustLogLevel.Warn;
            case 4:
                return AdjustLogLevel.Error;
            case 5:
                return AdjustLogLevel.Assert;
            case 6:
                return AdjustLogLevel.Suppress;
            default:
                return null;
        }
    }
}