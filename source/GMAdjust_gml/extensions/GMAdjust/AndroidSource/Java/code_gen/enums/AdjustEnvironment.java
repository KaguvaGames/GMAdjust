// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum AdjustEnvironment
{
    Sandbox((int)0),
    Production((int)1);

    private final int value;
    private AdjustEnvironment(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static AdjustEnvironment from(int v)
    {
        switch (v)
        {
            case 0:
                return AdjustEnvironment.Sandbox;
            case 1:
                return AdjustEnvironment.Production;
            default:
                return null;
        }
    }
}