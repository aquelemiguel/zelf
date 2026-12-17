const NotifyRequest = extern struct {
    pad: [45]u8,
    message: [3075]u8,
};

extern fn sceKernelSendNotificationRequest(
    device: c_int,
    req: *const NotifyRequest,
    size: usize,
    blocking: c_int,
) c_int;

fn notify(text: []const u8) void {
    var req: NotifyRequest = undefined;
    @memset(&req.pad, 0);
    @memset(&req.message, 0);
    const n = @min(text.len, req.message.len - 1);
    @memcpy(req.message[0..n], text[0..n]);
    _ = sceKernelSendNotificationRequest(0, &req, @sizeOf(NotifyRequest), 0);
}

export fn main(argc: c_int, argv: [*c][*c]u8) c_int {
    _ = argc;
    _ = argv;
    notify("Hello from Zig!");
    return 0;
}
