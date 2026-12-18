const ps5 = @import("ps5");

pub fn main() !void {
    try ps5.notify("zelf: network example starting", .{});

    ps5.network.serve(8080, 4, handleClient) catch |err| {
        try ps5.notify("zelf: TCP listen failed with {s}", .{@errorName(err)});
        return err;
    };
}

fn handleClient(client: *ps5.network.TcpStream) !void {
    var buffer: [1024]u8 = undefined;
    const n = try client.receive(&buffer);
    if (n == 0) return;
    _ = try client.send(buffer[0..n]);
}
