# zelf

*zelf* is a **work in progress (!)** Zig library and build toolkit for PS5 payload development, providing bindings to selected PS5 kernel and libc APIs. Zig's build system handles compiling and linking ELF payloads with the [PS5 Payload SDK](https://github.com/ps5-payload-dev/sdk), so no Makefiles or C code are required.

## Try it out

First install the [PS5 Payload SDK](https://github.com/ps5-payload-dev/sdk) and Zig 0.17.1 or newer.

```sh
zig build send -Dps5-sdk=/path/to/ps5-payload-sdk -Dhost=PS5_HOST -Dexample=hello
```

The send step uses `sh` on host and `nc` (netcat) to transfer the payload to your PS5. On macOS and Linux, make sure `nc` is available. On Windows, run through WSL or Git Bash with netcat installed.

## Use as a dependency

From your project, add `zelf` as a Zig dependency:

```sh
zig fetch --save git+https://github.com/aquelemiguel/zelf#main
```

Use the build helpers in your `build.zig`:

```zig
const std = @import("std");
const zelf_build = @import("zelf");

pub fn build(b: *std.Build) void {
    const zelf_dep = b.dependencyFromBuildZig(zelf_build, .{});

    const elf = zelf_build.addPayload(b, zelf_dep.builder, .{
        .name = "my-payload",
        .root = b.path("src/main.zig"),
        .sdk = zelf_build.sdkOption(b),
    });

    const send_step = b.step("send", "Build and send the payload");
    send_step.dependOn(&zelf_build.addSend(
        b,
        elf,
        zelf_build.targetOptions(b),
    ).step);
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
