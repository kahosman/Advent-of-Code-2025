//! By convention, root.zig is the root source file when making a library.
const std = @import("std");

// Source: https://williamw520.github.io/2025/12/05/back-to-basic-read-file-lines.html
pub const File = struct {
    alloc: std.mem.Allocator,
    file_data: []const u8,
    slices: std.ArrayList([]const u8),

    pub fn read(alloc: std.mem.Allocator, dir: std.fs.Dir, filename: []const u8) !File {
        const data = try std.fs.Dir.readFileAlloc(dir, alloc, filename, 1048576);
        var slices: std.ArrayList([]const u8) = .empty;
        var itr = std.mem.splitScalar(u8, data, '\n');
        while (itr.next()) |line| {
            try slices.append(alloc, std.mem.trim(u8, line, "\r"));
        }

        return .{
            .alloc = alloc,
            .file_data = data,
            .slices = slices,
        };
    }

    pub fn deinit(self: *File) void {
        self.alloc.free(self.file_data);
        self.slices.deinit(self.alloc);
    }

    pub fn lines(self: *const File) [][]const u8 {
        return self.slices.items;
    }
};

pub fn getHighestVoltage(bankString: []const u8) !u64 {
    var biggestValues: [2][12]u8 = undefined;

    const length = bankString.len;

    for (0..12) |digit| {
        biggestValues[0][digit] = 0;
        for (bankString, 0..) |voltageChar, i| {
            if (biggestValues[0][digit] < voltageChar) {
                if (digit > 0 and i <= biggestValues[1][digit - 1]) {
                    //const val: u8 = biggestValues[1][digit - 1];

                    continue;
                }
                std.debug.print("Skip ? {}\n", .{(length - 1 - 12 + digit)});
                if (i > length - 12 + digit) {
                    //std.debug.print("Skpping {}\n", .{(length - 1 - 12 + digit)});
                    continue;
                }

                biggestValues[0][digit] = voltageChar;
                biggestValues[1][digit] = @intCast(i);
                //std.debug.print("Setting val {} for digit: {} at pos: {}\n", .{ biggestValues[0][digit], digit, biggestValues[1][digit] });
            }
        }
    }
    //std.debug.print("Res sting {s}\n", .{biggestValues[0]});
    const highestVoltage: u64 = try std.fmt.parseInt(u64, &biggestValues[0], 10);
    std.debug.print("Highest Voltage: {}\n", .{highestVoltage});
    return highestVoltage;
}
