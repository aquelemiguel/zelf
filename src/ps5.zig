pub const libc = struct {
    pub const process = @import("libc/process.zig");
    pub const fs = @import("libc/fs.zig");
    pub const network = @import("libc/network.zig");
    pub const time = @import("libc/time.zig");
};

pub const sce = struct {
    pub const notify = @import("sce/notify.zig");
    pub const thermal = @import("sce/thermal.zig");
    pub const cpu = @import("sce/cpu.zig");
    pub const beep = @import("sce/beep.zig");
    pub const sleep = @import("sce/sleep.zig");
    pub const firmware = @import("sce/firmware.zig");
    pub const hardware = @import("sce/hardware.zig");
};

pub const fs = libc.fs;
pub const network = libc.network;
pub const time = libc.time;
pub const notify = sce.notify.notify;
pub const beep = sce.beep.beep;
pub const BeepId = sce.beep.BeepId;
pub const sleep = sce.sleep.sleep;

pub const getFirmwareVersion = sce.firmware.Version.get;
