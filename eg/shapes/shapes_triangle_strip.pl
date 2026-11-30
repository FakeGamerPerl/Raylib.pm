use v5.40;
use blib;
use Raylib qw[:all];
use Affix  qw[malloc];

# Based on raylib [shapes] example - triangle strip
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_triangle_strip.c
# Adapted: DrawTriangleStrip not used via Pointer[Void] array; drawn with DrawTriangle/DrawTriangleLines.
use constant DEG2RAD => 3.14159265358979323846 / 180.0;
use constant RAD2DEG => 180.0 / 3.14159265358979323846;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - triangle strip' );
my $center        = { x => ( $screenWidth / 2.0 ) - 125.0, y => $screenHeight / 2.0 };
my $segments      = 6.0;
my $insideRadius  = 100.0;
my $outsideRadius = 150.0;
my $outline       = 1;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $segments += 1 if IsKeyPressed(KEY_RIGHT) && $segments < 60;
    $segments -= 1 if IsKeyPressed(KEY_LEFT)  && $segments > 6;
    $outline = !$outline if IsKeyPressed(KEY_O);
    my $pointCount = int($segments);
    my $angleStep  = ( 360.0 / $pointCount ) * DEG2RAD;
    my @points;
    for my $i ( 0 .. $pointCount - 1 ) {
        my $angle1 = $i * $angleStep;
        push @points, { x => $center->{x} + cos($angle1) * $insideRadius, y => $center->{y} + sin($angle1) * $insideRadius };
        my $angle2 = $angle1 + $angleStep / 2.0;
        push @points, { x => $center->{x} + cos($angle2) * $outsideRadius, y => $center->{y} + sin($angle2) * $outsideRadius };
    }
    push @points, $points[0], $points[1];
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    for my $i ( 0 .. $pointCount - 1 ) {
        my $a      = $points[ $i * 2 ];
        my $b      = $points[ $i * 2 + 1 ];
        my $c      = $points[ $i * 2 + 2 ];
        my $d      = $points[ $i * 2 + 3 ];
        my $angle1 = $i * $angleStep;
        DrawTriangle( $c, $b, $a, ColorFromHSV( $angle1 * RAD2DEG,                      1.0, 1.0 ) );
        DrawTriangle( $d, $b, $c, ColorFromHSV( ( $angle1 + $angleStep / 2 ) * RAD2DEG, 1.0, 1.0 ) );
        if ($outline) { DrawTriangleLines( $a, $b, $c, BLACK() ); DrawTriangleLines( $c, $b, $d, BLACK() ); }
    }
    DrawLine( 580, 0, 580, GetScreenHeight(), { r => 218, g => 218, b => 218, a => 255 } );
    DrawRectangle( 580, 0, GetScreenWidth(), GetScreenHeight(), { r => 232, g => 232, b => 232, a => 255 } );
    DrawText( sprintf( 'Segments: %d (LEFT/RIGHT)', $pointCount ),             590, 40, 20, DARKGRAY() );
    DrawText( sprintf( 'Outline: %s (O)',           $outline ? 'ON' : 'OFF' ), 590, 70, 20, DARKGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
