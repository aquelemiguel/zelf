const ps5 = @import("ps5");

pub fn main() !void {
    try ps5.notify("Shave", .{});
    _ = ps5.beep(ps5.BeepId.short);
    _ = ps5.sleep(400);

    try ps5.notify("and", .{});
    _ = ps5.beep(ps5.BeepId.short);
    _ = ps5.sleep(200);

    try ps5.notify("a", .{});
    _ = ps5.beep(ps5.BeepId.short);
    _ = ps5.sleep(200);

    try ps5.notify("hair-", .{});
    _ = ps5.beep(ps5.BeepId.long);
    _ = ps5.sleep(400);

    try ps5.notify("-cut,", .{});
    _ = ps5.beep(ps5.BeepId.short);
    _ = ps5.sleep(800);

    try ps5.notify("two", .{});
    _ = ps5.beep(ps5.BeepId.short);
    _ = ps5.sleep(400);

    try ps5.notify("bits!", .{});
    _ = ps5.beep(ps5.BeepId.short);
    _ = ps5.sleep(2000);
}
