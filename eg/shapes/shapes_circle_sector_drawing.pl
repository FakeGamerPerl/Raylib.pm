use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - circle sector drawing
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_circle_sector_drawing.c
# GUI controls use the upstream raygui widgets.
sub ceilf { my $v = shift; my $i = int($v); $i < $v ? $i + 1 : $i }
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
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawLine( 500, 0, 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.6 ) );
    DrawRectangle( 500, 0, GetScreenWidth() - 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.3 ) );
    DrawCircleSector( $center, $outerRadius, $startAngle, $endAngle, int($segments), Fade( MAROON(), 0.3 ) );
    DrawCircleSectorLines( $center, $outerRadius, $startAngle, $endAngle, int($segments), Fade( MAROON(), 0.6 ) );
    GuiSliderBar( { x => 600, y => 40,  width => 120, height => 20 }, 'StartAngle', sprintf( '%.2f', $startAngle ),  $startAngle,  0, 720 );
    GuiSliderBar( { x => 600, y => 70,  width => 120, height => 20 }, 'EndAngle',   sprintf( '%.2f', $endAngle ),    $endAngle,    0, 720 );
    GuiSliderBar( { x => 600, y => 140, width => 120, height => 20 }, 'Radius',     sprintf( '%.2f', $outerRadius ), $outerRadius, 0, 200 );
    GuiSliderBar( { x => 600, y => 170, width => 120, height => 20 }, 'Segments',   sprintf( '%.2f', $segments ),    $segments,    0, 100 );
    $minSegments = int( ceilf( ( $endAngle - $startAngle ) / 90 ) );
    my $mode_text = ( $segments >= $minSegments ) ? 'MODE: MANUAL' : 'MODE: AUTO';
    DrawText( $mode_text, 600, 200, 10, ( $segments >= $minSegments ) ? MAROON() : DARKGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
