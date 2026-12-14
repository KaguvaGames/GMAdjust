// ##### extgen :: Auto-generated file do not edit!! #####

package ${YYAndroidPackageName}.enums;

public enum AdjustUrlStrategy
{
    Default((int)0),
    India((int)1),
    China((int)2),
    Cn((int)3),
    DataResidencyEU((int)4),
    DataResidencyTR((int)5),
    DataResidencyUS((int)6);

    private final int value;
    private AdjustUrlStrategy(int v)
    {
        this.value = v;
    }
    public int value()
    {
        return this.value;
    }
    public static AdjustUrlStrategy from(int v)
    {
        switch (v)
        {
            case 0:
                return AdjustUrlStrategy.Default;
            case 1:
                return AdjustUrlStrategy.India;
            case 2:
                return AdjustUrlStrategy.China;
            case 3:
                return AdjustUrlStrategy.Cn;
            case 4:
                return AdjustUrlStrategy.DataResidencyEU;
            case 5:
                return AdjustUrlStrategy.DataResidencyTR;
            case 6:
                return AdjustUrlStrategy.DataResidencyUS;
            default:
                return null;
        }
    }
}