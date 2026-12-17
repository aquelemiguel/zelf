const notify_impl = @import("notify.zig");

pub const notify = notify_impl.notify;
pub const NotifyError = notify_impl.Error;
