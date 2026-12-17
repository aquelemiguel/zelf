const c = struct {
    extern "c" fn open(path: [*:0]const u8, oflag: c_int, ...) c_int;
    extern "c" fn read(fd: c_int, buf: [*]u8, nbytes: usize) isize;
    extern "c" fn close(fd: c_int) c_int;
};

const O_RDONLY: c_int = 0x0000;

pub const FileError = error{ OpenFailed, ReadFailed };

pub const File = struct {
    fd: c_int,

    pub fn open(path: [*:0]const u8) FileError!@This() {
        const fd = c.open(path, O_RDONLY);
        if (fd < 0) return error.OpenFailed;
        return .{ .fd = fd };
    }

    pub fn read(self: @This(), buf: []u8) FileError!usize {
        const n = c.read(self.fd, buf.ptr, buf.len);
        if (n < 0) return error.ReadFailed;
        return @intCast(n);
    }

    pub fn close(self: @This()) void {
        _ = c.close(self.fd);
    }
};
