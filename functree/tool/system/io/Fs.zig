pub const File = @import("fs/File.zig");
pub const Dir = @import("fs/Dir.zig");
const Mem = @import("../Mem.zig");
const String = @import("../datatype/String.zig");

const std = @import("std");
const builtin = @import("builtin");

pub fn getDirPath(path: []const u8) ?[]const u8 {
    return std.fs.path.dirname(path);
}

pub fn getPathName(path: []const u8) []const u8 {
    return std.fs.path.basename(path);
}

pub fn getRealPath(mem: *Mem, path: []const u8) !?[]const u8 {
    const dir_path = if (Fs.getDirPath(path)) |ph| ph else return error.DirPathNotFound;
    const file_name = Fs.getPathName(path);
    var parent_dir = try Dir.a(mem, dir_path);
    defer parent_dir.d();
    const dir_real_path = parent_dir.getAbsPath() catch return error.AbsPathNotFound;
    defer mem.free2(dir_real_path);
    const resolved = try Fs.joinPath(mem, &.{ dir_real_path, file_name });
    defer mem.free2(resolved);
    return try String.copyStr(mem, resolved);
}

pub fn isAbsPath(path: []const u8) bool {
    return std.fs.path.isAbsolute(path);
}

pub fn joinPath(mem: *Mem, paths: []const []const u8) ![]u8 {
    return try std.fs.path.join(mem.allocator(), paths);
}

const Fs = @This();
