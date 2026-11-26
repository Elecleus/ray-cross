// SPDX-FileContributor: Zephyr Du <elecleus@outlook.com>
//
// SPDX-License-Identifier: GPL-3.0-or-later

pub const Chess = union(enum) {
    circle: Circle,
    square: Square,
    up_triangle: UpTriangle,
    left_triangle: LeftTriangle,
    right_triangle: RightTriangle,
    down_triangle: DownTriangle,

    const Circle = make_chess(
        &.{ .up_left, .up, .up_right, .left, .right, .down_left, .down, .down_right },
        &.{ .up_left, .up, .up_right, .left, .right, .down_left, .down, .down_right },
    );
    const Square = make_chess(
        &.{ .up, .left, .right, .down },
        &.{ .up, .left, .right, .down },
    );

    const up_triangle_in: []const Direction = &.{ .up_left, .up_right, .left, .right, .down };
    const up_triangle_out: []const Direction = &.{ .up_left, .up_right, .down };
    const UpTriangle = make_chess(&up_triangle_in, &up_triangle_out);

    const RightTriangle = make_chess(
        &Direction.turn_right90_all(&up_triangle_in, 1),
        &Direction.turn_right90_all(&up_triangle_out, 1),
    );

    const DownTriangle = make_chess(
        &Direction.turn_right90_all(&up_triangle_in, 2),
        &Direction.turn_right90_all(&up_triangle_out, 2),
    );

    const LeftTriangle = make_chess(
        &Direction.turn_right90_all(&up_triangle_in, 3),
        &Direction.turn_right90_all(&up_triangle_out, 3),
    );

    fn make_chess(
        comptime in_directions: []const Direction,
        comptime out_directions: []const Direction,
    ) type {
        return struct {
            const Self = @This();

            pub fn check_in(direction: Direction) bool {
                if (std.mem.findScalar(Direction, in_directions, direction) != null) {
                    return true;
                } else return false;
            }

            pub fn check_out(direction: Direction) bool {
                if (std.mem.findScalar(Direction, out_directions, direction) != null) {
                    return true;
                } else return false;
            }
        };
    }
};

pub const Board = struct {
    const HEIGHT = 6;
    const WIDTH = 5;

    data: [HEIGHT][WIDTH]*const Chess,
};

pub const Direction = enum(u3) {
    // zig fmt: off
    up_left   = 0, up   = 1,   up_right = 2,
    left      = 7,                right = 3,
    down_left = 6, down = 5, down_right = 4,
    // zig fmt: on

    fn turn_right45(self: Direction, times: u3) Direction {
        return @fromBackingInt(@backingInt(self) +% times);
    }

    fn turn_right90(self: Direction, times: u2) Direction {
        const times45: u3 = @intCast(times);
        return @fromBackingInt(@backingInt(self) +% (times45 * 2));
    }

    fn turn_right90_all(
        comptime source: *const []const Direction,
        comptime times: u2,
    ) [source.len]Direction {
        var result: [source.len]Direction = undefined;
        for (source.*, 0..) |s, i| {
            result[i] = s.turn_right90(times);
        }
        return result;
    }
};

const std = @import("std");

const assert = std.debug.assert;

test "test_square" {
    assert(Chess.Square.check_in(.up) == true);
    assert(Chess.Square.check_in(.down_right) == false);
    assert(Chess.Square.check_out(.down) == true);
    assert(Chess.Square.check_out(.up_left) == false);
}

test "test_triangle" {
    assert(Chess.RightTriangle.check_in(.up) == true);
    assert(Chess.RightTriangle.check_out(.up) == false);
    assert(Chess.RightTriangle.check_in(.right) == false);
}

test "direction_turn" {
    assert(Direction.up.turn_right45(0) == .up);
    assert(Direction.up.turn_right45(1) == .up_right);
    assert(Direction.up.turn_right45(5) == .down_left);
    assert(Direction.up.turn_right45(7) == .up_left);

    assert(Direction.up.turn_right90(0) == .up);
    assert(Direction.up.turn_right90(1) == .right);
    assert(Direction.up.turn_right90(2) == .down);
    assert(Direction.up.turn_right90(3) == .left);
}
