extern "c" fn sceKernelUsleep(microseconds: c_uint) c_int;

/// Suspends the calling thread for `milliseconds`.
pub fn sleep(milliseconds: u32) void {
    _ = sceKernelUsleep(milliseconds * 1000);
}
