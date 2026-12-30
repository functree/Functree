const Mem = @import("../Mem.zig");

const std = @import("std");

pub fn t(comptime T: type) type {
    return struct {
        const Self = @This();
        mem: *Mem,
        list: std.ArrayList(T) = .empty,

        /// free memory by caller.
        pub fn a(mem: *Mem) Self {
            return Self{
                .mem = mem,
            };
        }
        pub fn a2(mem: *Mem, slice: []T) !Self {
            var self = Self{
                .mem = mem,
            };
            try self.list.insertSlice(self.mem.allocator(), 0, slice);
            return self;
        }
        /// Release all allocated memory
        pub fn d(self: *Self) void {
            self.list.deinit(self.mem.allocator());
            self.* = undefined;
        }

        pub fn clone(self: Self) !Self {
            const list = try self.list.clone(self.mem.allocator());
            return Self{
                .mem = self.mem,
                .list = list,
            };
        }

        pub fn values(self: Self) []T {
            return self.list.items;
        }
        pub fn count(self: Self) usize {
            return self.list.items.len;
        }
        pub fn add(self: *Self, value: T) !void {
            try self.list.append(self.mem.allocator(), value);
        }
        pub fn add2(self: *Self, i: usize, value: T) !void {
            try self.list.insert(self.mem.allocator(), i, value);
        }
        pub fn addArray(self: *Self, slice: []const T) !void {
            try self.list.appendSlice(self.mem.allocator(), slice);
        }
        pub fn addArray2(self: *Self, i: usize, slice: []const T) !void {
            try self.list.insertSlice(self.mem.allocator(), i, slice);
        }
        /// Remove the element at index `i`, shift elements after index
        /// `i` forward, and return the removed element.
        /// Invalidates element pointers to end of list.
        /// This operation is O(N).
        /// This preserves item order. Use `swapRemove` if order preservation is not important.
        /// Asserts that the index is in bounds.
        /// Asserts that the list is not empty.
        pub fn remove(self: *Self, i: usize) T {
            return self.list.orderedRemove(i);
        }
        /// Remove and return the last element from the list, or return `null` if list is empty.
        /// Invalidates element pointers to the removed element, if any.
        pub fn pop(self: *Self) ?T {
            return self.list.pop();
        }
        /// Invalidates all element pointers.
        pub fn clear(self: *Self) void {
            return self.list.clearAndFree(self.mem.allocator());
        }
        /// Reduce allocated capacity to new_len.
        pub fn reduceTo(self: *Self, new_len: usize) void {
            return self.list.shrinkAndFree(self.mem.allocator(), new_len);
        }
        pub fn toArray(self: *Self) ![]T {
            return try self.list.toOwnedSlice(self.mem.allocator());
        }
    };
}

const List = @This();
