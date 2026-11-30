use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - ring drawing
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_ring_drawing.c
# Adapted: raygui controls replaced with keyboard controls.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - ring drawing' );
my $center          = { x => ( $screenWidth - 300 ) / 2.0, y => $screenHeight / 2.0 };
my $innerRadius     = 80.0;
my $outerRadius     = 190.0;
my $startAngle      = 0.0;
my $endAngle        = 360.0;
my $segments        = 0.0;
my $drawRing        = 1;
my $drawRingLines   = 0;
my $drawCircleLines = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $startAngle  += 5 if IsKeyDown(KEY_Q);
    $startAngle  -= 5 if IsKeyDown(KEY_A);
    $endAngle    += 5 if IsKeyDown(KEY_W);
    $endAngle    -= 5 if IsKeyDown(KEY_S);
    $innerRadius += 1 if IsKeyDown(KEY_E);
    $innerRadius -= 1 if IsKeyDown(KEY_D);
    $outerRadius += 1 if IsKeyDown(KEY_R);
    $outerRadius -= 1 if IsKeyDown(KEY_F);
    $segments    += 1 if IsKeyDown(KEY_T);
    $segments    -= 1 if IsKeyDown(KEY_G);
    $segments        = 0                 if $segments < 0;
    $drawRing        = !$drawRing        if IsKeyPressed(KEY_ONE);
    $drawRingLines   = !$drawRingLines   if IsKeyPressed(KEY_TWO);
    $drawCircleLines = !$drawCircleLines if IsKeyPressed(KEY_THREE);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawLine( 500, 0, 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.6 ) );
    DrawRectangle( 500, 0, GetScreenWidth() - 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.3 ) );
    DrawRing( $center, $innerRadius, $outerRadius, $startAngle, $endAngle, int($segments), Fade( MAROON(), 0.3 ) )     if $drawRing;
    DrawRingLines( $center, $innerRadius, $outerRadius, $startAngle, $endAngle, int($segments), Fade( BLACK(), 0.4 ) ) if $drawRingLines;
    DrawCircleSectorLines( $center, $outerRadius, $startAngle, $endAngle, int($segments), Fade( BLACK(), 0.4 ) )       if $drawCircleLines;
    DrawText( 'Q/A start  W/S end',   520, 30, 10, DARKGRAY() );
    DrawText( 'E/D inner  R/F outer', 520, 50, 10, DARKGRAY() );
    DrawText( 'T/G segments',         520, 70, 10, DARKGRAY() );
    DrawText(
        sprintf(
            '1 Ring: %s 2 RingLines: %s 3 CircleLines: %s',
            $drawRing        ? 'ON' : 'OFF',
            $drawRingLines   ? 'ON' : 'OFF',
            $drawCircleLines ? 'ON' : 'OFF'
        ),
        520, 90, 10,
        DARKGRAY()
    );
    DrawText( sprintf( 'start %.1f end %.1f', $startAngle, $endAngle ), 520, 120, 10, BLACK() );
    DrawText( sprintf( 'inner %.1f outer %.1f seg %.0f', $innerRadius, $outerRadius, $segments ), 520, 140, 10, BLACK() );
    my $minSegments = int( ( $endAngle - $startAngle ) / 90 + 0.9999 );
    $minSegments = 0 if $minSegments < 0;
    DrawText( sprintf( 'MODE: %s', ( $segments >= $minSegments ) ? 'MANUAL' : 'AUTO' ),
        520, 170, 10, ( $segments >= $minSegments ) ? MAROON() : DARKGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
