pub const TargetCode = @import("gen/TargetCode.zig");
pub const GenZigCode = @import("gen/GenZigCode.zig");

const System = @import("../System.zig");
const Mem = System.Mem;
const DataType = System.DataType;
const List = DataType.List;

const Func = @import("Func.zig");

pub fn genTargetCodeList(mem: *Mem, _func: Func) !List.t(TargetCode) {
    var gen = GenZigCode.a(mem, _func);
    defer gen.d();
    return try gen.genTargetCodeList();
}
pub const GenError = error{
    invalid_code_type,
    open_include_file_fail,
    out_of_memory,
};
pub fn getErrorText(err: GenError) []const u8 {
    switch (err) {
        GenError.invalid_code_type => return "invalid_code_type",
        GenError.open_include_file_fail => return "open_include_file_fail",
        GenError.out_of_memory => return "out_of_memory",
    }
}

const Gen = @This();
