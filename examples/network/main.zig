const ps5 = @import("ps5");

pub fn main() !void {
    try ps5.notify("zelf: starting TCP echo server on port 8080", .{});
    try ps5.network.serve(8080, 4, handleClient);
}

fn handleClient(client: *ps5.network.TcpStream) !void {
    var buf: [1024]u8 = undefined;
    const n = try client.receive(&buf);
    if (n == 0) return;

    try client.sendAll(buf[0..n]);
}
