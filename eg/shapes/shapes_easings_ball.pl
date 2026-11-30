use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - easings ball
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_easings_ball.c
# Easing functions ported from raylib reasings.h (public domain / zlib).
sub EaseElasticOut {
    my ( $t, $b, $c, $d ) = @_;
    if ( $t == 0 ) { return $b }
    $t /= $d;
    if ( $t == 1 ) { return $b + $c }
    my $p = $d * 0.3;
    my $a = $c;
    my $s = $p / 4;
    return $a * ( 2**( -10 * $t ) ) * sin( ( $t * $d - $s ) * ( 2 * 3.14159265358979323846 ) / $p ) + $c + $b;
}

sub EaseElasticIn {
    my ( $t, $b, $c, $d ) = @_;
    if ( $t == 0 ) { return $b }
    $t /= $d;
    if ( $t == 1 ) { return $b + $c }
    my $p = $d * 0.3;
    my $a = $c;
    my $s = $p / 4;
    $t -= 1;
    return -( $a * ( 2**( 10 * $t ) ) * sin( ( $t * $d - $s ) * ( 2 * 3.14159265358979323846 ) / $p ) ) + $b;
}
sub EaseCubicOut { my ( $t, $b, $c, $d ) = @_; $t = $t / $d - 1; return $c * ( $t * $t * $t + 1 ) + $b; }
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - easings ball' );
my $ballPositionX = -100;
my $ballRadius    = 20;
my $ballAlpha     = 0.0;
my $state         = 0;
my $framesCounter = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    if ( $state == 0 ) {
        $framesCounter++;
        $ballPositionX = int( EaseElasticOut( $framesCounter, -100, $screenWidth / 2.0 + 100, 120 ) );
        if ( $framesCounter >= 120 ) { $framesCounter = 0; $state = 1; }
    }
    elsif ( $state == 1 ) {
        $framesCounter++;
        $ballRadius = int( EaseElasticIn( $framesCounter, 20, 500, 200 ) );
        if ( $framesCounter >= 200 ) { $framesCounter = 0; $state = 2; }
    }
    elsif ( $state == 2 ) {
        $framesCounter++;
        $ballAlpha = EaseCubicOut( $framesCounter, 0.0, 1.0, 200 );
        if ( $framesCounter >= 200 ) { $framesCounter = 0; $state = 3; }
    }
    elsif ( $state == 3 ) {
        if ( IsKeyPressed(KEY_ENTER) ) {
            $ballPositionX = -100;
            $ballRadius    = 20;
            $ballAlpha     = 0.0;
            $state         = 0;
        }
    }
    $framesCounter = 0 if IsKeyPressed(KEY_R);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangle( 0, 0, $screenWidth, $screenHeight, GREEN() ) if $state >= 2;
    DrawCircle( $ballPositionX, 200, $ballRadius + 0.0, Fade( RED(), 1.0 - $ballAlpha ) );
    DrawText( 'PRESS [ENTER] TO PLAY AGAIN!', 240, 200, 20, BLACK() ) if $state == 3;
    EndDrawing();
}
CloseWindow();
