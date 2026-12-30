pub const Char = @import("datatype/Char.zig");
pub const List = @import("datatype/List.zig");
pub const Map = @import("datatype/Map.zig");
pub const StringMap = @import("datatype/StringMap.zig");
pub const StaticStringMap = @import("datatype/StaticStringMap.zig");
pub const String = @import("datatype/String.zig");

const std = @import("std");
const lang = std.lang;

// ── 类型转换 ──
pub inline fn cast(comptime T: type, value: anytype) T {
    return @as(T, value);
}
pub inline fn bitCast(value: anytype) @TypeOf(value) {
    return @bitCast(value);
}
pub inline fn bitCast2(comptime T: type, value: anytype) T {
    return @as(T, @bitCast(value));
}
pub inline fn truncate(value: anytype) @TypeOf(value) {
    return @truncate(value);
}

pub inline fn intCast(value: anytype) @TypeOf(value) {
    return @intCast(value);
}
pub inline fn intCast2(comptime T: type, value: anytype) T {
    return @as(T, @intCast(value));
}
pub inline fn backToInt(comptime T: type, value: anytype) T {
    return @as(T, @backingInt(value));
}
pub inline fn intFromFloat(comptime T: type, value: anytype) T {
    return @as(T, @intFromFloat(value));
}
pub inline fn floatCast(value: anytype) @TypeOf(value) {
    return @floatCast(value);
}
pub inline fn floatCast2(comptime T: type, value: anytype) T {
    return @as(T, @floatCast(value));
}
pub inline fn floatFromInt(value: anytype) f64 {
    return @floatFromInt(value);
}
pub inline fn floatFromInt2(comptime T: type, value: anytype) T {
    return @as(T, @floatFromInt(value));
}
pub inline fn errorName(err: anyerror) []const u8 {
    return @errorName(err);
}

// ── 类型内省 ──
pub inline fn typeOf(value: anytype) type {
    return @TypeOf(value);
}
pub inline fn typeInfo(comptime T: type) lang.Type {
    return @typeInfo(T);
}
pub inline fn typeName(T: type) []const u8 {
    return @typeName(T);
}
pub inline fn hasDecl(comptime T: type, comptime name: []const u8) bool {
    return @hasDecl(T, name);
}
pub inline fn hasField(comptime T: type, comptime name: []const u8) bool {
    return @hasField(T, name);
}
pub inline fn fieldCount(comptime T: type) usize {
    return @typeInfo(T).@"struct".fields.len;
}

// ── 编译期运算 ──
pub inline fn sizeOf(comptime T: type) comptime_int {
    return @sizeOf(T);
}
pub inline fn alignOf(comptime T: type) comptime_int {
    return @alignOf(T);
}
pub inline fn bitSizeOf(comptime T: type) comptime_int {
    return @bitSizeOf(T);
}
pub inline fn offsetOf(comptime T: type, comptime field_name: []const u8) comptime_int {
    return @offsetOf(T, field_name);
}

// ── 内存/指针 ──
pub inline fn ptrFromInt(comptime T: type, address: usize) T {
    return @as(T, @ptrFromInt(address));
}
pub inline fn intFromPtr(ptr: anytype) usize {
    return @intFromPtr(ptr);
}
pub inline fn ptrCast(ptr: anytype) @TypeOf(ptr) {
    return @ptrCast(ptr);
}
pub inline fn ptrCast2(comptime T: type, ptr: anytype) T {
    return @ptrCast(@alignCast(ptr));
}
pub inline fn constCast(value: anytype) @TypeOf(value) {
    return @constCast(value);
}
pub inline fn volatileCast(comptime T: type, value: anytype) T {
    return @volatileCast(value);
}

const DataType = @This();
