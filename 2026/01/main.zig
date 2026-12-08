const std = @import("std");

const ValueSortContext = struct {
    values: []const usize,

    pub fn lessThan(ctx: @This(), a_index: usize, b_index: usize) bool {
        return ctx.values[a_index] > ctx.values[b_index];
    }
};

pub fn main(init: std.process.Init) !void {
    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(init.io, &stdin_buffer);
    const stdin = &stdin_reader.interface;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(init.io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();

    const allocator = arena.allocator();

    var hm: std.StringArrayHashMapUnmanaged(usize) = .empty;
    defer hm.deinit(allocator);

    while (try stdin.takeDelimiter('\n')) |line| {
        if (line.len == 0) continue;

        const gop = try hm.getOrPut(allocator, line);
        if (!gop.found_existing) {
            gop.key_ptr.* = try allocator.dupe(u8, line);
            gop.value_ptr.* = 1;
        } else {
            gop.value_ptr.* += 1;
        }
    }

    hm.sort(ValueSortContext{ .values = hm.values() });

    const keys = hm.keys();

    var first: usize = 1;
    for (keys[0..@min(keys.len, 3)]) |k| {
        first *= try std.fmt.parseInt(usize, k, 10);
    }

    var last: usize = 1;
    for (keys[keys.len -| 3..]) |k| {
        last *= try std.fmt.parseInt(usize, k, 10);
    }

    try stdout.print("first: {d}\nlast: {d}\n", .{ first, last });
    try stdout.flush();
}
