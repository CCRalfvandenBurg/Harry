using System.Text.Json.Serialization;

namespace MoveoArm.Core.Models;

public sealed class MotorConfig
{
    [JsonPropertyName("id")] public int Id { get; init; }
    [JsonPropertyName("name")] public string Name { get; init; } = string.Empty;
    [JsonPropertyName("type")] public string Type { get; init; } = string.Empty; // MKS57D | MKS42
    [JsonPropertyName("steps_per_revolution")] public int StepsPerRevolution { get; init; }
    [JsonPropertyName("max_speed")] public int MaxSpeed { get; init; }
    [JsonPropertyName("acceleration")] public int Acceleration { get; init; }
    [JsonPropertyName("com_port")] public string ComPort { get; init; } = "COM3";
    [JsonPropertyName("baud_rate")] public int BaudRate { get; init; } = 115200;
}

public sealed class ProjectMotorConfig
{
    [JsonPropertyName("motors")] public List<MotorConfig> Motors { get; init; } = new();
}
