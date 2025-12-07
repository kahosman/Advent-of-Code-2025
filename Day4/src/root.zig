//! By convention, root.zig is the root source file when making a library.
const std = @import("std");

// Source: https://williamw520.github.io/2025/12/05/back-to-basic-read-file-lines.html
pub const File = struct {
    alloc: std.mem.Allocator,
    file_data: []const u8,
    slices: std.ArrayList(std.ArrayList(u8)),

    pub fn read(alloc: std.mem.Allocator, dir: std.fs.Dir, filename: []const u8) !File {
        const data = try std.fs.Dir.readFileAlloc(dir, alloc, filename, 1048576);
        var slices: std.ArrayList(std.ArrayList(u8)) = .empty;
        var itr = std.mem.splitScalar(u8, data, '\n');
        while (itr.next()) |line| {
            const curLine: []const u8 = std.mem.trim(u8, line, "\r");
            var lineArray: std.ArrayList(u8) = .empty;
            for (curLine) |char| {
                try lineArray.append(alloc, char);
            }
            try slices.append(alloc, lineArray);
        }

        return .{
            .alloc = alloc,
            .file_data = data,
            .slices = slices,
        };
    }

    pub fn getValue(self: *const File, x: usize, y: usize) u8 {
        for (self.slices.items, 0..) |list, i| {
            for (list.items, 0..) |item, j| {
                if (x == i and y == j) {
                    return item;
                }
            }
        }
        return 0;
    }

    pub fn setValue(self: *const File, x: usize, y: usize) void {
        for (self.slices.items, 0..) |list, i| {
            for (list.items, 0..) |item, j| {
                if (x == i and y == j) {
                    if (item == 64) {
                        var mutable_list: *std.ArrayList(u8) = @ptrCast(@constCast(&list)); // Create a mutable reference
                        mutable_list.items[j] = 43; // Set the item at (i, j) to 0
                    }
                }
            }
        }
    }

    pub fn deinit(self: *File) void {
        self.alloc.free(self.file_data);
        for (self.slices.items) |item| {
            var mutable_item = item;
            mutable_item.deinit(self.alloc);
        }
        self.slices.deinit(self.alloc);
    }

    pub fn lines(self: *const File) []std.ArrayList(u8) {
        return self.slices.items;
    }
};

pub fn isAccessible(xPos: u8, yPos: u8, data: File) !bool {
    if (data.getValue(xPos, yPos) != 64) {
        return false;
    }
    const i_xPos: i16 = @intCast(xPos);
    const i_yPos: i16 = @intCast(yPos);

    const xMinPos = @max(i_xPos - 1, 0);
    const yMinPos = @max(i_yPos - 1, 0);

    const xMaxPos = xPos + 1;
    const yMaxPos = yPos + 1;

    //std.debug.print("Current: {}|{}, Min {}|{}, Max {}|{}\n", .{ xPos, yPos, xMinPos, yMinPos, xMaxPos, yMaxPos });

    var adjRollCount: u8 = 0;
    for (xMinPos..xMaxPos + 1) |i| {
        for (yMinPos..yMaxPos + 1) |j| {
            if (i < 0 or j < 0) {
                continue;
            }
            if (xPos == i and yPos == j) {
                continue;
            }
            //std.debug.print("Checking {c}; X:{}, Y: {}, char: {c}\n", .{ currentChar, i, j, data.getValue(i, j) });
            if (data.getValue(i, j) == 64) {
                adjRollCount += 1;
            }
        }
    }
    if (adjRollCount < 4) {
        data.setValue(xPos, yPos);
        return true;
    } else {
        return false;
    }
}
