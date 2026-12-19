# zelf

*zelf* is a **work in progress (!)** Zig library and build toolkit for PS5 payload development, providing bindings to selected PS5 kernel and libc APIs. Zig's build system handles compiling and linking ELF payloads with the [PS5 Payload SDK](https://github.com/ps5-payload-dev/sdk), so no Makefiles or C code are required.

## Try it out

First install the [PS5 Payload SDK](https://github.com/ps5-payload-dev/sdk) and Zig 0.17.1 or newer.

```sh
zig build send -Dps5-sdk=/path/to/ps5-payload-sdk -Dhost=PS5_HOST -Dexample=hello
```

The send step uses `sh` on host and `nc` (netcat) to transfer the payload to your PS5. On macOS and Linux, make sure `nc` is set up. On Windows, run through WSL or Git Bash with netcat installed.

## Use as a dependency

If starting a new project from scratch, make use of [zelf-template](https://github.com/aquelemiguel/zelf-template) to get a ready-to-build sample project.

### Add to a existing project

From your project, add `zelf` as a Zig dependency:

```sh
zig fetch --save git+https://github.com/aquelemiguel/zelf#main
```

Update your `build.zig` to use the build helpers:

```zig
const std = @import("std");
const zelf = @import("zelf");

pub fn build(b: *std.Build) void {
    zelf.addSendStep(b, .{
        .name = "my-payload",
        .root = b.path("src/main.zig"),
    });
}
```

Use in `src/main.zig`:

```zig
const ps5 = @import("ps5");

pub fn main() !void {
    try ps5.notify("Hello from zelf", .{});
}
```

Build and send your payload with:

```sh
zig build send -Dps5-sdk=/path/to/ps5-payload-sdk -Dhost=PS5_HOST
```
