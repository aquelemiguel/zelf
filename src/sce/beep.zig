extern "c" fn sceKernelIccSetBuzzer(value: c_int) c_int;

pub const BeepId = enum(u8) { silent, short, error_pattern, long };

pub fn beep(beep_id: BeepId) i32 {
    return sceKernelIccSetBuzzer(@backingInt(beep_id));
}
