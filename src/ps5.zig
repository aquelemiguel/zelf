const notify_impl = @import("notify.zig");
const thermal_impl = @import("thermal.zig");

pub const notify = notify_impl.notify;
pub const NotifyError = notify_impl.Error;

pub const cpuTemperature = thermal_impl.cpuTemperature;
pub const socTemperature = thermal_impl.socTemperature;
pub const ThermalError = thermal_impl.Error;
