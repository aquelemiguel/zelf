const c = struct {
    extern fn getpid() c_int;
    extern fn getppid() c_int;
};

pub fn getPid() i32 {
    return c.getpid();
}

pub fn getPpid() i32 {
    return c.getppid();
}
