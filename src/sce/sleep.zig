extern fn sceKernelUsleep(microseconds: c_uint) c_int;

pub fn sleep(milliseconds: u32) void {
    _ = sceKernelUsleep(milliseconds * 1000);
}
