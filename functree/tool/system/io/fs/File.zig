const Mem = @import("../../Mem.zig");
const String = @import("../../datatype/String.zig");
const Fs = @import("../Fs.zig");
const Dir = @import("Dir.zig");

const std = @import("std");

pub const Reader = std.Io.File.Reader;
pub const Writer = std.Io.File.Writer;

pub const Kind = std.Io.File.Kind;
pub const CreateFileOptions = std.Io.Dir.CreateFileOptions;
pub const OpenFileOptions = std.Io.Dir.OpenFileOptions;
pub const OpenFileError = std.Io.File.OpenError;
pub const WriteFileOptions = std.Io.Dir.WriteFileOptions;
pub const DeleteFileError = std.Io.Dir.DeleteFileError;
pub const Stat = std.Io.File.Stat;

file: std.Io.File,
mem: *Mem,
io: std.Io,
reader: ?Reader = null,

pub fn a(mem: *Mem, file_path: []const u8) !File {
    const io = mem.io();
    return a2(mem, file_path, io);
}
pub fn a2(mem: *Mem, file_path: []const u8, io: std.Io) !File {
    var file: ?std.Io.File = null;
    var absolute_path = file_path;
    if (std.fs.path.isAbsolute(file_path)) {
        file = std.Io.Dir.openFileAbsolute(io, file_path, .{
            .mode = .read_write,
        }) catch null;
    } else {
        file = std.Io.Dir.cwd().openFile(io, file_path, .{
            .mode = .read_write,
        }) catch null;
        if (file == null) {
            var dir = try Dir.getCurrentDir(mem);
            defer dir.d();
            const dir_path = try dir.getAbsPath();
            defer mem.free2(dir_path);
            absolute_path = Fs.joinPath(mem, &.{ dir_path, file_path }) catch unreachable;
        }
    }
    if (file == null) {
        return try create(mem, absolute_path);
    } else {
        return File{
            .file = file.?,
            .mem = mem,
            .io = io,
        };
    }
}
pub fn d(self: *File) void {
    self.file.close(self.io);
    if (self.reader != null) {
        self.mem.free2(self.reader.?.interface.buffer);
    }
    self.* = undefined;
}

pub fn len(self: File) !u64 {
    return try self.file.length(self.mem.io());
}
pub fn stat(self: File) !Stat {
    return try self.file.stat(self.mem.io());
}
pub fn read(self: *File, buffer: []u8) !usize {
    if (self.reader == null) {
        self.reader = self.file.reader(self.io, &.{});
    }
    return try self.reader.?.interface.readSliceShort(buffer);
}
pub fn nextLine(self: *File) !?[]u8 {
    if (self.reader == null) {
        const file_len = try self.len();
        if (file_len == 0) return null;
        const read_buf = try self.mem.alloc2(u8, file_len);
        self.reader = self.file.reader(self.io, read_buf);
    }
    return try self.reader.?.interface.takeDelimiter('\n');
}
pub fn readAll(self: File) ![]u8 {
    const file_len = try self.file.length(self.io);
    if (file_len == 0) return "";
    const buffer = try self.mem.alloc2(u8, file_len);
    const n = try self.file.readPositionalAll(self.io, buffer, 0);
    if (n == 0) {
        return "";
    } else {
        return buffer;
    }
}
pub fn append(self: File, value: []const u8) !void {
    const offset = try self.len();
    try self.file.writePositionalAll(self.io, value, offset);
}
pub fn writeAll(self: File, value: []const u8) !void {
    var writer = self.file.writer(self.io, &.{});
    try writer.interface.writeAll(value);
    try writer.end();
}
pub fn create(mem: *Mem, absolute_path: []const u8) OpenFileError!File {
    const io = mem.io();
    return try create2(mem, absolute_path, io);
}
pub fn create2(mem: *Mem, absolute_path: []const u8, io: std.Io) OpenFileError!File {
    return try create3(mem, absolute_path, io, .{
        .read = true,
        .truncate = true,
    });
}
pub fn create3(mem: *Mem, absolute_path: []const u8, io: std.Io, flags: CreateFileOptions) OpenFileError!File {
    const file = try std.Io.Dir.createFileAbsolute(io, absolute_path, flags);
    return File{
        .file = file,
        .mem = mem,
        .io = io,
    };
}
pub fn delete(mem: *Mem, absolute_path: []const u8) DeleteFileError!void {
    try std.Io.Dir.deleteFileAbsolute(mem.io(), absolute_path);
}

pub fn open(mem: *Mem, file_path: []const u8) OpenFileError!File {
    const io = mem.io();
    var file: ?std.Io.File = null;
    if (std.fs.path.isAbsolute(file_path)) {
        file = try std.Io.Dir.openFileAbsolute(io, file_path, .{
            .mode = .read_write,
        });
    } else {
        file = try std.Io.Dir.cwd().openFile(io, file_path, .{
            .mode = .read_write,
        });
    }
    return File{
        .file = file.?,
        .mem = mem,
        .io = io,
    };
}
pub fn open2(mem: *Mem, file_path: []const u8, io: std.Io) OpenFileError!File {
    var file: ?std.Io.File = null;
    if (std.fs.path.isAbsolute(file_path)) {
        file = try std.Io.Dir.openFileAbsolute(io, file_path, .{
            .mode = .read_write,
        });
    } else {
        file = try std.Io.Dir.cwd().openFile(io, file_path, .{
            .mode = .read_write,
        });
    }
    return File{
        .file = file.?,
        .mem = mem,
        .io = io,
    };
}

const File = @This();
