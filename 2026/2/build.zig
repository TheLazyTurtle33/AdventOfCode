const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Re-run this configure logic whenever a file is added to or removed
    // from src/, so creating p2.zig is picked up automatically.
    b.dependOnDirectoryContents(b.path("src"));

    const run_all = b.step("run", "Run both parts");
    const run_p1 = b.step("p1", "Run part one");
    const run_p2 = b.step("p2", "Run part two");

    const p1 = addPart(b, "p1", target, optimize) orelse
        @panic("src/p1.zig is missing");
    const p2 = addPart(b, "p2", target, optimize);

    // zig build p1
    run_p1.dependOn(runPart(b, p1, "--- Part one ---", null));

    // zig build p2
    if (p2) |exe| {
        run_p2.dependOn(runPart(b, exe, "--- Part two ---", null));
    } else {
        run_p2.dependOn(&b.addFail("src/p2.zig does not exist yet.").step);
    }

    // zig build run  (part two is chained after part one so output stays in order)
    const part_one = runPart(b, p1, "--- Part one ---", null);
    if (p2) |exe| {
        run_all.dependOn(runPart(b, exe, "--- Part two ---", part_one));
    } else {
        const note = b.addSystemCommand(&.{ "echo", "p2 does not exist yet." });
        note.step.dependOn(part_one);
        run_all.dependOn(&note.step);
    }
}

/// Compiles src/<name>.zig, or returns null if that file doesn't exist.
fn addPart(
    b: *std.Build,
    comptime name: []const u8,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) ?*std.Build.Step.Compile {
    const src = "src/" ++ name ++ ".zig";
    b.root.access(b.graph.io, src, .{}) catch return null;

    const exe = b.addExecutable(.{
        .name = name,
        .root_module = b.createModule(.{
            .root_source_file = b.path(src),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(exe);
    return exe;
}

/// Prints `header`, then runs `exe`. If `after` is given, waits for it first.
fn runPart(
    b: *std.Build,
    exe: *std.Build.Step.Compile,
    header: []const u8,
    after: ?*std.Build.Step,
) *std.Build.Step {
    const print_header = b.addSystemCommand(&.{ "echo", header });
    if (after) |s| print_header.step.dependOn(s);

    const run = b.addRunArtifact(exe);
    run.step.dependOn(&print_header.step);
    return &run.step;
}
