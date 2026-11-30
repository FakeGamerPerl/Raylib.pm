use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - polygon lines
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_polygon_lines.c
# Adapted: DrawCircleLinesEx not in raylib 6.0; emulated with DrawRing.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - polygon lines' );
my $thick    = 2;
my $rotation = 0.0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $thick++ if IsKeyPressed(KEY_UP);
    $thick-- if IsKeyPressed(KEY_DOWN);
    $thick = 1  if $thick < 1;
    $thick = 60 if $thick > 60;
    $rotation += ( 360.0 / 10.0 ) * GetFrameTime();
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( sprintf( "thick = %d", $thick ), 10, 280, 20, LIME() );
    DrawText( 'These should look identical!',  10, 10,  20, MAROON() );
    DrawRectangle( 10, 40, 50, 50, LIGHTGRAY() );
    DrawRectangleLinesEx( { x => 10, y => 40, width => 50, height => 50 }, $thick + 0.0, RED() );
    DrawCircle( 95, 65, 25, LIGHTGRAY() );
    DrawRing( { x => 95, y => 65 }, 25 - $thick / 2.0, 25 + $thick / 2.0, 0, 360, 72, RED() );
    DrawText( 'DrawRectangleLinesEx() and DrawCircleLinesEx() (emulated)', 130, 60, 10, BLACK() );
    DrawPoly( { x => 35, y => 125 }, 4, 35.355, 45, LIGHTGRAY() );
    DrawPolyLinesEx( { x => 35, y => 125 }, 4, 35.355, 45, $thick + 0.0, RED() );
    DrawPoly( { x => 95, y => 125 }, 36, 25, 0, LIGHTGRAY() );
    DrawPolyLinesEx( { x => 95, y => 125 }, 36, 25, 0, $thick + 0.0, RED() );
    DrawText( 'DrawPolyLinesEx()', 130, 120, 10, BLACK() );
    my @shapes
        = ( [ 290, 220, 3 ], [ 430, 220, 4 ], [ 570, 220, 5 ], [ 710, 220, 6 ], [ 290, 360, 7 ], [ 430, 360, 8 ], [ 570, 360, 9 ], [ 710, 360, 10 ] );

    for my $s (@shapes) {
        my ( $x, $y, $sides ) = @$s;
        DrawPoly( { x => $x, y => $y }, $sides, 60, $rotation, LIGHTGRAY() );
        DrawPolyLinesEx( { x => $x, y => $y }, $sides, 60, $rotation, $thick + 0.0, BLUE() );
    }
    EndDrawing();
}
CloseWindow();
