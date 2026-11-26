// SPDX-FileContributor: Zephyr Du <elecleus@outlook.com>
//
// SPDX-License-Identifier: GPL-3.0-or-later

const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const raylib_dep = b.dependency("raylib_zig", .{
        .linkage = .dynamic,
        .target = target,
        .optimize = optimize,
        .linux_display_backend = .Wayland,
    });
    const raylib = raylib_dep.module("raylib");

    const main_mod = b.createModule(.{
        .root_source_file = b.path("play/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    main_mod.addImport("raylib", raylib);

    const run_step = b.step("run", "Run the app");

    const main = b.addExecutable(.{
        .name = "ray-cross",
        .root_module = main_mod,
    });
    b.installArtifact(main);

    const run_cmd = b.addRunArtifact(main);
    run_cmd.step.dependOn(b.getInstallStep());

    run_step.dependOn(&run_cmd.step);

    const lib = b.addLibrary(.{
        .name = "ray-cross",
        .linkage = .dynamic,
        .root_module = b.createModule(.{
            .root_source_file = b.path("core/lib.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(lib);
}
