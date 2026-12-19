const std = @import("std");

pub const PayloadOptions = struct {
    name: []const u8,
    root: std.Build.LazyPath,
    sdk: ?[]const u8 = null,
    extra_libs: []const []const u8 = &.{},
};

pub const TargetOptions = struct {
    host: []const u8,
    port: []const u8,
};

pub fn sdkOption(b: *std.Build) []const u8 {
    return b.option([]const u8, "ps5-sdk", "PS5 payload SDK path") orelse
        b.graph.environ_map.get("PS5_PAYLOAD_SDK") orelse
        "/opt/ps5-payload-sdk";
}

pub fn targetOptions(b: *std.Build) TargetOptions {
    return .{
        .host = b.option([]const u8, "host", "PS5 address") orelse "ps5",
        .port = b.option([]const u8, "port", "ELF loader port") orelse "9021",
    };
}

pub fn addSendStep(owner: *std.Build, opts: PayloadOptions) void {
    const dep = owner.dependencyFromBuildZig(@This(), .{});
    const elf = addPayload(owner, dep.builder, opts);
    const step = owner.step("send", "Build and send the payload");
    step.dependOn(&addSend(owner, elf, targetOptions(owner)).step);
}

pub fn build(b: *std.Build) void {
    _ = b.addModule("ps5", .{
        .root_source_file = b.path("src/ps5.zig"),
    });

    if (!b.isRoot()) return;

    const selected = b.option([]const u8, "example", "Example payload to send") orelse "hello";

    const examples = [_]struct { name: []const u8, path: []const u8 }{
        .{ .name = "hello", .path = "examples/hello/main.zig" },
        .{ .name = "beep", .path = "examples/beep/main.zig" },
        .{ .name = "thermals", .path = "examples/thermals/main.zig" },
        .{ .name = "network", .path = "examples/network/main.zig" },
        .{ .name = "time", .path = "examples/time/main.zig" },
    };

    const ex = for (examples) |e| {
        if (std.mem.eql(u8, e.name, selected)) break e;
    } else std.debug.panic("unknown -Dexample={s}", .{selected});

    const elf = addPayload(b, b, .{
        .name = ex.name,
        .root = b.path(ex.path),
        .sdk = sdkOption(b),
    });

    const send_step = b.step("send", "Send the selected example payload to the console");
    send_step.dependOn(&addSend(b, elf, targetOptions(b)).step);
}

pub fn addSend(
    owner: *std.Build,
    elf: std.Build.LazyPath,
    opts: TargetOptions,
) *std.Build.Step.Run {
    const send = owner.addSystemCommand(&.{
        "sh", "-c", "nc -w 1 \"$0\" \"$1\" < \"$2\"", opts.host, opts.port,
    });
    send.addFileArg(elf);
    return send;
}

pub fn addPayload(owner: *std.Build, lib: *std.Build, opts: PayloadOptions) std.Build.LazyPath {
    const target = owner.resolveTargetQuery(.{
        .cpu_arch = .x86_64,
        .os_tag = .freebsd,
        .cpu_model = .baseline,
    });

    const ps5_mod = lib.modules.get("ps5").?;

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

    const sdk = opts.sdk orelse sdkOption(owner);

    const link = owner.addSystemCommand(&.{owner.fmt("{s}/bin/prospero-clang", .{sdk})});
    link.addFileArg(obj.getEmittedBin());
    link.addArg("-lkernel_sys");
    for (opts.extra_libs) |library| {
        link.addArg(owner.fmt("-l{s}", .{library}));
    }
    link.addArg("-o");

    const elf = link.addOutputFileArg(elf_name);
    owner.getInstallStep().dependOn(&owner.addInstallBinFile(elf, elf_name).step);

    return elf;
}
