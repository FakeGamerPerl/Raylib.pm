use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - window web
# https://github.com/raysan5/raylib/blob/master/examples/core/core_window_web.c
# NOTE: web main-loop structure is desktop-only in this port.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - window web' );
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Welcome to raylib web structure!', 220, 200, 20, SKYBLUE() );
    EndDrawing();
}
CloseWindow();
