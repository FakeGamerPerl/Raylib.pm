use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - outlines thickness
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_outlines_thickness.c
# Adapted: raygui slider replaced with keyboard controls.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - outlines thickness' );
my $thick = 5.0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $thick += 0.5 if IsKeyDown(KEY_UP);
    $thick -= 0.5 if IsKeyDown(KEY_DOWN);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( sprintf( "Thickness: %.2f (UP/DOWN)", $thick ), 290, 50, 20, DARKGRAY() );
    DrawRectangle( 35, 180, 220, 220, LIGHTGRAY() );
    DrawRectangleLinesEx( { x => 35, y => 180, width => 220, height => 220 }, $thick, BLUE() );
    DrawText( 'DrawRectangleLinesEx()', 35, 160, 10, BLACK() );
    DrawRectangleRounded( { x => 290, y => 180, width => 220, height => 220 }, 0.2, 9, LIGHTGRAY() );
    DrawRectangleRoundedLinesEx( { x => 290, y => 180, width => 220, height => 220 }, 0.2, 9, $thick, BLUE() );
    DrawText( 'DrawRectangleRoundedLinesEx()', 290, 160, 10, BLACK() );
    DrawCircle( 655, 290, 110, LIGHTGRAY() );

    # DrawCircleLinesEx not in raylib 6.0; emulate with ring/lines approximation
    DrawRing( { x => 655, y => 290 }, 110 - $thick / 2, 110 + $thick / 2, 0, 360, 72, BLUE() );
    DrawText( 'DrawCircleLinesEx() (emulated)', 545, 160, 10, BLACK() );
    EndDrawing();
}
CloseWindow();
