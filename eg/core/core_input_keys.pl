use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - input keys
# https://github.com/raysan5/raylib/blob/master/examples/core/core_input_keys.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - input keys' );
my $ballPosition = { x => $screenWidth / 2, y => $screenHeight / 2 };
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $ballPosition->{x} += 2.0 if IsKeyDown(KEY_RIGHT);
    $ballPosition->{x} -= 2.0 if IsKeyDown(KEY_LEFT);
    $ballPosition->{y} -= 2.0 if IsKeyDown(KEY_UP);
    $ballPosition->{y} += 2.0 if IsKeyDown(KEY_DOWN);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'move the ball with arrow keys', 10, 10, 20, DARKGRAY() );
    DrawCircleV( $ballPosition, 50, MAROON() );
    EndDrawing();
}
CloseWindow();
