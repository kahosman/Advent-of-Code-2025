//! By convention, root.zig is the root source file when making a library.
const std = @import("std");

pub fn turnDial(oldPos: i32, instruction: []const u8) !i32 {
    if (instruction.len < 2) {
        return error.ValueError;
    }

    const rightTurn: bool = try isDirectionRight(instruction[0]);

    const parsedNum: i32 = try std.fmt.parseInt(i32, instruction[1..instruction.len], 10);
    const newDialPos: i32 = getNewDialPosition(oldPos, parsedNum, rightTurn);

    return newDialPos;
}

fn isDirectionRight(instructionChar: u8) !bool {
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

fn getNewDialPosition(oldPos: i32, turnAmount: i32, rightTurn: bool) i32 {
    var new_val: i32 = 0;
    if (rightTurn) {
        new_val = @mod(oldPos + turnAmount, 100);
    } else {
        new_val = @mod(oldPos - turnAmount, 100);
    }
    return new_val;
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
