pub const Code = @import("func/Code.zig");
pub const DependFunc = @import("func/DependFunc.zig");
pub const Node = @import("func/Node.zig");
pub const Token = @import("func/Token.zig");
const TokenIndex = Token.TokenIndex;

const System = @import("../System.zig");
const Mem = System.Mem;
const DataType = System.DataType;
const String = DataType.String;
const List = DataType.List;

mem: *Mem,
func_path: []const u8,
full_name: []const u8,
is_main_func: bool,
token_list: List.t(Token),
code_list: List.t(Code),
depend_func_list: List.t(DependFunc),

pub fn a(mem: *Mem, func_path: []const u8, is_main_func: bool) Func {
    const self = Func{
        .mem = mem,
        .func_path = func_path,
        .full_name = getFuncFullName(mem, func_path) catch "",
        .is_main_func = is_main_func,
        .token_list = List.t(Token).a(mem),
        .code_list = List.t(Code).a(mem),
        .depend_func_list = List.t(DependFunc).a(mem),
    };
    return self;
}

pub fn getFuncFullName(mem: *Mem, func_path: []const u8) ![]const u8 {
    const suffix_pos = String.lastIndexOfStr(func_path, ".");
    var func_name = try String.copyStr(mem, func_path[0..suffix_pos.?]);
    func_name = try String.replaceStr(mem, func_name, "/", ".");
    func_name = try String.replaceStr(mem, func_name, "\\", ".");
    return func_name;
}
pub fn appendCodeList(self: *Func, statement: Code) !void {
    try self.code_list.add(statement);
}
pub fn appendDependList(self: *Func, depend_func: DependFunc) !void {
    try self.depend_func_list.add(depend_func);
}

const Func = @This();
