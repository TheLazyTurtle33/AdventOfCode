const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    const file = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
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
  
    var shortest_run: [3]i32 = @splat(std.math.maxInt(i32));
    var shortest_run_nums: [3]i32 = @splat(std.math.maxInt(i32));

    for (input.items) |id| {
        if (last == -1) last = id;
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
   
    const prod = shortest_run_nums[0] * shortest_run_nums[1] * shortest_run_nums[2];

    std.debug.print("Bottom 3 vals where {d}, {d} and {d}. There product is {d}.\n", .{ shortest_run_nums[0], shortest_run_nums[1], shortest_run_nums[2], prod});


}
