const std = @import("std");

// Colours
// r = 0
// o = 1
// y = 2
// g = 3
// b = 4
// v = 5
fn getIndexFromColour(c: u8) u4 {
    return switch (c) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => unreachable,
    };
}

pub fn main(init: std.process.Init) !void {
    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(init.io, &stdin_buffer);
    const stdin = &stdin_reader.interface;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    const instructions = (try stdin.takeDelimiter('\n')).?;

    var dist: u16 = 0;
    var cur: u4 = 0;

    for (instructions) |i| {
        // try stdout.print("{c}\t", .{i});
        const dest = getIndexFromColour(i);
        var gap: u8 = 0;

        if (dest > cur) {
            gap = dest - cur;
            // std.debug.print("dest > cur: gap={d}\n", .{gap});
        } else if (dest < cur) {
            gap = (6 + dest) - cur;
            // std.debug.print("dest > cur: gap={d}\n", .{gap});
        } else {
            // std.debug.print("dest = cur: dist={d}\n", .{dist});
            gap = 6;
        }

        dist += gap;
        cur = dest;
    }

    try stdout.print("Part 1: {d}\n", .{dist});

    try stdout.flush();
}
