extern "c" fn sceKernelGetCpuTemperature(
    out_celsius: *c_int,
) c_int;

extern "c" fn sceKernelGetSocSensorTemperature(
    sensor_id: c_int,
    out_celsius: *c_int,
) c_int;

pub const Error = error{SensorFailed};

pub fn getCpuTemperature() Error!i32 {
    var out: c_int = 0;
    if (sceKernelGetCpuTemperature(&out) != 0) {
        return error.SensorFailed;
    }
    return out;
}

pub fn getSocSensorTemperature(sensor_id: u8) Error!i32 {
    var out: c_int = 0;
    if (sceKernelGetSocSensorTemperature(sensor_id, &out) != 0) {
        return error.SensorFailed;
    }
    return out;
}
