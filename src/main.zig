const rl = @cImport({
    @cInclude("raylib.h");
});
const std = @import("std");

const isDebug: bool = true;

const gridSpace: comptime_int = 16;
const screenWidth: comptime_int = gridSpace * 26;
const screenHeight: comptime_int = gridSpace * 24;
const numberRow: comptime_int = screenWidth / gridSpace;
const numberColumn: comptime_int = screenHeight / gridSpace;

const Shape = struct {
    rectangle: rl.Rectangle,
    color: rl.Color,
    timer: u8 = 0,
    timerComplete: bool = false,
    isActive: bool = true,

    fn updateSelf(self: *Shape) void {
        self.moveSelf();
        self.checkCollision();
        self.updateTimer();
    }

    fn moveSelf(self: *Shape) void {
        rl.DrawRectangleRec(self.rectangle, self.color);
        if (self.timerComplete and self.isActive) {
            self.rectangle.y += gridSpace;
            if (rl.IsKeyDown(rl.KEY_RIGHT)) {
                self.rectangle.x += gridSpace;
            }
            if (rl.IsKeyDown(rl.KEY_LEFT)) {
                self.rectangle.x -= gridSpace;
            }
            if (rl.IsKeyDown(rl.KEY_DOWN)) {
                self.timer += 20;
            }
        }
    }

    fn updateTimer(self: *Shape) void {
        if (self.isActive) {
            self.timerComplete = false;
            self.timer += 1;
            if (self.timer >= 24) {
                self.timer = 0;
                self.timerComplete = true;
            }
        }
    }

    fn checkCollision(self: *Shape) void {
        if (self.rectangle.y + self.rectangle.height > screenHeight) {
            self.isActive = false;
            self.rectangle.y = screenHeight - self.rectangle.height;
        }
    }
};

pub fn main() !void {
    // Initialization
    //--------------------------------------------------------------------------------------
    var currentShape: Shape = Shape{
        .rectangle = .{ .x = 0, .y = 0, .height = gridSpace * 2, .width = gridSpace * 2 },
        .color = rl.PURPLE,
    };

    rl.InitWindow(screenWidth, screenHeight, "Tetris");
    defer rl.CloseWindow(); // Close window and OpenGL context

    rl.SetTargetFPS(60); // Set our game to run at 60 frames-per-second
    //--------------------------------------------------------------------------------------

    // Main game loop
    while (!rl.WindowShouldClose()) { // Detect window close button or ESC key
        // Update
        //----------------------------------------------------------------------------------
        // TODO: Update your variables here
        //----------------------------------------------------------------------------------

        // Draw
        //----------------------------------------------------------------------------------
        rl.BeginDrawing();
        defer rl.EndDrawing();

        rl.ClearBackground(rl.ORANGE);

        if (isDebug) {
            drawGrid();
        }

        currentShape.updateSelf();
        //----------------------------------------------------------------------------------
    }
}

fn drawGrid() void {
    for (0..numberColumn) |j| {
        for (0..numberRow) |i| {
            const x: i32 = @intCast(i * gridSpace);
            const y: i32 = @intCast(j * gridSpace);
            rl.DrawRectangleLines(x, y, gridSpace, gridSpace, rl.RAYWHITE);
        }
    }
}
