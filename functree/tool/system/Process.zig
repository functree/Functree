const Mem = @import("Mem.zig");
const Console = @import("io/Console.zig");

const std = @import("std");

pub const Init = std.process.Init;
pub const Args = std.process.Args;
pub const Environ = std.process.Environ;
pub const RunResult = std.process.RunResult;
pub const Term = std.process.Child.Term;

/// run process
pub fn run(mem: *Mem, argv: []const []const u8) !RunResult {
    const io = mem.io();
    const allocator = mem.allocator();
    return try std.process.run(allocator, io, .{
        .argv = argv,
    });
}
pub fn run2(mem: *Mem, argv: []const []const u8, timeout_ns: i64) !RunResult {
    const io = mem.io();
    const allocator = mem.allocator();
    const timeout: std.Io.Timeout = .{ .duration = .{
        .clock = .awake,
        .raw = .fromNanoseconds(timeout_ns),
    } };

    return try std.process.run(allocator, io, .{
        .argv = argv,
        .timeout = timeout,
    });
}
pub fn run3(mem: *Mem, argv: [][]const u8, environ_map: *Environ.Map) !Term {
    const io = mem.io();
    const term_result = (term: {
        _ = try io.lockStderr(&.{}, .no_color);
        defer io.unlockStderr();

        var child = std.process.spawn(io, .{
            .argv = argv,
            .environ_map = environ_map,
            .stdin = .inherit,
            .stdout = .inherit,
            .stderr = .inherit,
        }) catch |err| break :term err;
        defer child.kill(io);

        break :term child.wait(io);
    });

    return term_result;
}
/// Exits all threads of the program with the specified status code.
pub fn exit(status: u8) noreturn {
    std.process.exit(status);
}

const Process = @This();
