const std = @import("std");

const Day2 = @import("Day2");

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();

    var argv = try std.process.argsWithAllocator(alloc);
    defer argv.deinit();
    _ = argv.next();
    const default_filename: []const u8 = "instruction.txt";
    var filename: []const u8 = default_filename; // Default to instructions.txt

    if (argv.next()) |a| {
        filename = std.mem.sliceTo(a, 0); // Only assign if argument is available
    }

    var fl = try Day2.File.read(
        alloc,
        std.fs.cwd(),
        filename,
    );
    defer fl.deinit();

    var result: u128 = 0;
    for (fl.values()) |valuePairs| {
        std.debug.print("line = '{} and {}'\n", .{ valuePairs[0], valuePairs[1] });
        var rangeArray: std.ArrayList(u128) = try Day2.getInvalidIds(alloc, valuePairs[0], valuePairs[1]);

        for (rangeArray.items) |value| {
            std.debug.print("Adding {} '\n", .{value});
            result += value;
        }
        rangeArray.deinit(alloc);
    }
    std.debug.print("The result is: {}'\n", .{result});
}
