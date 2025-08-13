namespace MoveoArm.Core.Models;

public sealed class ArmConfig
{
    public string Name { get; init; } = "Bcn3d Moveo";
    public string Version { get; init; } = "1.0";

    public DimensionsConfig Dimensions { get; init; } = new();
    public LimitsConfig Limits { get; init; } = new();

    public double[] HomePosition { get; init; } = new double[] { 0, 0, 0 };
}

public sealed class DimensionsConfig
{
    public double BaseHeight { get; init; }
    public double[] ArmLengths { get; init; } = System.Array.Empty<double>();
    public double MaxReach { get; init; }
}

public sealed class LimitsConfig
{
    public double[] BaseRotation { get; init; } = new double[] { -180, 180 };
    public double[] ShoulderAngle { get; init; } = new double[] { -90, 90 };
    public double[] ElbowAngle { get; init; } = new double[] { -135, 135 };
}
