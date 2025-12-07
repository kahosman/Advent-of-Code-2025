const std = @import("std");

const Day3 = @import("Day3");

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();

    var argv = try std.process.argsWithAllocator(alloc);
    defer argv.deinit();
    _ = argv.next();
    const default_filename: []const u8 = "instructions.txt";
    var filename: []const u8 = default_filename;

    if (argv.next()) |a| {
        filename = std.mem.sliceTo(a, 0); // Only assign if argument is available
    }

    var fl = try Day3.File.read(
        alloc,
        std.fs.cwd(),
        filename,
    );
    defer fl.deinit();

    var res: u64 = 0;
    for (fl.lines()) |line| {
        //std.debug.print("line = '{s}'\n", .{line});

        const cur: u64 = try Day3.getHighestVoltage(line);
        res += cur;
    }
    std.debug.print("Output voltage  '{}'\n", .{res});
}
