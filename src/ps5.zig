pub const libc = struct {
    pub const process = @import("libc/process.zig");
};

pub const sce = struct {
    pub const notify = @import("sce/notify.zig");
    pub const thermal = @import("sce/thermal.zig");
    pub const cpu = @import("sce/cpu.zig");
    pub const beep = @import("sce/beep.zig");
    pub const sleep = @import("sce/sleep.zig");
};

pub const notify = sce.notify.notify;
