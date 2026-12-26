use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - ring drawing
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_ring_drawing.c
# GUI controls use the upstream raygui widgets.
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
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawLine( 500, 0, 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.6 ) );
    DrawRectangle( 500, 0, GetScreenWidth() - 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.3 ) );
    DrawRing( $center, $innerRadius, $outerRadius, $startAngle, $endAngle, int($segments), Fade( MAROON(), 0.3 ) )     if $drawRing;
    DrawRingLines( $center, $innerRadius, $outerRadius, $startAngle, $endAngle, int($segments), Fade( BLACK(), 0.4 ) ) if $drawRingLines;
    DrawCircleSectorLines( $center, $outerRadius, $startAngle, $endAngle, int($segments), Fade( BLACK(), 0.4 ) )       if $drawCircleLines;
    GuiSliderBar( { x => 600, y => 40,  width => 120, height => 20 }, 'StartAngle',  sprintf( '%.2f', $startAngle ),  $startAngle,  -450, 450 );
    GuiSliderBar( { x => 600, y => 70,  width => 120, height => 20 }, 'EndAngle',    sprintf( '%.2f', $endAngle ),    $endAngle,    -450, 450 );
    GuiSliderBar( { x => 600, y => 140, width => 120, height => 20 }, 'InnerRadius', sprintf( '%.2f', $innerRadius ), $innerRadius,  0,   100 );
    GuiSliderBar( { x => 600, y => 170, width => 120, height => 20 }, 'OuterRadius', sprintf( '%.2f', $outerRadius ), $outerRadius,  0,   200 );
    GuiSliderBar( { x => 600, y => 240, width => 120, height => 20 }, 'Segments',    sprintf( '%.2f', $segments ),    $segments,     0,   100 );
    GuiCheckBox( { x => 600, y => 320, width => 20, height => 20 }, 'Draw Ring',        $drawRing );
    GuiCheckBox( { x => 600, y => 350, width => 20, height => 20 }, 'Draw RingLines',   $drawRingLines );
    GuiCheckBox( { x => 600, y => 380, width => 20, height => 20 }, 'Draw CircleLines', $drawCircleLines );
    my $minSegments = int( ( $endAngle - $startAngle ) / 90 + 0.9999 );
    $minSegments = 0 if $minSegments < 0;
    DrawText( sprintf( 'MODE: %s', ( $segments >= $minSegments ) ? 'MANUAL' : 'AUTO' ),
        600, 270, 10, ( $segments >= $minSegments ) ? MAROON() : DARKGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
