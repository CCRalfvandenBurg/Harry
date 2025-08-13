using MoveoArm.MotorController;

Console.WriteLine("BasicMovement demo start");

var configPath = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "config", "motor-config.json");
var (port, baud, rts) = MotorController.LoadSerialFromConfig(configPath);

using var controller = new MotorController(port, baud, debug: true, rtsDirection: rts);
await controller.MoveToPositionAsync(1, 45);
await controller.MoveToPositionAsync(1, 0);

Console.WriteLine("BasicMovement demo klaar");
