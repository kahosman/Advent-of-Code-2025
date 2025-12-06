//! By convention, root.zig is the root source file when making a library.
const std = @import("std");

// Source: https://williamw520.github.io/2025/12/05/back-to-basic-read-file-lines.html
pub const File = struct {
    alloc: std.mem.Allocator,
    file_data: []const u8,
    slices: std.ArrayList([2]u128),

    pub fn read(alloc: std.mem.Allocator, dir: std.fs.Dir, filename: []const u8) !File {
        const data = try std.fs.Dir.readFileAlloc(dir, alloc, filename, 1048576);
        var slices: std.ArrayList([2]u128) = .empty;
        var itr = std.mem.splitScalar(u8, data, ',');

        while (itr.next()) |line| {
            var rangeItr = std.mem.splitScalar(u8, std.mem.trim(u8, line, "\r\n"), '-');

            const rangeStart: u128 = try std.fmt.parseInt(u128, rangeItr.next().?, 10);
            const rangeEnd: u128 = try std.fmt.parseInt(u128, rangeItr.next().?, 10);

            const pair: [2]u128 = [2]u128{ rangeStart, rangeEnd };
            try slices.append(alloc, pair);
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

    pub fn values(self: *const File) [][2]u128 {
        return self.slices.items;
    }
};

pub fn getInvalidIds(alloc: std.mem.Allocator, rangeStart: u128, rangeEnd: u128) !std.ArrayList(u128) {
    var rangeArray: std.ArrayList(u128) = .empty;
    var current: u128 = rangeStart;

    current -= 1;
    while (current <= rangeEnd) {
        current += 1;
        var isIdInvalid: bool = false;
        // Create a buffer to hold the string representation
        var buffer: [32]u8 = undefined; // Buffer size can be adjusted based on expected number size
        const strNumber = try std.fmt.bufPrint(buffer[0..], "{}\n", .{current});
        const length = strNumber.len;

        if (length < 3) {
            continue;
        }
        var currentMod: u32 = 1;
        while (currentMod <= length / 2 and !isIdInvalid) {
            if (@mod(length - 1, currentMod) != 0) {
                currentMod += 1;
                continue;
            }
            const times = (length - 1) / currentMod;
            const pattern = strNumber[0..currentMod];
            var i: u32 = 1;
            var allPatternsMatch: bool = true;
            while (i < times) {
                //std.debug.print("Current: {}, lenght: {}, currentMod: {}, times: {}\n", .{ current, length, currentMod, times });
                //std.debug.print("{s} =? {s}\n", .{ pattern, strNumber[currentMod * i .. (currentMod * i) + currentMod] });
                if (try std.fmt.parseInt(u128, pattern, 10) != try std.fmt.parseInt(u128, strNumber[currentMod * i .. (currentMod * i) + currentMod], 10)) {
                    allPatternsMatch = false;
                }
                i += 1;
            }
            if (allPatternsMatch) {
                isIdInvalid = true;
                std.debug.print("Found invalid id {s}\n", .{strNumber});
                continue;
            }
            currentMod += 1;
        }

        //const firstHalf = strNumber[0..(length / 2)];
        //const secondHalf = strNumber[(length / 2)..(length - 1)];

        //if (try std.fmt.parseInt(u128, firstHalf, 10) == try std.fmt.parseInt(u128, secondHalf, 10)) {
        //    std.debug.print("Found invalid id {s}\n", .{strNumber});
        //    try rangeArray.append(alloc, current);
        //}
        if (isIdInvalid) {
            try rangeArray.append(alloc, current);
        }
    }
    return rangeArray;
}

// pub fn extractIdRange(rangeString: []const u8) !void {
//     var it = std.mem.splitScalar(u8, rangeString, '-');

//     while (it.next()) |x| {
//         slices.append(x);
//         std.debug.print("{s}\n", .{x});
//     }
// }
