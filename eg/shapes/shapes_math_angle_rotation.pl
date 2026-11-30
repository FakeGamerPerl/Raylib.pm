use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - math angle rotation
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_math_angle_rotation.c
use constant DEG2RAD => 3.14159265358979323846 / 180.0;
sub fmodf { my ( $x, $y ) = @_; $x - int( $x / $y ) * $y }
my $screenWidth  = 720;
my $screenHeight = 400;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - math angle rotation' );
SetTargetFPS(60);
my $center     = { x => $screenWidth / 2.0, y => $screenHeight / 2.0 };
my $lineLength = 150.0;
my @angles     = ( 0, 30, 60, 90 );
my @cols       = ( GREEN(), ORANGE(), BLUE(), MAGENTA() );
my $totalAngle = 0.0;

until ( WindowShouldClose() ) {
    $totalAngle += 1.0;
    $totalAngle -= 360.0 if $totalAngle >= 360.0;
    BeginDrawing();
    ClearBackground( WHITE() );
    DrawText( 'Fixed angles + rotating line', 10, 10, 20, LIGHTGRAY() );
    for my $i ( 0 .. $#angles ) {
        my $rad = $angles[$i] * DEG2RAD;
        my $end = { x => $center->{x} + cos($rad) * $lineLength, y => $center->{y} + sin($rad) * $lineLength };
        my $col = $cols[$i];
        DrawLineEx( $center, $end, 5.0, $col );
        my $textPos = { x => $center->{x} + cos($rad) * ( $lineLength + 20 ), y => $center->{y} + sin($rad) * ( $lineLength + 20 ) };
        DrawText( sprintf( '%d°', $angles[$i] ), int( $textPos->{x} ), int( $textPos->{y} ), 20, $col );
    }
    my $animRad = $totalAngle * DEG2RAD;
    my $animEnd = { x => $center->{x} + cos($animRad) * $lineLength, y => $center->{y} + sin($animRad) * $lineLength };
    my $animCol = ColorFromHSV( fmodf( $totalAngle, 360.0 ), 0.8, 0.9 );
    DrawLineEx( $center, $animEnd, 5.0, $animCol );
    EndDrawing();
}
CloseWindow();
