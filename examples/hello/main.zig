const std = @import("std");
const ps5 = @import("ps5");

pub fn main() !void {
    const version = ps5.getFirmwareVersion();
    // const model = try ps5.sce.hardware.getModelName();

    try ps5.notify("⚡ Hello from FW {d}.{d}!", .{
        version.major,
        version.minor,
    });
    // _ = ps5.sleep(1500);

    // const pid = ps5.libc.process.getPid();
    // try ps5.notify("zelf: pid is {d}", .{pid});

    // const cpu = try ps5.sce.thermal.getCpuTemperature();
    // try ps5.notify("zelf: CPU is at {d}C", .{cpu});

    // const file = try ps5.fs.File.open("/user/data/nanodns/nanodns.ini");
    // defer file.close();

    // var buf: [256]u8 = undefined;
    // const n = try file.read(&buf);

    // try ps5.notify("zelf: read {d} bytes: {s}", .{ n, buf[0..n] });
}
