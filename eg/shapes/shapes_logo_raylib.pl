use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - logo raylib
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_logo_raylib.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - logo raylib' );
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangle( int( $screenWidth / 2 - 128 ), int( $screenHeight / 2 - 128 ), 256, 256, BLACK() );
    DrawRectangle( int( $screenWidth / 2 - 112 ), int( $screenHeight / 2 - 112 ), 224, 224, RAYWHITE() );
    DrawText( 'raylib',                 int( $screenWidth / 2 - 44 ), int( $screenHeight / 2 + 48 ), 50, BLACK() );
    DrawText( 'this is NOT a texture!', 350,                          370,                           10, GRAY() );
    EndDrawing();
}
CloseWindow();
