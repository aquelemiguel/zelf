extern "c" fn getpid() c_int;
extern "c" fn getppid() c_int;

pub fn getPid() i32 {
    return getpid();
}

pub fn getPpid() i32 {
    return getppid();
}
