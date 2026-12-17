extern "c" fn sceKernelGetHwModelName(
    out_name: [*:0]u8,
) c_int;

extern "c" fn sceKernelGetHwSerialNumber(
    out_serial: [*:0]u8,
) c_int;

pub const Error = error{HardwareInfoFailed};

const BUF_SIZE = 1000;

pub fn getModelName() Error![BUF_SIZE]u8 {
    var buf: [BUF_SIZE:0]u8 = @splat(0);

    if (sceKernelGetHwModelName(&buf) != 0) {
        return error.HardwareInfoFailed;
    }
    return buf;
}

pub fn getSerialNumber() Error![BUF_SIZE]u8 {
    var buf: [BUF_SIZE:0]u8 = @splat(0);

    if (sceKernelGetHwSerialNumber(&buf) != 0) {
        return error.HardwareInfoFailed;
    }
    return buf;
}
