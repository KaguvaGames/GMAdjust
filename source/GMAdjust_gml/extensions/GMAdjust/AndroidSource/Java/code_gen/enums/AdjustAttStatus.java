// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum AdjustAttStatus
{
    Unavailable((int)-1),
    NotDetermined((int)0),
    Restricted((int)1),
    Denied((int)2),
    Authorized((int)3);

    private final int value;
    private AdjustAttStatus(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static AdjustAttStatus from(int v)
    {
        switch (v)
        {
            case -1:
                return AdjustAttStatus.Unavailable;
            case 0:
                return AdjustAttStatus.NotDetermined;
            case 1:
                return AdjustAttStatus.Restricted;
            case 2:
                return AdjustAttStatus.Denied;
            case 3:
                return AdjustAttStatus.Authorized;
            default:
                return null;
        }
    }
}