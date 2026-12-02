const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    const exe_dir_path = try std.process.executableDirPathAlloc(io, arena);
    var exe_dir = try std.Io.Dir.cwd().openDir(io, exe_dir_path, .{});
    defer exe_dir.close(io);

    const file = try exe_dir.openFile(io, "input.txt", .{});
    defer file.close(io);

    var buf: [4096]u8 = undefined;
    var file_reader = file.reader(io, &buf);
    const r = &file_reader.interface;

    var input: std.ArrayList(i32) = .empty;

    while (try r.takeDelimiter('\n')) |line| {
        try input.append(arena, try std.fmt.parseInt(i32, line, 10));
    }

    std.mem.sort(i32, input.items, {}, std.sort.asc(i32));

    var last: i32 = -1;
    var run: i32 = 0;

    var longest_run: [3]i32 = .{0,0,0};
    var longest_run_nums: [3]i32 = .{0,0,0};

    for (input.items) |id| {
        if (id == last) {
            run += 1;
            continue;
        }

        for (longest_run, 0..) |rn, i| {
            if (run > rn) {
                @memmove(longest_run[i + 1 ..], longest_run[i .. longest_run.len - 1]);
                longest_run[i] = run;
                @memmove(longest_run_nums[i + 1 ..], longest_run_nums[i .. longest_run_nums.len - 1]);
                longest_run_nums[i] = last;
                break;
            }
        }

        run = 0;
        last = id;
    }
   
    var prod: i32 = longest_run_nums[0] * longest_run_nums[1] * longest_run_nums[2];

    std.debug.print("----- Part One -----\n", .{});
    std.debug.print("Top 3 vals where {d}, {d} and {d}. There product is {d}.\n", .{ longest_run_nums[0], longest_run_nums[1], longest_run_nums[2], prod});

    var shortest_run: [3]i32 = @splat(std.math.maxInt(i32));
    var shortest_run_nums: [3]i32 = @splat(std.math.maxInt(i32));

    for (input.items) |id| {
        if (id == last) {
            run += 1;
            continue;
        }

        for (shortest_run, 0..) |rn, i| {
            if (run < rn) {
                @memmove(shortest_run[i + 1 ..], shortest_run[i .. shortest_run.len - 1]);
                shortest_run[i] = run;
                @memmove(shortest_run_nums[i + 1 ..], shortest_run_nums[i .. shortest_run_nums.len - 1]);
                shortest_run_nums[i] = last;
                break;
            }
        }

        run = 0;
        last = id;
    }
   
    prod = shortest_run_nums[0] * shortest_run_nums[1] * shortest_run_nums[2];

    std.debug.print("----- Part Two -----\n", .{});
    std.debug.print("Bottom 3 vals where {d}, {d} and {d}. There product is {d}.\n", .{ shortest_run_nums[0], shortest_run_nums[1], shortest_run_nums[2], prod});


}
