const std = @import("std");

const NotifyRequest = extern struct {
    pad: [45]u8,
    message: [3075]u8,
};

extern "c" fn sceKernelSendNotificationRequest(
    device: c_int,
    req: *const NotifyRequest,
    size: usize,
    blocking: c_int,
) c_int;

pub const Error = error{SendFailed};

pub fn notify(comptime fmt: []const u8, args: anytype) Error!void {
    var req: NotifyRequest = undefined;

    @memset(&req.pad, 0);
    @memset(&req.message, 0);

    _ = std.fmt.bufPrint(req.message[0 .. req.message.len - 1], fmt, args) catch {};

    if (sceKernelSendNotificationRequest(0, &req, @sizeOf(NotifyRequest), 0) < 0) {
        return error.SendFailed;
    }
}
