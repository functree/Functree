const Mem = @import("../../Mem.zig");
const String = @import("../../datatype/String.zig");
const Fs = @import("../Fs.zig");
const File = Fs.File;

const std = @import("std");
const builtin = @import("builtin");

const TmpDir = std.testing.TmpDir;

pub const MakeDirError = std.Io.Dir.MakeError;
pub const OpenDirError = std.Io.Dir.OpenError;
pub const OpenFileOptions = std.Io.Dir.OpenFileOptions;
pub const CopyFileOptions = std.Io.Dir.CopyFileOptions;
pub const CopyFileError = std.Io.Dir.CopyFileError;
pub const Entry = std.Io.Dir.Entry;

const native_os = builtin.os.tag;
const posix = std.posix;
const windows = std.os.windows;

pub const OpenOptions = std.Io.Dir.OpenOptions;
pub const Iterator = std.Io.Dir.Iterator;

dir: std.Io.Dir,
mem: *Mem,
io: std.Io,

pub fn a(mem: *Mem, path: []const u8) !Dir {
    const io = mem.io();
    return a2(mem, path, io);
}
pub fn a2(mem: *Mem, path: []const u8, io: std.Io) !Dir {
    var dir: ?std.Io.Dir = null;
    if (std.fs.path.isAbsolute(path)) {
        dir = std.Io.Dir.openDirAbsolute(io, path, .{
            .iterate = true,
        }) catch null;
        if (dir == null) {
            try createDirPath(mem, path);
            dir = try std.Io.Dir.openDirAbsolute(io, path, .{
                .iterate = true,
            });
        }
    } else {
        dir = std.Io.Dir.cwd().openDir(io, path, .{
            .iterate = true,
        }) catch null;
        if (dir == null) {
            try std.Io.Dir.cwd().createDirPath(io, path);
            dir = try std.Io.Dir.cwd().openDir(io, path, .{});
        }
    }
    return Dir{
        .dir = dir.?,
        .mem = mem,
        .io = io,
    };
}
pub fn d(self: *Dir) void {
    self.dir.close(self.io);
    self.* = undefined;
}

pub fn exist(self: Dir, sub_path: []const u8) bool {
    self.dir.access(self.io, sub_path, .{}) catch return false;
    return true;
}
pub fn createDir(self: *Dir, sub_path: []const u8) !void {
    try self.dir.createDirPath(self.io, sub_path);
}
pub fn deleteDir(self: *Dir, sub_path: []const u8) !void {
    try self.dir.deleteDir(self.io, sub_path);
}
pub fn deleteDirAll(self: *Dir, sub_path: []const u8) !void {
    try self.dir.deleteTree(self.io, sub_path);
}
pub fn openDir(self: *Dir, sub_path: []const u8) OpenDirError!Dir {
    const dir = try self.dir.openDir(self.io, sub_path, .{
        .iterate = true,
    });
    return Dir{
        .dir = dir,
        .mem = self.mem,
        .io = self.io,
    };
}
pub fn openDir2(self: *Dir, sub_path: []const u8, options: OpenOptions) OpenDirError!Dir {
    const dir = try self.dir.openDir(self.io, sub_path, options);
    return Dir{
        .dir = dir,
        .mem = self.mem,
        .io = self.io,
    };
}
pub fn getAbsPath(self: Dir) ![]u8 {
    var buffer: [1024]u8 = undefined;
    const len = try self.dir.realPath(self.io, &buffer);
    const absolute_path = buffer[0..len];
    return try String.copyStr(self.mem, absolute_path);
}
pub fn iter(self: Dir) Iterator {
    return self.dir.iterate();
}
pub fn createFile(self: *Dir, sub_path: []const u8) !File {
    return try self.createFile2(sub_path, .{
        .read = true,
        .truncate = true,
    });
}
pub fn createFile2(self: *Dir, sub_path: []const u8, flags: File.CreateFileOptions) !File {
    const file = try self.dir.createFile(self.io, sub_path, flags);
    return File{
        .file = file,
        .mem = self.mem,
        .io = self.io,
    };
}
pub fn openFile(self: *Dir, sub_path: []const u8) !File {
    const file = try self.dir.openFile(self.io, sub_path, .{
        .mode = .read_write,
    });
    return File{
        .file = file,
        .mem = self.mem,
        .io = self.io,
    };
}
pub fn openFile2(self: *Dir, sub_path: []const u8, options: OpenFileOptions) !File {
    const file = try self.dir.openFile(self.io, sub_path, options);
    return File{
        .file = file,
        .mem = self.mem,
        .io = self.io,
    };
}
pub fn readFile(self: *Dir, sub_path: []const u8, buffer: []u8) ![]u8 {
    return try self.dir.readFile(sub_path, buffer);
}
pub fn deleteFile(self: *Dir, sub_path: []const u8) !void {
    return try self.dir.deleteFile(self.io, sub_path);
}
pub fn getCurrentDir(mem: *Mem) !Dir {
    const io = mem.io();
    const dir = std.Io.Dir.cwd();
    var buffer: [1024]u8 = undefined;
    const len = try dir.realPath(io, &buffer);
    const absolute_path = buffer[0..len];
    const dir2 = try std.Io.Dir.openDirAbsolute(io, absolute_path, .{
        .iterate = true,
    });
    return Dir{
        .dir = dir2,
        .mem = mem,
        .io = io,
    };
}

/// get a temp dir's absolute path
pub fn getTmpDir(mem: *Mem) !Dir {
    const io = mem.io();
    const random_dir_name = try getRandName(mem.allocator(), 16);
    defer mem.free2(random_dir_name);
    const temp_dir_path = try Fs.joinPath(mem, &.{ ".cache/tmp", random_dir_name });
    defer mem.free2(temp_dir_path);
    const cwd = std.Io.Dir.cwd();
    const dir = try cwd.createDirPathOpen(io, temp_dir_path, .{ .open_options = .{ .iterate = true } });
    //try cwd.createDirPath(io, temp_dir_path);
    //var buffer: [1024]u8 = undhefined;
    //const len = try cwd.realPath(io, &buffer);
    //var absolute_path = buffer[0..len];
    //absolute_path = try Fs.joinPath(mem, &.{absolute_path, temp_dir_path});
    //std.debug.print("absolute_pat={s}\n", .{absolute_path});
    //const dir = try std.Io.Dir.openDirAbsolute(io, absolute_path, .{.iterate = true});
    return Dir{ .dir = dir, .mem = mem, .io = io };
}
fn getRandName(alloc: std.mem.Allocator, length: usize) ![]u8 {
    var rand = std.Random.DefaultPrng.init(0);
    const r = rand.random();
    const char_set = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";

    const result = try alloc.alloc(u8, length);
    for (result) |*c| {
        c.* = char_set[r.uintLessThan(usize, char_set.len)];
    }

    return result;
}

pub fn copyFile(mem: *Mem, source_path: []const u8, dest_path: []const u8) CopyFileError!void {
    try std.Io.Dir.copyFileAbsolute(source_path, dest_path, mem.io(), .{});
}
pub fn copyFile2(mem: *Mem, source_path: []const u8, dest_path: []const u8, options: CopyFileOptions) CopyFileError!void {
    try std.Io.Dir.copyFileAbsolute(source_path, dest_path, mem.io(), options);
}
pub fn openDirPath(mem: *Mem, absolute_path: []const u8) !Dir {
    const io = mem.io();
    const dir = try std.Io.Dir.openDirAbsolute(io, absolute_path, .{
        .iterate = true,
    });
    return Dir{
        .dir = dir,
        .mem = mem,
        .io = io,
    };
}
pub fn openDirPath2(mem: *Mem, absolute_path: []const u8, options: OpenOptions) !Dir {
    const io = mem.io();
    const dir = try std.Io.Dir.openDirAbsolute(io, absolute_path, options);
    return Dir{
        .dir = dir,
        .mem = mem,
        .io = io,
    };
}
pub fn createDirPath(mem: *Mem, absolute_path: []const u8) !void {
    const io = mem.io();
    try std.Io.Dir.createDirAbsolute(io, absolute_path, .default_file);
}
pub fn createDirPathAll(mem: *Mem, absolute_path: []const u8) !void {
    if (!Fs.isAbsPath(absolute_path)) return error.NotAbsolutePath;
    const io = mem.io();
    const new_path = try String.replaceStr(mem, absolute_path, "\\", "/");
    defer mem.free2(new_path);
    const dir_name_array = try String.splitStr(mem, new_path, "/");
    defer mem.free2(dir_name_array);
    for (dir_name_array, 0..) |_, index| {
        const dir_path = try Fs.joinPath(mem, dir_name_array[0 .. index + 1]);
        defer mem.free2(dir_path);
        if (!existPath(mem, dir_path)) {
            try std.Io.Dir.createDirAbsolute(io, dir_path, .default_file);
        }
    }
}
pub fn renamePath(mem: *Mem, old_absolute_path: []const u8, new_absolute_path: []const u8) !void {
    const io = mem.io();
    return try std.Io.Dir.renameAbsolute(old_absolute_path, new_absolute_path, io);
}
pub fn existPath(mem: *Mem, absolute_path: []const u8) bool {
    const io = mem.io();
    std.Io.Dir.cwd().access(io, absolute_path, .{}) catch return false;
    return true;
}
pub fn deleteDirPath(mem: *Mem, absolute_path: []const u8) !void {
    const io = mem.io();
    try std.Io.Dir.deleteDirAbsolute(io, absolute_path);
}
pub fn deleteAll(mem: *Mem, absolute_path: []const u8) !void {
    const io = mem.io();
    const dir = try std.Io.Dir.openDirAbsolute(io, absolute_path, .{});
    try dir.deleteTree(io, absolute_path);
}

const Dir = @This();
