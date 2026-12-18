const std = @import("std");

pub const PayloadOptions = struct {
    name: []const u8,
    root: std.Build.LazyPath,
    sdk: []const u8,
    host: []const u8,
    port: []const u8,
};

pub fn build(b: *std.Build) void {
    _ = b.addModule("ps5", .{
        .root_source_file = b.path("src/ps5.zig"),
    });

    // @todo: need to document how to install ps5-payload-sdk in the readme
    const sdk = b.option([]const u8, "ps5-sdk", "PS5 payload SDK path") orelse "/opt/ps5-payload-sdk";
    const host = b.option([]const u8, "host", "PS5 address") orelse "ps5";
    // @todo: default is elfldr default port, maybe change it later...
    const port = b.option([]const u8, "port", "ELF loader port") orelse "9021";
    const selected = b.option([]const u8, "example", "Example payload to send") orelse "hello";

    const examples = [_]struct { name: []const u8, path: []const u8 }{
        .{ .name = "hello", .path = "examples/hello/main.zig" },
        .{ .name = "beep", .path = "examples/beep/main.zig" },
        .{ .name = "thermals", .path = "examples/thermals/main.zig" },
        .{ .name = "network", .path = "examples/network/main.zig" },
        .{ .name = "time", .path = "examples/time/main.zig" },
    };

    const send_step = b.step("send", "Send the selected example payload to the console");

    for (examples) |ex| {
        const elf = addPayload(b, b, .{
            .name = ex.name,
            .root = b.path(ex.path),
            .sdk = sdk,
            .host = host,
            .port = port,
        });

        if (std.mem.eql(u8, ex.name, selected)) {
            const send = b.addSystemCommand(&.{
                "sh", "-c", "nc -w 1 \"$0\" \"$1\" < \"$2\"", host, port,
            });
            send.addFileArg(elf);
            send_step.dependOn(&send.step);
        }
    }
}

pub fn addPayload(owner: *std.Build, lib: *std.Build, opts: PayloadOptions) std.Build.LazyPath {
    const target = owner.resolveTargetQuery(.{
        .cpu_arch = .x86_64,
        .os_tag = .freebsd,
        .cpu_model = .baseline,
    });

    const ps5_mod = owner.createModule(.{
        .root_source_file = lib.path("src/ps5.zig"),
    });

    const user_mod = owner.createModule(.{
        .root_source_file = opts.root,
        .imports = &.{.{ .name = "ps5", .module = ps5_mod }},
    });

    const obj = owner.addObject(.{
        .name = opts.name,
        .root_module = owner.createModule(.{
            .root_source_file = lib.path("src/payload_root.zig"),
            .target = target,
            .optimize = .ReleaseSmall,
            .pic = true,
            .strip = true,
            .imports = &.{.{ .name = "payload", .module = user_mod }},
        }),
    });

    const elf_name = owner.fmt("{s}.elf", .{opts.name});

    const link = owner.addSystemCommand(&.{owner.fmt("{s}/bin/prospero-clang", .{opts.sdk})});
    link.addFileArg(obj.getEmittedBin());
    link.addArg("-lkernel_sys");
    link.addArg("-o");

    const elf = link.addOutputFileArg(elf_name);
    owner.getInstallStep().dependOn(&owner.addInstallBinFile(elf, elf_name).step);

    return elf;
}
