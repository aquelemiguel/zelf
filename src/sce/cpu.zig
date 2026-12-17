extern "c" fn sceKernelGetCpuFrequency() u64;

pub fn getCpuFrequency() u64 {
    return sceKernelGetCpuFrequency();
}
