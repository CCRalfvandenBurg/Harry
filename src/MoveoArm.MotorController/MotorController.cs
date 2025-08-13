using System.Text.Json;
using MoveoArm.Core.Models;
using MoveoArm.RS485Interface;

namespace MoveoArm.MotorController;

public sealed class MotorController : IDisposable
{
    private readonly SerialRs485Client _client = new();
    private readonly bool _debug;

    public MotorController(string portName, int baudRate, bool debug = false, bool rtsDirection = false)
    {
        _debug = debug;
        _client.Open(portName, baudRate, enableRtsForDirection: rtsDirection);
    }

    public static (string Port, int Baud, bool Rts) LoadSerialFromConfig(string configPath)
    {
        var json = File.ReadAllText(configPath);
        var cfg = JsonSerializer.Deserialize<ProjectMotorConfig>(json) ?? new ProjectMotorConfig();
        var first = cfg.Motors.FirstOrDefault();
        if (first == null) throw new InvalidOperationException("Geen motorconfig gevonden");
        // Simpel: neem eerste motor als referentie voor seriële settings
        var rts = Environment.GetEnvironmentVariable("RS485_RTS_ENABLE") == "1";
        return (first.ComPort, first.BaudRate, rts);
    }

    public async Task MoveToPositionAsync(int motorId, int degrees)
    {
        var cmd = $"SET {motorId} {degrees}";
        if (_debug) Console.WriteLine($"> {cmd}");
        _client.WriteLine(cmd);
        await _client.FlushAsync();
        var resp = _client.ReadLine();
        if (_debug) Console.WriteLine($"< {resp}");
    }

    public void Dispose() => _client.Dispose();
}
