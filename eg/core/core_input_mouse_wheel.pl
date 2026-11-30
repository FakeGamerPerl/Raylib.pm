use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - input mouse wheel
# https://github.com/raysan5/raylib/blob/master/examples/core/core_input_mouse_wheel.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - input mouse wheel' );
my $boxPositionY = int( $screenHeight / 2 - 40 );
my $scrollSpeed  = 4;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $boxPositionY -= int( GetMouseWheelMove() * $scrollSpeed );
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangle( int( $screenWidth / 2 - 40 ), $boxPositionY, 80, 80, MAROON() );
    DrawText( 'Use mouse wheel to move the cube up and down!',  10, 10, 20, GRAY() );
    DrawText( sprintf( 'Box position Y: %03i', $boxPositionY ), 10, 40, 20, LIGHTGRAY() );
    EndDrawing();
}
CloseWindow();
