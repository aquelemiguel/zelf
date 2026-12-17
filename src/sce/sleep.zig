const c = struct {
    extern fn sceKernelUsleep(microseconds: c_uint) c_int;
};

/// Suspends the calling thread for `milliseconds`.
pub fn sleep(milliseconds: u32) void {
    _ = c.sceKernelUsleep(milliseconds * 1000);
}
