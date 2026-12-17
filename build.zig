const std = @import("std");

pub const PayloadOptions = struct {
    name: []const u8,
    root: std.Build.LazyPath,
    sdk: []const u8,
    host: []const u8,
    port: []const u8,
};

pub fn build(b: *std.Build) void {
    addPayload(b, b, .{
        .name = "hello",
        .root = b.path("examples/hello/main.zig"),
        // @todo: need to document how to install ps5-payload-sdk in the readme
        .sdk = b.option([]const u8, "ps5-sdk", "PS5 payload SDK path") orelse "/opt/ps5-payload-sdk",
        .host = b.option([]const u8, "host", "PS5 address") orelse "ps5",
        // @todo: default is elfldr default port, maybe change it later...
        .port = b.option([]const u8, "port", "ELF loader port") orelse "9021",
    });
}

pub fn addPayload(owner: *std.Build, lib: *std.Build, opts: PayloadOptions) void {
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
    link.addArg("-o");

    const elf = link.addOutputFileArg(elf_name);

    owner.getInstallStep().dependOn(&owner.addInstallBinFile(elf, elf_name).step);

    const send = owner.addSystemCommand(&.{
        "sh", "-c", "nc -w 1 \"$0\" \"$1\" < \"$2\"", opts.host, opts.port,
    });
    send.addFileArg(elf);
    owner.step("send", "Send the payload to the console").dependOn(&send.step);
}
