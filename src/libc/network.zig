const c = struct {
    extern "c" fn socket(domain: c_int, socket_type: c_int, protocol: c_int) c_int;
    extern "c" fn bind(fd: c_int, address: *const SockAddr, address_len: u32) c_int;
    extern "c" fn listen(fd: c_int, backlog: c_int) c_int;
    extern "c" fn accept(fd: c_int, address: ?*SockAddr, address_len: ?*u32) c_int;
    extern "c" fn recv(fd: c_int, buf: [*]u8, length: usize, flags: c_int) isize;
    extern "c" fn send(fd: c_int, buf: [*]const u8, length: usize, flags: c_int) isize;
    extern "c" fn close(fd: c_int) c_int;
};

const AF_INET: c_int = 2;
const SOCK_STREAM: c_int = 1;
const IPPROTO_TCP: c_int = 6;
const INADDR_ANY: u32 = 0;

const SockAddr = extern struct {
    length: u8,
    family: u8,
    port: u16,
    address: u32,
    zero: [8]u8 = @splat(0),
};

pub const Error = error{
    SocketCreateFailed,
    BindFailed,
    ListenFailed,
    AcceptFailed,
    ReceiveFailed,
    SendFailed,
};

pub const TcpListener = struct {
    fd: c_int,

    pub fn bind(port: u16, backlog: u8) Error!@This() {
        const fd = c.socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
        if (fd < 0) {
            return error.SocketCreateFailed;
        }
        const address = SockAddr{
            .length = @sizeOf(SockAddr),
            .family = AF_INET,
            .port = @byteSwap(port),
            .address = INADDR_ANY,
        };
        if (c.bind(fd, &address, @sizeOf(SockAddr)) < 0) {
            _ = c.close(fd);
            return error.BindFailed;
        }
        if (c.listen(fd, backlog) < 0) {
            _ = c.close(fd);
            return error.ListenFailed;
        }
        return .{ .fd = fd };
    }

    pub fn accept(self: @This()) Error!TcpStream {
        const fd = c.accept(self.fd, null, null);
        if (fd < 0) {
            return error.AcceptFailed;
        }
        return .{ .fd = fd };
    }

    pub fn close(self: @This()) void {
        _ = c.close(self.fd);
    }
};

pub fn serve(port: u16, backlog: u8, comptime handler: anytype) Error!void {
    const listener = try TcpListener.bind(port, backlog);
    defer listener.close();

    while (true) {
        {
            var client = try listener.accept();
            defer client.close();
            handler(&client) catch {};
        }
    }
}

pub const TcpStream = struct {
    fd: c_int,

    pub fn receive(self: @This(), buf: []u8) Error!usize {
        const n = c.recv(self.fd, buf.ptr, buf.len, 0);
        if (n < 0) {
            return error.ReceiveFailed;
        }
        return @intCast(n);
    }

    pub fn send(self: @This(), buf: []const u8) Error!usize {
        const n = c.send(self.fd, buf.ptr, buf.len, 0);
        if (n < 0) {
            return error.SendFailed;
        }
        return @intCast(n);
    }

    pub fn sendAll(self: @This(), buf: []const u8) Error!void {
        var sent: usize = 0;
        while (sent < buf.len) {
            const n = try self.send(buf[sent..]);
            if (n == 0) {
                return error.SendFailed;
            }
            sent += n;
        }
    }

    pub fn close(self: @This()) void {
        _ = c.close(self.fd);
    }
};
