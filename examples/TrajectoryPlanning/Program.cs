using MoveoArm.MotorController;

Console.WriteLine("TrajectoryPlanning demo start");

using var controller = new MotorController("COM3", 115200, debug: true);

for (int i = 0; i <= 90; i += 5)
{
    await controller.MoveToPositionAsync(1, i);
}
for (int i = 90; i >= 0; i -= 5)
{
    await controller.MoveToPositionAsync(1, i);
}

Console.WriteLine("TrajectoryPlanning demo klaar");
