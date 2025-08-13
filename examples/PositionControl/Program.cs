using MoveoArm.MotorController;

Console.WriteLine("PositionControl demo start");

using var controller = new MotorController("COM3", 115200, debug: true);

int[] waypoints = new[] { 0, 30, 60, 90, 60, 30, 0 };
foreach (var p in waypoints)
{
    await controller.MoveToPositionAsync(1, p);
}

Console.WriteLine("PositionControl demo klaar");
