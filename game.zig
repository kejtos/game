const std = @import("std");
const rl = @import("raylib-zig");

const fps: u16 = 60;
const width: u16 = 1280;
const height: u16 = 720;


pub fn main() !void {
    std.debug.print("Hello wortd!\n", .{});
    rl.initWindow(width, height, "Los Testos");
    rl.setTargetFPS(fps);

    while (!rl.windowShouldClose()) {
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(rl.Color.white);
    }
}

