const System = @import("../../System.zig");
const Mem = System.Mem;
const DataType = System.DataType;
const String = DataType.String;
const List = DataType.List;

mem: *Mem,
code_line_list: List.t([]const u8),

pub fn a(mem: *Mem) TargetCode {
    const self = TargetCode{
        .mem = mem,
        .code_line_list = List.t([]const u8).a(mem),
    };
    return self;
}
pub fn d(self: *TargetCode) void {
    for (self.code_line_list.values()) |value| {
        self.mem.free2(value);
    }
    self.code_line_list.d();
    self.* = undefined;
}

pub fn appendCodeLineList(self: *TargetCode, line: []const u8) !void {
    try self.code_line_list.add(try String.copyStr(self.mem, line));
}

const TargetCode = @This();
