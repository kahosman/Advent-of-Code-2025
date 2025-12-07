//! By convention, root.zig is the root source file when making a library.
const std = @import("std");

pub fn isDirectionRight(instructionChar: u8) !bool {
    if (instructionChar == "L"[0]) {
        //std.debug.print("{s}\n", .{"L detected"});
        return false;
    } else if (instructionChar == "R"[0]) {
        //std.debug.print("{s}\n", .{"R detected"});
        return true;
    } else {
        return error.InvalidChar;
    }
}

test "isDirectionRight" {
    try std.testing.expectEqual(@as(bool, true), isDirectionRight("R"[0]));
    try std.testing.expectEqual(@as(bool, false), isDirectionRight("L"[0]));
    try std.testing.expectError(error.InvalidChar, isDirectionRight("G"[0]));
}

pub fn getNewDialPosition(oldPos: i32, turnAmount: i32, rightTurn: bool) i32 {
    var new_val: i32 = 0;
    if (rightTurn) {
        new_val = @mod(oldPos + turnAmount, 100);
    } else {
        new_val = @mod(oldPos - turnAmount, 100);
    }
    return new_val;
}

pub fn getAmountsOfPassingZero(oldPos: i32, turnAmount: i32, rightTurn: bool) i64 {
    var res: i64 = 0;
    const passes: f64 = @as(f64, @floatFromInt(turnAmount)) / 100;
    const wholePasses: u32 = @as(u32, @intFromFloat(passes));

    res += wholePasses;
    const remainder: i32 = @as(i32, @intFromFloat((passes - @floor(passes)) * 100));
    if (rightTurn) {
        if ((oldPos + remainder) >= 100) {
            res += 1;
        }
    } else {
        if (oldPos == 0) {
            if ((oldPos - remainder + 100) <= 0) {
                res += 1;
            }
        } else {
            if ((oldPos - remainder) <= 0) {
                res += 1;
            }
        }
    }

    std.debug.print(" RES: {}, Passes: {} wholepasses:{}, oldPos: {}, remainder {} \n", .{ res, passes, wholePasses, oldPos, remainder });

    return res;
}

test "getAmountsOfPassingZero" {
    try std.testing.expectEqual(@as(i64, 0), getAmountsOfPassingZero(2, 1, false));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(2, 2, false));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(2, 4, false));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(2, 99, false));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(2, 101, false));
    try std.testing.expectEqual(@as(i64, 2), getAmountsOfPassingZero(2, 103, false));
    try std.testing.expectEqual(@as(i64, 2), getAmountsOfPassingZero(2, 201, false));
    try std.testing.expectEqual(@as(i64, 3), getAmountsOfPassingZero(2, 205, false));

    try std.testing.expectEqual(@as(i64, 10), getAmountsOfPassingZero(50, 1025, false));

    try std.testing.expectEqual(@as(i64, 0), getAmountsOfPassingZero(98, 1, true));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(98, 2, true));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(98, 4, true));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(98, 99, true));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(98, 101, true));
    try std.testing.expectEqual(@as(i64, 2), getAmountsOfPassingZero(98, 103, true));
    try std.testing.expectEqual(@as(i64, 2), getAmountsOfPassingZero(98, 201, true));
    try std.testing.expectEqual(@as(i64, 3), getAmountsOfPassingZero(98, 205, true));

    try std.testing.expectEqual(@as(i64, 0), getAmountsOfPassingZero(0, 0, true));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(0, 100, true));

    try std.testing.expectEqual(@as(i64, 0), getAmountsOfPassingZero(0, 0, false));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(0, 100, false));

    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(0, 101, true));
    try std.testing.expectEqual(@as(i64, 0), getAmountsOfPassingZero(0, 99, true));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(0, 199, true));

    try std.testing.expectEqual(@as(i64, 0), getAmountsOfPassingZero(0, 5, false));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(1, 5, false));
    try std.testing.expectEqual(@as(i64, 0), getAmountsOfPassingZero(0, 99, false));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(0, 101, false));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(0, 199, false));

    try std.testing.expectEqual(@as(i64, 2), getAmountsOfPassingZero(0, 201, false));

    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(50, 50, true));
    try std.testing.expectEqual(@as(i64, 0), getAmountsOfPassingZero(0, 1, false));
    try std.testing.expectEqual(@as(i64, 1), getAmountsOfPassingZero(50, 50, false));
    try std.testing.expectEqual(@as(i64, 0), getAmountsOfPassingZero(0, 1, true));
}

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
