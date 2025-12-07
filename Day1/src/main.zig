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

pub fn getPassword(alloc: std.mem.Allocator, filename: []const u8) !i64 {
    var oldPos: i32 = 50;

    var fl = try Day1.File.read(
        alloc,
        std.fs.cwd(),
        filename,
    );
    defer fl.deinit();
    var counter: i16 = 0;
    var turns: i64 = 0;
    for (fl.lines()) |line| {
        std.debug.print("line = '{s}'\n", .{line});

        if (line.len < 2) {
            return error.ValueError;
        }
        const parsedNum: i32 = try std.fmt.parseInt(i32, line[1..line.len], 10);
        const rightTurn: bool = try Day1.isDirectionRight(line[0]);
        const newDialPos: i32 = Day1.getNewDialPosition(oldPos, parsedNum, rightTurn);

        turns += Day1.getAmountsOfPassingZero(oldPos, parsedNum, rightTurn);
        oldPos = newDialPos;
        if (newDialPos == 0) {
            counter += 1;
        }
        std.debug.print("The new dial position is: {}.\n", .{newDialPos});
    }
    std.debug.print("The password is: {}.\n", .{turns});
    return turns;
}

test "example" {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();

    try std.testing.expectEqual(@as(i64, 6), getPassword(alloc, "example.txt"));
}
