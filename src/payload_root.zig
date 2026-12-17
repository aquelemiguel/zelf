const user = @import("payload");

export fn main(argc: c_int, argv: [*c][*c]u8) c_int {
    _ = argc;
    _ = argv;
    user.main() catch return 1;
    return 0;
}
