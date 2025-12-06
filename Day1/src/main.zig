const std = @import("std");

const Day1 = @import("Day1");

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();

    var argv = try std.process.argsWithAllocator(alloc);
    defer argv.deinit();
    _ = argv.next();
    const default_filename: []const u8 = "instructions.txt";
    var filename: []const u8 = default_filename; // Default to instructions.txt

    if (argv.next()) |a| {
        filename = std.mem.sliceTo(a, 0); // Only assign if argument is available
    }

    _ = try getPassword(alloc, filename);
}

pub fn getPassword(alloc: std.mem.Allocator, filename: []const u8) !i16 {
    var oldPos: i32 = 50;

    var fl = try Day1.File.read(
        alloc,
        std.fs.cwd(),
        filename,
    );
    defer fl.deinit();
    var counter: i16 = 0;
    for (fl.lines()) |line| {
        std.debug.print("line = '{s}'\n", .{line});
        const newPos: i32 = try Day1.turnDial(oldPos, line);
        oldPos = newPos;
        if (newPos == 0) {
            counter += 1;
        }
        std.debug.print("The new dial position is: {}.\n", .{newPos});
    }
    std.debug.print("The password is: {}.\n", .{counter});
    return counter;
}

test "example" {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();

    try std.testing.expectEqual(@as(i16, 3), getPassword(alloc, "example.txt"));
}
