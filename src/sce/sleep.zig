extern fn sceKernelSleep(seconds: c_uint) c_uint;

pub fn sleep(seconds: u32) u32 {
    return sceKernelSleep(seconds);
}
