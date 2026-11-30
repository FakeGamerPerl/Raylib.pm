use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - easings box
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_easings_box.c
# Easing functions ported from raylib reasings.h (public domain / zlib).
sub EaseElasticOut {
    my ( $t, $b, $c, $d ) = @_;
    if ( $t == 0 ) { return $b }
    $t /= $d;
    if ( $t == 1 ) { return $b + $c }
    my $p = $d * 0.3;
    my $s = $p / 4;
    return $c * ( 2**( -10 * $t ) ) * sin( ( $t * $d - $s ) * ( 2 * 3.14159265358979323846 ) / $p ) + $c + $b;
}

sub EaseBounceOut {
    my ( $t, $b, $c, $d ) = @_;
    $t /= $d;
    if    ( $t < 1 / 2.75 )   { return $c * ( 7.5625 * $t * $t ) + $b; }
    elsif ( $t < 2 / 2.75 )   { $t -= 1.5 / 2.75; return $c * ( 7.5625 * $t * $t + 0.75 ) + $b; }
    elsif ( $t < 2.5 / 2.75 ) { $t -= 2.25 / 2.75; return $c * ( 7.5625 * $t * $t + 0.9375 ) + $b; }
    else                      { $t -= 2.625 / 2.75; return $c * ( 7.5625 * $t * $t + 0.984375 ) + $b; }
}
sub EaseQuadOut { my ( $t, $b, $c, $d ) = @_; $t /= $d;         return -$c * $t * ( $t - 2 ) + $b; }
sub EaseCircOut { my ( $t, $b, $c, $d ) = @_; $t = $t / $d - 1; return $c * sqrt( 1 - $t * $t ) + $b; }
sub EaseSineOut { my ( $t, $b, $c, $d ) = @_; return $c * sin( $t / $d * ( 3.14159265358979323846 / 2 ) ) + $b; }
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - easings box' );
my $rec           = { x => GetScreenWidth() / 2.0, y => -100, width => 100, height => 100 };
my $rotation      = 0.0;
my $alpha         = 1.0;
my $state         = 0;
my $framesCounter = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    if ( $state == 0 ) {
        $framesCounter++;
        $rec->{y} = EaseElasticOut( $framesCounter, -100, GetScreenHeight() / 2.0 + 100, 120 );
        if ( $framesCounter >= 120 ) { $framesCounter = 0; $state = 1; }
    }
    elsif ( $state == 1 ) {
        $framesCounter++;
        $rec->{height} = EaseBounceOut( $framesCounter, 100, -90,                    120 );
        $rec->{width}  = EaseBounceOut( $framesCounter, 100, GetScreenWidth() + 0.0, 120 );
        if ( $framesCounter >= 120 ) { $framesCounter = 0; $state = 2; }
    }
    elsif ( $state == 2 ) {
        $framesCounter++;
        $rotation = EaseQuadOut( $framesCounter, 0.0, 270.0, 240 );
        if ( $framesCounter >= 240 ) { $framesCounter = 0; $state = 3; }
    }
    elsif ( $state == 3 ) {
        $framesCounter++;
        $rec->{height} = EaseCircOut( $framesCounter, 10, GetScreenWidth() + 0.0, 120 );
        if ( $framesCounter >= 120 ) { $framesCounter = 0; $state = 4; }
    }
    elsif ( $state == 4 ) {
        $framesCounter++;
        $alpha = EaseSineOut( $framesCounter, 1.0, -1.0, 160 );
        if ( $framesCounter >= 160 ) { $framesCounter = 0; $state = 5; }
    }
    if ( IsKeyPressed(KEY_SPACE) ) {
        $rec           = { x => GetScreenWidth() / 2.0, y => -100, width => 100, height => 100 };
        $rotation      = 0.0;
        $alpha         = 1.0;
        $state         = 0;
        $framesCounter = 0;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectanglePro( $rec, { x => $rec->{width} / 2, y => $rec->{height} / 2 }, $rotation, Fade( BLACK(), $alpha ) );
    DrawText( 'PRESS [SPACE] TO RESET BOX ANIMATION!', 10, GetScreenHeight() - 25, 20, LIGHTGRAY() );
    EndDrawing();
}
CloseWindow();
