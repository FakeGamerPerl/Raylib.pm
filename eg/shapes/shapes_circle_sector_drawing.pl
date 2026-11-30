use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - circle sector drawing
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_circle_sector_drawing.c
# Note: original uses raygui; this port uses keyboard controls for simplicity.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - circle sector drawing' );
my $center      = { x => ( GetScreenWidth() - 300 ) / 2.0, y => GetScreenHeight() / 2.0 };
my $outerRadius = 180.0;
my $startAngle  = 0.0;
my $endAngle    = 180.0;
my $segments    = 10;
my $minSegments = 4;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $startAngle  += 1 if IsKeyDown(KEY_A);
    $startAngle  -= 1 if IsKeyDown(KEY_Z);
    $endAngle    += 1 if IsKeyDown(KEY_S);
    $endAngle    -= 1 if IsKeyDown(KEY_X);
    $outerRadius += 1 if IsKeyDown(KEY_D);
    $outerRadius -= 1 if IsKeyDown(KEY_C);
    $segments    += 1 if IsKeyPressed(KEY_RIGHT);
    $segments    -= 1 if IsKeyPressed(KEY_LEFT);
    $segments = $minSegments if $segments < $minSegments;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawLine( 500, 0, 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.6 ) );
    DrawRectangle( 500, 0, GetScreenWidth() - 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.3 ) );
    DrawCircleSector( $center, $outerRadius, $startAngle, $endAngle, int($segments), Fade( MAROON(), 0.3 ) );
    DrawCircleSectorLines( $center, $outerRadius, $startAngle, $endAngle, int($segments), Fade( MAROON(), 0.6 ) );
    DrawText( 'Controls:',                                          520, 10,  20, DARKGRAY() );
    DrawText( sprintf( 'A/Z StartAngle: %.0f', $startAngle ),       520, 40,  20, DARKGRAY() );
    DrawText( sprintf( 'S/X EndAngle: %.0f', $endAngle ),           520, 70,  20, DARKGRAY() );
    DrawText( sprintf( 'D/C Radius: %.0f', $outerRadius ),          520, 100, 20, DARKGRAY() );
    DrawText( sprintf( 'LEFT/RIGHT Segments: %d', int($segments) ), 520, 130, 20, DARKGRAY() );
    DrawText( 'Min segments: 4',                                    520, 160, 20, GRAY() );
    my $mode_text = ( int($segments) >= 4 ) ? 'MODE: MANUAL' : 'MODE: AUTO';
    DrawText( $mode_text, 600, 200, 20, ( int($segments) >= 4 ) ? MAROON() : DARKGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
