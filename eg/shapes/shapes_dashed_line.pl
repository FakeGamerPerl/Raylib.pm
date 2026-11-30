use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - dashed line
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_dashed_line.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - dashed line' );
my $lineStartPosition = { x => 20.0,  y => 50.0 };
my $lineEndPosition   = { x => 780.0, y => 400.0 };
my $dashLength        = 25.0;
my $blankLength       = 15.0;
my @lineColors        = ( RED(), ORANGE(), GOLD(), GREEN(), BLUE(), VIOLET(), PINK(), BLACK() );
my $colorIndex        = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $lineEndPosition = GetMousePosition();
    $dashLength  += 1.0 if IsKeyDown(KEY_UP);
    $dashLength  -= 1.0 if IsKeyDown(KEY_DOWN) && $dashLength > 1.0;
    $blankLength += 1.0 if IsKeyDown(KEY_RIGHT);
    $blankLength -= 1.0 if IsKeyDown(KEY_LEFT) && $blankLength > 1.0;
    $colorIndex = ( $colorIndex + 1 ) % @lineColors if IsKeyPressed(KEY_C);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawLineDashed( $lineStartPosition, $lineEndPosition, int($dashLength), int($blankLength), $lineColors[$colorIndex] );
    DrawRectangle( 5, 5, 265, 95, Fade( SKYBLUE(), 0.5 ) );
    DrawRectangleLines( 5, 5, 265, 95, BLUE() );
    DrawText( 'CONTROLS:',                                                      15, 15,  10, BLACK() );
    DrawText( 'UP/DOWN: Change Dash Length',                                    15, 35,  10, BLACK() );
    DrawText( 'LEFT/RIGHT: Change Space Length',                                15, 55,  10, BLACK() );
    DrawText( 'C: Cycle Color',                                                 15, 75,  10, BLACK() );
    DrawText( sprintf( 'Dash: %.0f | Space: %.0f', $dashLength, $blankLength ), 15, 115, 10, DARKGRAY() );
    DrawFPS( $screenWidth - 80, 10 );
    EndDrawing();
}
CloseWindow();
