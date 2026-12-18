# zelf

*zelf* is a **work in progress (!)** Zig library and build toolkit for PS5 payload development, providing bindings to selected PS5 kernel and libc APIs. Zig's build system handles compiling and linking ELF payloads with the [PS5 Payload SDK](https://github.com/ps5-payload-dev/sdk), so no Makefiles or C code are required.

## Try out the examples

```sh
zig build send -Dhost=PS5_HOST -Dexample=hello
```

The send step uses `sh` on host and `nc` (netcat) to transfer the payload to your PS5. On macOS and Linux, make sure `nc` is available. On Windows, run through WSL or Git Bash with netcat installed.

## Use as a dependency

As a prerequisite, first follow the install instructions for your OS on https://github.com/ps5-payload-dev/sdk to set up the SDK.

Add this repository as a Zig dependency.

```sh
zig fetch --save git+https://github.com/aquelemiguel/zelf#main
```

Export the dependency module from your `build.zig`:

```zig
const zelf = b.dependency("zelf", .{});
const ps5 = zelf.module("ps5");

const app = b.createModule(.{
    .root_source_file = b.path("src/main.zig"),
    .imports = &.{.{ .name = "ps5", .module = ps5 }},
});
```

Use in `src/main.zig`:

```zig
const ps5 = @import("ps5");

pub fn main() !void {
    try ps5.notify("Hello from zelf", .{});
}
```
