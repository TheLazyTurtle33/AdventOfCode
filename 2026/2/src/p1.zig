const std = @import("std");
const Io = std.Io;

const CharIter = struct {
    buf: []const u8,
    i: usize = 0,

    pub fn init(buf: []const u8) CharIter {
        return .{ .buf = buf };
    }

    pub fn next(self: *CharIter) ?u8 {
        if (self.i >= self.buf.len) return null;
        defer self.i += 1;
        return self.buf[self.i];
    }

    pub fn cycling_jump(self: *CharIter, num: usize) void {
        self.i = (self.i + num) % self.buf.len;
    }

    pub fn find(self: *CharIter, char: u8) usize {
        return std.mem.find(u8, self.buf, &.{char}) orelse @panic("char not found");
    }
};

var input: CharIter = .init("ogovovbbvooobbvorgogbgvrovgogvgvrgvggvrgvbrbvvgroooooooovvgrvgvggoboobgggobrvgooogggoogobbvogggobvovoggvgogvrogrogobbboggvogooggogobogvggbvgovoobgvggoooobrrrorovggoorgogggooovooogvbvgrgrgrobovrgvggbbborgvgbvogovvogvvvvogvvrorbgvbvvgbrvrgobvbvvoogvbvvvvrovrggvbvobgovgogovovbbggrrggvvvggggggovgbrgoogbrrgoooorvgvgbgorrogobbobrgvbogovgogrgvgovrovogvovgoorobrovbbgoggvvgorvoorogggooogovrbroogobrovvgggrobrvvoogrvgoogvgoggoobogovvggvvbogbgboooogrogoovogrovgoggogvbovogvooobvggggrobgovrgggovogogggobggbovrobrgovobggvgrvovobgvvbgvrvbvoovogvogobvgrgovogvooggbovobvggvorrgvrgovogrvbgogvvbbrbovrrovgvgbovggrbgrgborgbvovoobovgboogroogrvrgobogrbvoovggoogvoovvovgbovgogobgvvvrbgbgrvgoooovorvvbbrrroobogogvbvgbvooggrgvvggvrvrorbvgvooggrbbrogbovvbgoggovvgobobrbvgvoboggbgogovgoobvvgooooobovoobvgrbgroggorovvgoggogvororvggbrrbbvrvorogoorvrgorbrvrgrgboovvoroorrvrrgogooogvvgbvgogorrggbgogobgboooogrvovbvoooggvvrgobroogovvrgoggvrgoooogroovogrbvgoobggggobgvgovgvovbvgorgobgvrggbgboggooorvvoobobvggbgogorbvvrvovgggrg");
// var input: CharIter = .init("obbvb");
var waystones: CharIter = .init("roygbv");

pub fn main() !void {
    var distance: u32 = 0;
    while (input.next()) |c| {
        const pos: i32 = @intCast(waystones.i);
        const targ: i32 = @intCast(waystones.find(c));
        var dist: i32 = targ - pos;
        if (dist <= 0) dist += @intCast(waystones.buf.len); // dist is neg or 0 so + to subtact or set to len

        waystones.cycling_jump(@intCast(dist));
        distance += @intCast(dist);
    }
    std.debug.print("Distance {d}\n", .{distance});
}
