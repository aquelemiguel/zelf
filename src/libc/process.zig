extern fn getpid() c_int;

pub fn getPid() i32 {
    return getpid();
}
