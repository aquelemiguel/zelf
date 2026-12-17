const ps5 = @import("ps5");

pub fn main() !void {
    try ps5.notify("zelf: Hello from {s}!", .{"zelf"});

    const pid = ps5.libc.process.getPid();
    try ps5.notify("zelf: pid is {d}", .{pid});

    const cpu = try ps5.sce.thermal.getCpuTemperature();
    try ps5.notify("zelf: CPU is at {d}C", .{cpu});
}
