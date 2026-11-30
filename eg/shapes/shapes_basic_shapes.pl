use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - basic shapes
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_basic_shapes.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - basic shapes' );
my $rotation = 0.0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $rotation += 0.2;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'some basic shapes available on raylib', 20, 20, 20, DARKGRAY() );
    DrawCircle( int( $screenWidth / 5 ), 120, 35, DARKBLUE() );
    DrawCircleGradient( { x => $screenWidth / 5, y => 220 }, 60, GREEN(), SKYBLUE() );
    DrawCircleLines( int( $screenWidth / 5 ), 340, 80, DARKBLUE() );
    DrawEllipse( int( $screenWidth / 5 ), 120, 25, 20, YELLOW() );
    DrawEllipseLines( int( $screenWidth / 5 ), 120, 30, 25, YELLOW() );
    DrawRectangle( int( $screenWidth / 4 * 2 - 60 ), 100, 120, 60, RED() );
    DrawRectangleGradientH( int( $screenWidth / 4 * 2 - 90 ), 170, 180, 130, MAROON(), GOLD() );
    DrawRectangleLines( int( $screenWidth / 4 * 2 - 40 ), 320, 80, 60, ORANGE() );
    DrawTriangle(
        { x => $screenWidth / 4 * 3,      y => 80 },
        { x => $screenWidth / 4 * 3 - 60, y => 150 },
        { x => $screenWidth / 4 * 3 + 60, y => 150 }, VIOLET()
    );
    DrawTriangleLines(
        { x => $screenWidth / 4 * 3,      y => 160 },
        { x => $screenWidth / 4 * 3 - 20, y => 230 },
        { x => $screenWidth / 4 * 3 + 20, y => 230 },
        DARKBLUE()
    );
    DrawPoly( { x => $screenWidth / 4 * 3, y => 330 }, 6, 80, $rotation, BROWN() );
    DrawPolyLines( { x => $screenWidth / 4 * 3, y => 330 }, 6, 90, $rotation, BROWN() );
    DrawPolyLinesEx( { x => $screenWidth / 4 * 3, y => 330 }, 6, 85, $rotation, 6, BEIGE() );
    DrawLine( 18, 42, $screenWidth - 18, 42, BLACK() );
    EndDrawing();
}
CloseWindow();
