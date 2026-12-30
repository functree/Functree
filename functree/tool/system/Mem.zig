pub const Allocator = std.mem.Allocator;
pub const Alignment = std.mem.Alignment;
pub const Stack = std.heap.FixedBufferAllocator;
pub const HeapArena = std.heap.ArenaAllocator;

const std = @import("std");
// pub const Heap = std.heap.GeneralPurposeAllocator(.{});
// pub const Heap = std.heap.DebugAllocator(.{});
pub const Heap = std.heap.SafeAllocator;

const FallbackAllocator = @import("mem/FallbackAllocator.zig");

const Io = @import("Io.zig");

my_allocator: ?Allocator = null,
heap: ?Heap = null,
heap_arena: ?HeapArena = null,
stack: ?Stack = null,
stack_heap: ?FallbackAllocator = null,
single_thread: bool = false,
is_stack: bool = false,
auto_free: bool = false,
threaded: ?std.Io.Threaded = null,
default_io: ?std.Io = null,

pub fn a() Mem {
    return Mem{
        .heap = .init(std.heap.page_allocator, .{}),
    };
}
pub fn f(self: *Mem) void {
    self.heap_arena = HeapArena.init(self.heap.?.allocator());
    self.auto_free = true;
}
pub fn s(self: *Mem, buffer: []u8) void {
    if (self.heap_arena == null) self.f();
    self.aStackHeap(buffer, false);
}
pub fn ss(self: *Mem, buffer: []u8) void {
    if (self.heap_arena == null) self.f();
    self.aStackHeap(buffer, true);
}

fn aStackHeap(self: *Mem, buffer: []u8, single_thread: bool) void {
    const fallback = FallbackAllocator{
        .buffer = buffer,
        .fallback_allocator = self.heap_arena.?,
        .fixed_buffer_allocator = undefined,
        .single_thread = single_thread,
    };
    self.stack_heap = fallback;
    self.single_thread = single_thread;
}
pub fn d(self: *Mem) void {
    if (self.stack_heap != null) {
        _ = self.stack_heap.?.fallback_allocator.deinit();
    }
    if (self.heap_arena != null) {
        self.heap_arena.?.deinit();
    }
    if (self.heap != null) {
        _ = self.heap.?.deinit();
    }
    if (self.stack != null) {
        self.stack.?.reset();
    }
    if (self.threaded != null) {
        self.threaded.?.deinit();
    }
}

pub fn as(buffer: []u8) Mem {
    return aStack(buffer, false);
}
pub fn ass(buffer: []u8) Mem {
    return aStack(buffer, true);
}
fn aStack(buffer: []u8, single_thread: bool) Mem {
    return Mem{
        .stack = Stack.init(buffer),
        .single_thread = single_thread,
        .is_stack = true,
    };
}
pub fn rs(self: *Mem) void {
    self.stack.?.reset();
}
pub fn isSingleThread(self: Mem) bool {
    return self.single_thread;
}
pub fn isStack(self: Mem) bool {
    return self.is_stack;
}
pub fn allocator(self: *Mem) Allocator {
    if (self.my_allocator == null) {
        if (self.stack != null) {
            if (self.single_thread) {
                self.my_allocator = self.stack.?.allocator();
            } else {
                self.my_allocator = self.stack.?.threadSafeAllocator();
            }
        } else if (self.stack_heap != null) {
            self.my_allocator = self.stack_heap.?.get();
        } else if (self.heap_arena != null) {
            self.my_allocator = self.heap_arena.?.allocator();
        } else {
            self.my_allocator = self.heap.?.allocator();
        }
    }
    return self.my_allocator.?;
}
pub fn alloc(self: *Mem, comptime T: type) !*T {
    return try self.allocator().create(T);
}
pub fn free(self: *Mem, ptr: anytype) void {
    self.allocator().destroy(ptr);
}
pub fn alloc2(self: *Mem, comptime T: type, n: usize) ![]T {
    return try self.allocator().alloc(T, n);
}
pub fn free2(self: *Mem, array: anytype) void {
    self.allocator().free(array);
}
pub fn copy(self: *Mem, comptime T: type, m: []const T) ![]T {
    return try self.allocator().dupe(T, m);
}
pub fn io(self: *Mem) Io.StdIo {
    if (self.default_io) |my_io| {
        return my_io;
    } else {
        if (self.threaded == null) {
            self.threaded = .init(self.allocator(), .{});
        }
        return self.threaded.?.io();
    }
}
pub fn setIo(self: *Mem, default_io: Io.StdIo) void {
    self.default_io = default_io;
}
pub fn cpy(dest: anytype, source: anytype) void {
    @memcpy(dest, source);
}
pub fn cpy2(dest: anytype, source: anytype, from: u32, to: u32) void {
    if (to >= source.len) {
        @memcpy(dest, source[from..]);
    } else {
        @memcpy(dest, source[from..to]);
    }
}
pub fn move(dest: anytype, source: anytype) void {
    @memmove(dest, source);
}
pub fn fill(array: anytype, value: anytype) void {
    @memset(array, value);
}

pub fn sort(
    comptime T: type,
    items: []T,
    context: anytype,
    comptime lessThanFn: fn (@TypeOf(context), lhs: T, rhs: T) bool,
) void {
    std.mem.sort(T, items, context, lessThanFn);
}

pub fn sortAsc(comptime T: type, items: []T) void {
    std.mem.sort(T, items, {}, std.sort.asc(T));
}
pub fn sortDesc(comptime T: type, items: []T) void {
    std.mem.sort(T, items, {}, std.sort.desc(T));
}
pub fn toHexLower(input: anytype) [*]u8 {
    return std.fmt.bytesToHex(input, .lower);
}
pub fn toHexUpper(input: anytype) [*]u8 {
    return std.fmt.bytesToHex(input, .upper);
}

const Mem = @This();
