use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - basic window
# https://github.com/raysan5/raylib/blob/master/examples/core/core_basic_window.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - basic window' );
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Congrats! You created your first window!', 190, 200, 20, LIGHTGRAY() );
    EndDrawing();
}
CloseWindow();
