const std = @import("std");
const ps5 = @import("ps5");

pub fn main() !void {
    for (0..5) |_| {
        const cpu = try ps5.sce.thermal.getCpuTemperature();
        const sensor = try ps5.sce.thermal.getSocSensorTemperature(0);

        try ps5.notify("🌡️ zelf: CPU {d}°C | GPU {d}°C", .{ cpu, sensor });
        _ = ps5.sleep(1000);
    }
}
