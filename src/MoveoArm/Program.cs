using MoveoArm.MotorController;

namespace MoveoArm;

public static class Program
{
    public static async Task Main(string[] args)
    {
        Console.WriteLine("MoveoArm start");
        using var controller = new MotorController("COM3", 115200, debug: true);
        await controller.MoveToPositionAsync(1, 90);
        Console.WriteLine("Klaar");
    }
}
