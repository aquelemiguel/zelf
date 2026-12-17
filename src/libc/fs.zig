extern fn open(path: [*:0]const u8, oflag: c_int, ...) c_int;
extern fn read(fd: c_int, buf: [*]u8, nbytes: usize) isize;
extern fn close(fd: c_int) c_int;

const c_open = open;
const c_read = read;
const c_close = close;

const O_RDONLY: c_int = 0x0000;

pub const FileError = error{ OpenFailed, ReadFailed };

pub const File = struct {
    fd: c_int,

    pub fn open(path: [*:0]const u8) FileError!@This() {
        const fd = c_open(path, O_RDONLY);
        if (fd < 0) return error.OpenFailed;
        return .{ .fd = fd };
    }

    pub fn read(self: @This(), buf: []u8) FileError!usize {
        const n = c_read(self.fd, buf.ptr, buf.len);
        if (n < 0) return error.ReadFailed;
        return @intCast(n);
    }

    pub fn close(self: @This()) void {
        _ = c_close(self.fd);
    }
};
