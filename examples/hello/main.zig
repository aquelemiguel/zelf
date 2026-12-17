const ps5 = @import("ps5");

pub fn main() !void {
    try ps5.notify("Hello from {s}!", .{"zelf"});

    const cpu = try ps5.cpuTemperature();
    try ps5.notify("zelf: CPU {d}C", .{cpu});
}
