const ps5 = @import("ps5");

pub fn main() !void {
    try ps5.notify("Hello from {s}!", .{"zelf"});
}
