using System.IO.Ports;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading.Tasks;

namespace MoveoArm.RS485Interface;

public sealed class SerialRs485Client : IDisposable
{
    private SerialPort? _serialPort;

    public bool IsOpen => _serialPort?.IsOpen == true;

    public void Open(string portName, int baudRate, bool enableRtsForDirection = false)
    {
        Close();
        var resolvedPort = ResolvePortName(portName);
        _serialPort = new SerialPort(resolvedPort, baudRate)
        {
            Parity = Parity.None,
            DataBits = 8,
            StopBits = StopBits.One,
            Handshake = Handshake.None,
            Encoding = Encoding.ASCII,
            NewLine = "\n",
            RtsEnable = enableRtsForDirection
        };
        _serialPort.Open();
    }

    private static string ResolvePortName(string port)
    {
        if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows)) return port;
        // Op Linux gebruiken we veelal /dev/ttyUSB0 of /dev/serial0
        if (port.StartsWith("/dev/")) return port;
        return "/dev/" + port; // laat de gebruiker 'ttyUSB0' of 'serial0' kunnen invullen
    }

    public void Write(byte[] data)
    {
        if (!IsOpen) throw new InvalidOperationException("Serial port is not open");
        _serialPort!.Write(data, 0, data.Length);
    }

    public void WriteLine(string line)
    {
        if (!IsOpen) throw new InvalidOperationException("Serial port is not open");
        _serialPort!.WriteLine(line);
    }

    public string? ReadLine(int timeoutMs = 500)
    {
        if (!IsOpen) throw new InvalidOperationException("Serial port is not open");
        _serialPort!.ReadTimeout = timeoutMs;
        try { return _serialPort.ReadLine(); }
        catch (TimeoutException) { return null; }
    }

    public Task FlushAsync()
    {
        _serialPort?.BaseStream.Flush();
        return Task.CompletedTask;
    }

    public void Close()
    {
        if (_serialPort != null)
        {
            try { if (_serialPort.IsOpen) _serialPort.Close(); }
            finally { _serialPort.Dispose(); _serialPort = null; }
        }
    }

    public void Dispose() => Close();
}
