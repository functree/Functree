const Mem = @import("../Mem.zig");
const Char = @import("Char.zig");
const List = @import("List.zig");

const std = @import("std");
const unicode = std.unicode;
pub const Utf8Iterator = unicode.Utf8Iterator;

mem: *Mem,
bytes: []u8,

pub fn a(mem: *Mem, buffer: []const u8) !String {
    const self = String{
        .mem = mem,
        .bytes = try mem.allocator().dupe(u8, buffer),
    };
    return self;
}
pub fn d(self: *String) void {
    self.mem.free2(self.bytes);
    self.* = undefined;
}

pub fn clone(self: String) !String {
    const buffer = try self.mem.allocator().dupe(u8, self.bytes);
    return String{
        .mem = self.mem,
        .bytes = buffer,
    };
}
pub fn concat(self: String, value: String) !String {
    const buffer = try std.mem.concat(self.mem.allocator(), u8, &.{ self.bytes, value.bytes });
    return String{
        .mem = self.mem,
        .bytes = buffer,
    };
}
pub fn join(self: String, separator: []const u8, value: String) !String {
    const buffer = try std.mem.join(self.mem.allocator(), separator, &.{ self.bytes, value.bytes });
    return String{
        .mem = self.mem,
        .bytes = buffer,
    };
}
pub fn indexOf(self: String, needle: []const u8) ?usize {
    return std.mem.indexOf(u8, self.bytes, needle);
}
pub fn indexOfAny(self: String, needle: []const u8) ?usize {
    return std.mem.indexOfAny(u8, self.bytes, needle);
}
pub fn lastIndexOf(self: String, needle: []const u8) ?usize {
    return std.mem.lastIndexOf(u8, self.bytes, needle);
}
pub fn eql(self: String, value: String) bool {
    return std.mem.eql(u8, self.bytes, value.bytes);
}
pub fn eqlIc(self: String, value: String) bool {
    const v1 = self.lower() catch return false;
    const v2 = value.lower() catch return false;
    return std.mem.eql(u8, v1.bytes, v2.bytes);
}
pub fn count(self: String, needle: []const u8) usize {
    return std.mem.count(u8, self.bytes, needle);
}
pub fn utf8List(self: String) !List.t([]const u8) {
    var list = List.t([]const u8).a(self.mem);
    errdefer list.d();
    var it = try utf8Iter(self.bytes);
    while (it.nextCodepointSlice()) |buffer| {
        try list.add(try self.mem.allocator().dupe(u8, buffer));
    }
    return list;
}
pub fn utf8Array(self: String) ![]const []const u8 {
    var list = try self.utf8List();
    return try list.toArray();
}
pub fn sub(self: String, max_len: usize) String {
    return self.sub2(0, max_len);
}
pub fn sub2(self: String, start: usize, end: usize) String {
    return String{
        .mem = self.mem,
        .bytes = subStr2(self.bytes, start, end),
    };
}
pub fn toStr(self: String) []const u8 {
    return self.bytes[0..];
}
pub fn replace(self: String, needle: []const u8, replacement: []const u8) !String {
    const size = std.mem.replacementSize(u8, self.bytes[0..], needle, replacement);
    const buffer = try self.mem.alloc2(u8, size);
    _ = std.mem.replace(u8, self.bytes[0..], needle, replacement, buffer);
    return String{
        .mem = self.mem,
        .bytes = buffer,
    };
}
pub fn startWith(self: String, needle: []const u8) bool {
    return std.mem.startsWith(u8, self.bytes, needle);
}
pub fn endWith(self: String, needle: []const u8) bool {
    return std.mem.endsWith(u8, self.bytes, needle);
}
pub fn split(self: String, delimiter: []const u8) ![]String {
    var list = List.t(String).a(self.mem);
    defer {
        for (list.values()) |item| {
            var string = item;
            string.d();
        }
        list.d();
    }
    var it = std.mem.splitSequence(u8, self.bytes, delimiter);
    while (it.next()) |item| {
        const string = String{
            .mem = self.mem,
            .bytes = try self.mem.allocator().dupe(u8, item),
        };
        try list.add(string);
    }
    return try list.toArray();
}
pub fn splitAny(self: String, delimiter: []const u8) ![]String {
    var list = List.t(String).a(self.mem);
    defer {
        for (list.values()) |item| {
            var string = item;
            string.d();
        }
        list.d();
    }
    var it = std.mem.tokenizeAny(u8, self.bytes, delimiter);
    while (it.next()) |item| {
        const string = String{
            .mem = self.mem,
            .bytes = try self.mem.allocator().dupe(u8, item),
        };
        try list.add(string);
    }
    return try list.toArray();
}
pub fn lower(self: String) !String {
    var result = List.t(u8).a(self.mem);
    errdefer result.d();
    var iter = std.unicode.Utf8Iterator{
        .bytes = self.bytes[0..],
        .i = 0,
    };
    while (iter.nextCodepoint()) |cp| {
        const lower_cp: u21 = if (cp >= 'A' and cp <= 'Z') cp + 32 else cp;
        var buf: [4]u8 = undefined;
        const len = try std.unicode.utf8Encode(lower_cp, &buf);
        try result.addArray(buf[0..len]);
    }
    return String{
        .mem = self.mem,
        .bytes = try result.toArray(),
    };
}
pub fn upper(self: String) !String {
    var result = List.t(u8).a(self.mem);
    errdefer result.d();
    var iter = std.unicode.Utf8Iterator{
        .bytes = self.bytes[0..],
        .i = 0,
    };
    while (iter.nextCodepoint()) |cp| {
        const upper_cp: u21 = if (cp >= 'a' and cp <= 'z') cp - 32 else cp;
        var buf: [4]u8 = undefined;
        const len = try std.unicode.utf8Encode(upper_cp, &buf);
        try result.addArray(buf[0..len]);
    }
    return String{
        .mem = self.mem,
        .bytes = try result.toArray(),
    };
}
pub fn trim(self: String) !String {
    const buffer = std.mem.trim(u8, self.bytes, " \r\n");
    return String{
        .mem = self.mem,
        .bytes = try self.mem.allocator().dupe(u8, buffer),
    };
}
pub fn trimLeft(self: String) !String {
    const buffer = std.mem.trimStart(u8, self.bytes, " \r\n");
    return String{
        .mem = self.mem,
        .bytes = try self.mem.allocator().dupe(u8, buffer),
    };
}
pub fn trimRight(self: String) !String {
    const buffer = std.mem.trimEnd(u8, self.bytes, " \n");
    return String{
        .mem = self.mem,
        .bytes = try self.mem.allocator().dupe(u8, buffer),
    };
}
pub fn isEmptyStr(value: ?[]const u8) bool {
    if (value != null) {
        const value2 = trimStr(value.?);
        if (value2.len > 0) return false;
    }
    return true;
}
pub fn isNumberStr(value: []const u8) bool {
    if (value.len == 0) return false;
    var i: usize = 0;
    var hasDecimal = false;
    var hasSign = false;
    if (value[i] == '+' or value[i] == '-') {
        hasSign = true;
        i += 1;
    }
    while (i < value.len) {
        const ch = value[i];
        i += 1;
        if (ch >= '0' and ch <= '9') {
            continue;
        }
        if (ch == '.') {
            if (hasDecimal) {
                return false;
            }
            hasDecimal = true;
            continue;
        }
        return false;
    }
    var singn_count: usize = 0;
    if (hasSign) singn_count = 1;
    return i > singn_count;
}
pub fn isUtf8Str(value: []const u8) bool {
    return unicode.utf8ValidateSlice(value);
}
pub fn utf8Iter(value: []const u8) !Utf8Iterator {
    return (try unicode.Utf8View.init(value)).iterator();
}
pub fn utf8ListStr(mem: *Mem, value: []const u8) !List.t([]const u8) {
    var list = List.t([]const u8).a(mem);
    errdefer list.d();
    var iter = try utf8Iter(value);
    while (iter.nextCodepointSlice()) |string| {
        try list.add(try copyStr(mem, string));
    }
    return list;
}
pub fn utf8ArrayStr(mem: *Mem, value: []const u8) ![]const []const u8 {
    var list = try utf8ListStr(mem, value);
    return try list.toArray();
}
pub fn subStr(value: []const u8, max_len: usize) []const u8 {
    return subStr2(value, 0, max_len);
}
pub fn subStr2(value: []const u8, start: usize, end: usize) []const u8 {
    if (end == 0) return value[0..0];
    if (start >= end) return value[0..0];
    var view = std.unicode.Utf8View.initUnchecked(value);
    var iter = view.iterator();
    var byte_start: ?usize = null;
    var byte_end: usize = value.len;
    var char_index: usize = 0;
    var current_byte: usize = 0;
    while (iter.nextCodepointSlice()) |cp| {
        if (char_index == start) {
            byte_start = current_byte;
        }
        if (char_index == end) {
            byte_end = current_byte;
            break;
        }
        current_byte += cp.len;
        char_index += 1;
    }
    if (byte_start == null) {
        return value[value.len..value.len];
    }
    return value[byte_start.?..byte_end];
}
pub fn copyStr(mem: *Mem, value: []const u8) ![]u8 {
    return try mem.allocator().dupe(u8, value);
}
pub fn concatStr(mem: *Mem, slices: []const []const u8) ![]u8 {
    return try std.mem.concat(mem.allocator(), u8, slices);
}
pub fn joinStr(mem: *Mem, separator: []const u8, slices: []const []const u8) ![]u8 {
    return try std.mem.join(mem.allocator(), separator, slices);
}
pub fn formatStr(mem: *Mem, comptime fmt: []const u8, values: anytype) ![]u8 {
    return try mem.allocator().print(fmt, values);
}
pub fn formatStr2(buffer: []u8, comptime fmt: []const u8, values: anytype) ![]u8 {
    return try std.mem.print(buffer, fmt, values);
}
pub fn replaceStr(mem: *Mem, value: []const u8, needle: []const u8, replacement: []const u8) ![]u8 {
    const size = std.mem.replacementSize(u8, value, needle, replacement);
    const buffer = try mem.alloc2(u8, size);
    _ = std.mem.replace(u8, value, needle, replacement, buffer);
    return buffer;
}
pub fn replaceStr2(buffer: []u8, value: []const u8, needle: []const u8, replacement: []const u8) []u8 {
    var i: usize = 0;
    var index: usize = 0;
    while (index < value.len) {
        if (std.mem.startsWith(u8, value[index..], needle)) {
            Mem.cpy(buffer[i..][0..replacement.len], replacement);
            i += replacement.len;
            index += needle.len;
        } else {
            buffer[i] = value[index];
            i += 1;
            index += 1;
        }
    }
    return buffer[0..index];
}
pub fn countStr(value: []const u8, needle: []const u8) usize {
    return std.mem.count(u8, value, needle);
}
pub fn compareStr(value1: []const u8, value2: []const u8) i8 {
    const order = std.mem.order(u8, value1, value2);
    if (order == .gt) {
        return 1;
    } else if (order == .lt) {
        return -1;
    } else {
        return 0;
    }
}
pub fn eqlStr(value1: []const u8, value2: []const u8) bool {
    return std.mem.eql(u8, value1, value2);
}
pub fn eqlIcStr(value1: []const u8, value2: []const u8) bool {
    var mem = Mem.a();
    mem.f();
    defer mem.d();
    const value1_lower = lowerStr(&mem, value1) catch return false;
    const value2_lower = lowerStr(&mem, value2) catch return false;
    return std.mem.eql(u8, value1_lower, value2_lower);
}
pub fn indexOfStr(value: []const u8, needle: []const u8) ?usize {
    return std.mem.indexOf(u8, value, needle);
}
pub fn indexOfAnyStr(value: []const u8, needle: []const u8) ?usize {
    return std.mem.indexOfAny(u8, value, needle);
}
pub fn indexOfStrPos(value: []const u8, start_index: usize, needle: u8) ?usize {
    return std.mem.findScalarPos(u8, value, start_index, needle);
}
pub fn lastIndexOfStr(value: []const u8, needle: []const u8) ?usize {
    return std.mem.lastIndexOf(u8, value, needle);
}
pub fn splitStr(mem: *Mem, value: []const u8, delimiter: []const u8) ![]const []const u8 {
    const allocator = mem.allocator();

    var list: std.ArrayList([]const u8) = .empty;
    defer {
        for (list.items) |item| {
            allocator.free(item);
        }
        list.deinit(allocator);
    }

    var it = std.mem.splitSequence(u8, value, delimiter);
    while (it.next()) |item| {
        try list.append(allocator, item);
    }
    return try list.toOwnedSlice(allocator);
}
pub fn splitAnyStr(mem: *Mem, value: []const u8, delimiter: []const u8) ![]const []const u8 {
    const allocator = mem.allocator();

    var list: std.ArrayList([]const u8) = .empty;
    defer {
        for (list.items) |item| {
            allocator.free(item);
        }
        list.deinit(allocator);
    }

    var it = std.mem.tokenizeAny(u8, value, delimiter);
    while (it.next()) |item| {
        try list.append(allocator, item);
    }
    return try list.toOwnedSlice(allocator);
}
pub fn lowerStr(mem: *Mem, value: []const u8) ![]const u8 {
    var result = List.t(u8).a(mem);
    errdefer result.d();
    var iter = std.unicode.Utf8Iterator{
        .bytes = value,
        .i = 0,
    };
    while (iter.nextCodepoint()) |cp| {
        const lower_cp: u21 = if (cp >= 'A' and cp <= 'Z') cp + 32 else cp;
        var buf: [4]u8 = undefined;
        const len = try std.unicode.utf8Encode(lower_cp, &buf);
        try result.addArray(buf[0..len]);
    }
    return try result.toArray();
}
pub fn upperStr(mem: *Mem, value: []const u8) ![]const u8 {
    var result = List.t(u8).a(mem);
    errdefer result.d();
    var iter = std.unicode.Utf8Iterator{
        .bytes = value,
        .i = 0,
    };
    while (iter.nextCodepoint()) |cp| {
        const upper_cp: u21 = if (cp >= 'a' and cp <= 'z') cp - 32 else cp;
        var buf: [4]u8 = undefined;
        const len = try std.unicode.utf8Encode(upper_cp, &buf);
        try result.addArray(buf[0..len]);
    }
    return try result.toArray();
}
pub fn startWithStr(value: []const u8, needle: []const u8) bool {
    return std.mem.startsWith(u8, value, needle);
}
pub fn endWithStr(value: []const u8, needle: []const u8) bool {
    return std.mem.endsWith(u8, value, needle);
}
pub fn trimStr(value: []const u8) []const u8 {
    return std.mem.trim(u8, value, " \t\r\n");
}
pub fn trimStr2(value: []const u8, value_to_strip: []const u8) []const u8 {
    return std.mem.trim(u8, value, value_to_strip);
}
pub fn trimLeftStr(value: []const u8) []const u8 {
    return std.mem.trimStart(u8, value, " \t\r\n");
}
pub fn trimLeftStr2(value: []const u8, value_to_strip: []const u8) []const u8 {
    return std.mem.trimStart(u8, value, value_to_strip);
}
pub fn trimRightStr(value: []const u8) []const u8 {
    return std.mem.trimEnd(u8, value, " \t\r\n");
}
pub fn trimRightStr2(value: []const u8, value_to_strip: []const u8) []const u8 {
    return std.mem.trimEnd(u8, value, value_to_strip);
}

const String = @This();
