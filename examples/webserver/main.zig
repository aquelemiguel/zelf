const std = @import("std");
const ps5 = @import("ps5");

const home_html = @embedFile("pages/home.html");
const about_html = @embedFile("pages/about.html");
const not_found_html = @embedFile("pages/404.html");

pub fn main() !void {
    try ps5.notify("zelf: network example starting", .{});

    ps5.network.serve(8080, 4, handleClient) catch |err| {
        try ps5.notify("zelf: TCP listen failed with {s}", .{@errorName(err)});
        return err;
    };
}

fn handleClient(client: *ps5.network.TcpStream) !void {
    var request: [2048]u8 = undefined;
    var used: usize = 0;

    while (used < request.len) {
        const n = try client.receive(request[used..]);
        if (n == 0) return;
        used += n;
        if (std.mem.indexOf(u8, request[0..used], "\r\n\r\n") != null) break;
    }

    const request_line_end = std.mem.indexOf(u8, request[0..used], "\r\n") orelse return;
    const request_line = request[0..request_line_end];
    const first_space = std.mem.indexOfScalar(u8, request_line, ' ') orelse return;
    const path_start = first_space + 1;
    const second_space_rel = std.mem.indexOfScalar(u8, request_line[path_start..], ' ') orelse return;
    const path = request_line[path_start .. path_start + second_space_rel];

    const body = if (std.mem.eql(u8, path, "/"))
        home_html
    else if (std.mem.eql(u8, path, "/about"))
        about_html
    else
        not_found_html;

    const status = if (std.mem.eql(u8, path, "/") or std.mem.eql(u8, path, "/about"))
        "200 OK"
    else
        "404 Not Found";

    var header_buffer: [256]u8 = undefined;
    const headers = try std.fmt.bufPrint(
        &header_buffer,
        "HTTP/1.1 {s}\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: {d}\r\nConnection: close\r\n\r\n",
        .{ status, body.len },
    );

    try sendAll(client, headers);
    try sendAll(client, body);
}

fn sendAll(client: *ps5.network.TcpStream, bytes: []const u8) !void {
    var sent: usize = 0;
    while (sent < bytes.len) {
        const n = try client.send(bytes[sent..]);
        if (n == 0) return error.ConnectionClosed;
        sent += n;
    }
}
