const std = @import("std");
const rl = @import("raylib");
const rg = @import("raygui");

const math = std.math;
const rand = std.Random;

const random = std.crypto.random;


const Config = struct {
    fps: i32 = 240,
    speed: f32 = 1000,
    window_width: i32 = 1280,
    window_height: i32 = 720,
};

const Window = struct {
    width: i32,
    height: i32,
    color: rl.Color,
    center: Point,
};

const Point = struct {x: f32, y: f32};


const food_width: i32 = 30;
const food_height: i32 = 30;

const poison_width: i32 = 30;
const poison_height: i32 = 30;

const head_width: i32 = 50;
const head_height: i32 = 50;

const game_over: [9]u8 = "Game Over";
const game_over_font_size: i32 = 20;
const game_over_height: i32 = rl.measureText(game_over, game_over_font_size);



// fn end() !void {
//     rl.drawText(game_over, , posY: i32, 12, color: Color)
// }
var dropdown_edit: bool = false;
const options = "60;120;144;240";
var fps_dropdown: i32 = 3;

var x_move: f32 = undefined;
var y_move: f32 = undefined;
pub fn main() !void {
    var current_settings = Config {
        .fps = 240,
        .speed = 1000,
        .window_width = 1280,
        .window_height = 720,
    };

    const window = Window {
        .width = current_settings.window_width,
        .height = current_settings.window_height,
        .color = rl.Color.light_gray,
        .center = Point{.x = @divExact(@as(f32, @floatFromInt(current_settings.window_width)), 2.0), .y = @divExact(@as(f32, @floatFromInt(current_settings.window_height)), 2.0)},
    };

    rl.initWindow(window.width, window.height, "Los Testos");
    rl.setTargetFPS(current_settings.fps);


    x_move = @floatFromInt(window.width-food_width);
    y_move = @floatFromInt(window.height-food_height);

    var head = rl.Rectangle {
        .x = window.center.x,
        .y = window.center.y,
        .width = head_width,
        .height = head_height,
    };

    var food = rl.Rectangle {
        .x = rand.float(random, f32)*x_move,
        .y = rand.float(random, f32)*y_move,
        .width = food_width,
        .height = food_height,
    };

    x_move = @floatFromInt(window.width-poison_width);
    y_move = @floatFromInt(window.height-poison_height);

    // poison.x = rand.float(random, f32)*x_move;
    // poison.y = rand.float(random, f32)*y_move;
    var poison = rl.Rectangle {
        .x = rand.float(random, f32)*x_move,
        .y = rand.float(random, f32)*y_move,
        .width = poison_width,
        .height = poison_height,
    };

    while (!rl.windowShouldClose()) {
        if (rl.checkCollisionRecs(poison, food)) {
            if (food.x > window.center.x) {
                poison.x -= food.width;
            } else {
                poison.x += food.width;
            }
            if (food.y > window.center.y) {
                poison.y -= food.height;
            } else {
                poison.y += food.height;
            }
        }

        rl.beginDrawing();
        defer rl.endDrawing();

        rl.drawFPS(10, 10);
        if (rg.dropdownBox(
            rl.Rectangle{ .x = 120, .y = 10, .width = 100, .height = 20 },
            options,
            &fps_dropdown,
            dropdown_edit,
        ) != 0) {
            dropdown_edit = !dropdown_edit;
            if (!dropdown_edit) {
                current_settings.fps = switch (fps_dropdown) {
                    0 => 60,
                    1 => 120,
                    2 => 144,
                    3 => 240,
                    else => unreachable,
                };
                rl.setTargetFPS(current_settings.fps);
    }
        }

        const update_pos: f32 = current_settings.speed * rl.getFrameTime();

        rl.clearBackground(rl.Color.dark_gray);


        if (rl.isKeyDown(.right)) {
            if (head.x + head.width + update_pos <= @as(f32, @floatFromInt(window.width))){
                head.x += update_pos;
            } else {
                head.x = @as(f32, @floatFromInt(window.width - head_width));
            }
        }

        if (rl.isKeyDown(.left)) {
            head.x = if (head.x - update_pos >= 0) head.x - update_pos else 0;
        }

        if (rl.isKeyDown(.up)) {
            head.y = if (head.y - update_pos >= 0) head.y - update_pos else 0;
        }

        if (rl.isKeyDown(.down))  {
            if (head.y + head.height + update_pos <= @as(f32, @floatFromInt(window.height))){
                head.y += update_pos;
            } else {
                head.y = @as(f32, @floatFromInt(window.height - head_height));
            }
        }

        rl.drawRectangleRec(food, rl.Color.sky_blue);
        rl.drawRectangleRec(head, rl.Color.dark_green);
        rl.drawRectangleRec(poison, rl.Color.red);

        if (rl.checkCollisionRecs(head, food)) {
            x_move = @floatFromInt(window.width-food_width);
            y_move = @floatFromInt(window.height-food_height);
            food.x = rand.float(random, f32)*x_move;
            food.y = rand.float(random, f32)*y_move;
        }

        if (rl.checkCollisionRecs(head, poison)) {
            x_move = @floatFromInt(window.width-poison_width);
            y_move = @floatFromInt(window.height-poison_height);
            poison.x = rand.float(random, f32)*x_move;
            poison.y = rand.float(random, f32)*y_move;
        }
    }
}
