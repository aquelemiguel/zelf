const c = struct {
    extern "c" fn clock_gettime(clock_id: c_int, out: *Timespec) c_int;
};

const Timespec = extern struct {
    seconds: c_long,
    nanoseconds: c_long,
};

const CLOCK_REALTIME: c_int = 0;
const CLOCK_MONOTONIC: c_int = 4;

pub const Error = error{ClockReadFailed};

pub fn unixSeconds() Error!u64 {
    const time = try readClock(CLOCK_REALTIME);
    return @intCast(time.seconds);
}

fn readClock(clock_id: c_int) Error!Timespec {
    var time: Timespec = undefined;
    if (c.clock_gettime(clock_id, &time) != 0) {
        return error.ClockReadFailed;
    }
    return time;
}
