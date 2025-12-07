const std = @import("std");

const Day4 = @import("Day4");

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

    var fl = try Day4.File.read(
        alloc,
        std.fs.cwd(),
        filename,
    );
    var accessibleCounter: u16 = 0;

    while (true) {
        var currentCounter: u16 = 0;
        for (fl.lines(), 0..) |list, i| {
            for (list.items, 0..) |item, j| {
                std.debug.print("{c}", .{item});
                const isAccessible: bool = try Day4.isAccessible(@intCast(i), @intCast(j), fl);
                if (isAccessible == true) {
                    //std.debug.print(" {}", .{isAccessible});
                    accessibleCounter += 1;
                    currentCounter += 1;
                }
            }
            std.debug.print("{s}\n", .{""});
        }
        if (currentCounter == 0) {
            break;
        } else {
            std.debug.print("There are {} accessible rolls currently.\n", .{accessibleCounter});
        }
    }

    std.debug.print("There are {} accessible rolls after removing all.\n", .{accessibleCounter});
    fl.deinit();
}
