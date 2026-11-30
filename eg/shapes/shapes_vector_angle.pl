use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - vector angle
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_vector_angle.c
# Adapted: Vector2LineAngle/Vector2Angle/Vector2Normalize/Subtract may not be exported; compute in Perl.
use constant RAD2DEG => 180.0 / 3.14159265358979323846;
sub v2sub  { my ( $a, $b ) = @_; { x => $a->{x} - $b->{x}, y => $a->{y} - $b->{y} } }
sub v2add  { my ( $a, $b ) = @_; { x => $a->{x} + $b->{x}, y => $a->{y} + $b->{y} } }
sub v2len  { my ($v) = @_; sqrt( $v->{x} * $v->{x} + $v->{y} * $v->{y} ) }
sub v2norm { my ($v) = @_; my $l = v2len($v); $l == 0 ? { x => 0, y => 0 } : { x => $v->{x} / $l, y => $v->{y} / $l } }
sub v2dot  { my ( $a, $b ) = @_; $a->{x} * $b->{x} + $a->{y} * $b->{y} }

sub v2angle {
    my ( $a, $b ) = @_;
    my $d = v2dot( $a, $b );
    my $l = v2len($a) * v2len($b);
    return 0 if $l == 0;
    $d /= $l;
    $d = -1 if $d < -1;
    $d =  1 if $d > 1;
    atan2( sqrt( 1 - $d * $d ), $d );
}
sub v2lineangle { my ( $s, $e ) = @_; -atan2( $e->{y} - $s->{y}, $e->{x} - $s->{x} ); }
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - vector angle' );
my $v0        = { x => $screenWidth / 2.0, y => $screenHeight / 2.0 };
my $v1        = v2add( $v0, { x => 100.0, y => 80.0 } );
my $v2        = { x => 0.0, y => 0.0 };
my $angle     = 0.0;
my $angleMode = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $startangle = ( $angleMode == 0 ) ? -v2lineangle( $v0, $v1 ) * RAD2DEG : 0.0;
    $v2        = GetMousePosition();
    $angleMode = !$angleMode        if IsKeyPressed(KEY_SPACE);
    $v1        = GetMousePosition() if $angleMode == 0 && IsMouseButtonDown(MOUSE_BUTTON_RIGHT);
    if ( $angleMode == 0 ) {
        my $v1n = v2norm( v2sub( $v1, $v0 ) );
        my $v2n = v2norm( v2sub( $v2, $v0 ) );
        $angle = v2angle( $v1n, $v2n ) * RAD2DEG;
    }
    else {
        $angle = v2lineangle( $v0, $v2 ) * RAD2DEG;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ( $angleMode == 0 ) {
        DrawText( 'MODE 0: Angle between V1 and V2', 10, 10, 20, BLACK() );
        DrawText( 'Right Click to Move V2',          10, 30, 20, DARKGRAY() );
        DrawLineEx( $v0, $v1, 2.0, BLACK() );
        DrawLineEx( $v0, $v2, 2.0, RED() );
        DrawCircleSector( $v0, 40.0, $startangle, $startangle + $angle, 32, Fade( GREEN(), 0.6 ) );
    }
    else {
        DrawText( 'MODE 1: Angle formed by line V1 to V2', 10, 10, 20, BLACK() );
        DrawLine( 0, int( $screenHeight / 2 ), $screenWidth, int( $screenHeight / 2 ), LIGHTGRAY() );
        DrawLineEx( $v0, $v2, 2.0, RED() );
        DrawCircleSector( $v0, 40.0, $startangle, $startangle - $angle, 32, Fade( GREEN(), 0.6 ) );
    }
    DrawText( 'v0', int( $v0->{x} ), int( $v0->{y} ), 10, DARKGRAY() );
    if ( $angleMode == 0 ) {
        my $dy = v2sub( $v0, $v1 )->{y};
        DrawText( 'v1', int( $v1->{x} ), int( $v1->{y} ) + ( $dy > 0 ? -10 : 0 ), 10, DARKGRAY() );
    }
    else {
        DrawText( 'v1', int( $v0->{x} ) + 40, int( $v0->{y} ), 10, DARKGRAY() );
    }
    DrawText( 'v2',                              int( $v2->{x} ) - 10, int( $v2->{y} ) - 10, 10, DARKGRAY() );
    DrawText( 'Press SPACE to change MODE',      460,                  10,                   20, DARKGRAY() );
    DrawText( sprintf( 'ANGLE: %2.2f', $angle ), 10,                   70,                   20, LIME() );
    EndDrawing();
}
CloseWindow();
