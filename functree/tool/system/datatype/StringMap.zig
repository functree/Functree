const Mem = @import("../Mem.zig");

const std = @import("std");

pub fn t(comptime V: type) type {
    return struct {
        const Self = @This();
        mem: *Mem,
        map: std.StringHashMap(V),

        /// free memory by caller
        pub fn a(mem: *Mem) Self {
            const map = std.StringHashMap(V).init(mem.allocator());
            return Self{
                .mem = mem,
                .map = map,
            };
        }
        /// Release the backing array and invalidate this map.
        /// This does *not* deinit keys, values, or the context!
        /// If your keys or values need to be released, ensure
        /// that that is done before calling this function.
        pub fn d(self: *Self) void {
            self.map.deinit();
        }

        pub fn clone(self: Self) !Self {
            return try self.map.clone();
        }

        /// Return the number of items in the map.
        pub fn count(self: Self) u32 {
            return self.map.count();
        }
        /// Check if the map contains a key
        pub fn hasKey(self: Self, key: []const u8) bool {
            return self.map.contains(key);
        }
        pub fn get(self: Self, key: []const u8) ?V {
            return self.map.get(key);
        }
        pub fn getPtr(self: Self, key: []const u8) ?*V {
            return self.map.getPtr(key);
        }
        pub fn add(self: *Self, key: []const u8, value: V) !void {
            return try self.map.put(key, value);
        }
        pub fn remove(self: *Self, key: []const u8) bool {
            return self.map.remove(key);
        }
        pub fn clear(self: *Self) bool {
            return self.map.clearRetainingCapacity();
        }
        // pub fn iter(self: Self) std.StringHashMap(V).Iterator {
        //     return self.map.iterator();
        // }
        pub fn keys(self: Self) ![]const []const u8 {
            var key_array = try self.mem.alloc2([]const u8, self.count());
            var key_iter = self.map.keyIterator();
            var i: usize = 0;
            while (key_iter.next()) |key| {
                key_array[i] = key.*;
                i += 1;
            }
            return key_array;
        }
        pub fn values(self: Self) ![]const V {
            var value_array = try self.mem.alloc2(V, self.count());
            var value_iter = self.map.valueIterator();
            var i: usize = 0;
            while (value_iter.next()) |value| {
                value_array[i] = value.*;
                i += 1;
            }
            return value_array;
        }
    };
}

const StringMap = @This();
