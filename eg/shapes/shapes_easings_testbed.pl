use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - easings testbed
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_easings_testbed.c
# Easing functions ported from raylib reasings.h.
use constant FONT_SIZE   => 20;
use constant D_STEP      => 20.0;
use constant D_STEP_FINE => 2.0;
use constant D_MIN       => 1.0;
use constant D_MAX       => 10000.0;
sub EaseLinearNone  { my ( $t, $b, $c, $d ) = @_; return $c * $t / $d + $b; }
sub EaseLinearIn    { my ( $t, $b, $c, $d ) = @_; return $c * $t / $d + $b; }
sub EaseLinearOut   { my ( $t, $b, $c, $d ) = @_; return $c * $t / $d + $b; }
sub EaseLinearInOut { my ( $t, $b, $c, $d ) = @_; return $c * $t / $d + $b; }
sub EaseSineIn      { my ( $t, $b, $c, $d ) = @_; return -$c * cos( $t / $d * ( 3.14159265358979323846 / 2 ) ) + $c + $b; }
sub EaseSineOut     { my ( $t, $b, $c, $d ) = @_; return $c * sin( $t / $d * ( 3.14159265358979323846 / 2 ) ) + $b; }
sub EaseSineInOut   { my ( $t, $b, $c, $d ) = @_; return -$c / 2 * ( cos( 3.14159265358979323846 * $t / $d ) - 1 ) + $b; }
sub EaseCircIn      { my ( $t, $b, $c, $d ) = @_; $t /= $d; return -$c * ( sqrt( 1 - $t * $t ) - 1 ) + $b; }
sub EaseCircOut     { my ( $t, $b, $c, $d ) = @_; $t = $t / $d - 1; return $c * sqrt( 1 - $t * $t ) + $b; }

sub EaseCircInOut {
    my ( $t, $b, $c, $d ) = @_;
    $t /= ( $d / 2 );
    return -$c / 2 * ( sqrt( 1 - $t * $t ) - 1 ) + $b if $t < 1;
    $t -= 2;
    return $c / 2 * ( sqrt( 1 - $t * $t ) + 1 ) + $b;
}
sub EaseCubicIn  { my ( $t, $b, $c, $d ) = @_; $t /= $d;         return $c * $t * $t * $t + $b; }
sub EaseCubicOut { my ( $t, $b, $c, $d ) = @_; $t = $t / $d - 1; return $c * ( $t * $t * $t + 1 ) + $b; }

sub EaseCubicInOut {
    my ( $t, $b, $c, $d ) = @_;
    $t /= ( $d / 2 );
    return $c / 2 * $t * $t * $t + $b if $t < 1;
    $t -= 2;
    return $c / 2 * ( $t * $t * $t + 2 ) + $b;
}
sub EaseQuadIn  { my ( $t, $b, $c, $d ) = @_; $t /= $d; return $c * $t * $t + $b; }
sub EaseQuadOut { my ( $t, $b, $c, $d ) = @_; $t /= $d; return -$c * $t * ( $t - 2 ) + $b; }

sub EaseQuadInOut {
    my ( $t, $b, $c, $d ) = @_;
    $t /= ( $d / 2 );
    return $c / 2 * $t * $t + $b if $t < 1;
    $t--;
    return -$c / 2 * ( $t * ( $t - 2 ) - 1 ) + $b;
}
sub EaseExpoIn  { my ( $t, $b, $c, $d ) = @_; return ( $t == 0 )  ? $b      : $c * ( 2**( 10 * ( $t / $d - 1 ) ) ) + $b; }
sub EaseExpoOut { my ( $t, $b, $c, $d ) = @_; return ( $t == $d ) ? $b + $c : $c * ( -( 2**( -10 * $t / $d ) ) + 1 ) + $b; }

sub EaseExpoInOut {
    my ( $t, $b, $c, $d ) = @_;
    return $b      if $t == 0;
    return $b + $c if $t == $d;
    $t /= ( $d / 2 );
    return $c / 2 * ( 2**( 10 * ( $t - 1 ) ) ) + $b if $t < 1;
    $t--;
    return $c / 2 * ( -( 2**( -10 * $t ) ) + 2 ) + $b;
}
sub EaseBackIn  { my ( $t, $b, $c, $d ) = @_; my $s = 1.70158; $t /= $d;         return $c * $t * $t * ( ( $s + 1 ) * $t - $s ) + $b; }
sub EaseBackOut { my ( $t, $b, $c, $d ) = @_; my $s = 1.70158; $t = $t / $d - 1; return $c * ( $t * $t * ( ( $s + 1 ) * $t + $s ) + 1 ) + $b; }

sub EaseBackInOut {
    my ( $t, $b, $c, $d ) = @_;
    my $s = 1.70158 * 1.525;
    $t /= ( $d / 2 );
    return $c / 2 * ( $t * $t * ( ( $s + 1 ) * $t - $s ) ) + $b if $t < 1;
    $t -= 2;
    return $c / 2 * ( $t * $t * ( ( $s + 1 ) * $t + $s ) + 2 ) + $b;
}

sub EaseBounceOut {
    my ( $t, $b, $c, $d ) = @_;
    $t /= $d;
    if    ( $t < 1 / 2.75 )   { return $c * ( 7.5625 * $t * $t ) + $b; }
    elsif ( $t < 2 / 2.75 )   { $t -= 1.5 / 2.75; return $c * ( 7.5625 * $t * $t + 0.75 ) + $b; }
    elsif ( $t < 2.5 / 2.75 ) { $t -= 2.25 / 2.75; return $c * ( 7.5625 * $t * $t + 0.9375 ) + $b; }
    else                      { $t -= 2.625 / 2.75; return $c * ( 7.5625 * $t * $t + 0.984375 ) + $b; }
}
sub EaseBounceIn { my ( $t, $b, $c, $d ) = @_; return $c - EaseBounceOut( $d - $t, 0, $c, $d ) + $b; }

sub EaseBounceInOut {
    my ( $t, $b, $c, $d ) = @_;
    return ( $t < $d / 2 ) ? ( EaseBounceIn( $t * 2, 0, $c, $d ) * 0.5 + $b ) : ( EaseBounceOut( $t * 2 - $d, 0, $c, $d ) * 0.5 + $c * 0.5 + $b );
}

sub EaseElasticIn {
    my ( $t, $b, $c, $d ) = @_;
    return $b if $t == 0;
    $t /= $d;
    return $b + $c if $t == 1;
    my $p = $d * 0.3;
    my $s = $p / 4;
    $t -= 1;
    return -( $c * ( 2**( 10 * $t ) ) * sin( ( $t * $d - $s ) * ( 2 * 3.14159265358979323846 ) / $p ) ) + $b;
}

sub EaseElasticOut {
    my ( $t, $b, $c, $d ) = @_;
    return $b if $t == 0;
    $t /= $d;
    return $b + $c if $t == 1;
    my $p = $d * 0.3;
    my $s = $p / 4;
    return $c * ( 2**( -10 * $t ) ) * sin( ( $t * $d - $s ) * ( 2 * 3.14159265358979323846 ) / $p ) + $c + $b;
}

sub EaseElasticInOut {
    my ( $t, $b, $c, $d ) = @_;
    return $b if $t == 0;
    $t /= ( $d / 2 );
    return $b + $c if $t == 2;
    my $p = $d * ( 0.3 * 1.5 );
    my $s = $p / 4;
    $t -= 1;
    return -0.5 * ( $c * ( 2**( 10 * $t ) ) * sin( ( $t * $d - $s ) * ( 2 * 3.14159265358979323846 ) / $p ) ) + $b if $t < 0;
    return $c * ( 2**( -10 * $t ) ) * sin( ( $t * $d - $s ) * ( 2 * 3.14159265358979323846 ) / $p ) * 0.5 + $c + $b;
}
sub NoEase { my ( $t, $b, $c, $d ) = @_; return $b; }
my @easings = (
    { name => 'EaseLinearNone',   func => \&EaseLinearNone },
    { name => 'EaseLinearIn',     func => \&EaseLinearIn },
    { name => 'EaseLinearOut',    func => \&EaseLinearOut },
    { name => 'EaseLinearInOut',  func => \&EaseLinearInOut },
    { name => 'EaseSineIn',       func => \&EaseSineIn },
    { name => 'EaseSineOut',      func => \&EaseSineOut },
    { name => 'EaseSineInOut',    func => \&EaseSineInOut },
    { name => 'EaseCircIn',       func => \&EaseCircIn },
    { name => 'EaseCircOut',      func => \&EaseCircOut },
    { name => 'EaseCircInOut',    func => \&EaseCircInOut },
    { name => 'EaseCubicIn',      func => \&EaseCubicIn },
    { name => 'EaseCubicOut',     func => \&EaseCubicOut },
    { name => 'EaseCubicInOut',   func => \&EaseCubicInOut },
    { name => 'EaseQuadIn',       func => \&EaseQuadIn },
    { name => 'EaseQuadOut',      func => \&EaseQuadOut },
    { name => 'EaseQuadInOut',    func => \&EaseQuadInOut },
    { name => 'EaseExpoIn',       func => \&EaseExpoIn },
    { name => 'EaseExpoOut',      func => \&EaseExpoOut },
    { name => 'EaseExpoInOut',    func => \&EaseExpoInOut },
    { name => 'EaseBackIn',       func => \&EaseBackIn },
    { name => 'EaseBackOut',      func => \&EaseBackOut },
    { name => 'EaseBackInOut',    func => \&EaseBackInOut },
    { name => 'EaseBounceOut',    func => \&EaseBounceOut },
    { name => 'EaseBounceIn',     func => \&EaseBounceIn },
    { name => 'EaseBounceInOut',  func => \&EaseBounceInOut },
    { name => 'EaseElasticIn',    func => \&EaseElasticIn },
    { name => 'EaseElasticOut',   func => \&EaseElasticOut },
    { name => 'EaseElasticInOut', func => \&EaseElasticInOut },
    { name => 'None',             func => \&NoEase }
);
my $EASING_NONE  = $#easings;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - easings testbed' );
my $ballPosition = { x => 100.0, y => 100.0 };
my $t            = 0.0;
my $d            = 300.0;
my $paused       = 1;
my $boundedT     = 1;
my $easingX      = $EASING_NONE;
my $easingY      = $EASING_NONE;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $boundedT = !$boundedT if IsKeyPressed(KEY_T);
    if    ( IsKeyPressed(KEY_RIGHT) ) { $easingX++; $easingX = 0 if $easingX > $EASING_NONE; }
    elsif ( IsKeyPressed(KEY_LEFT) )  { $easingX             = $easingX == 0 ? $EASING_NONE : $easingX - 1; }
    if    ( IsKeyPressed(KEY_DOWN) )  { $easingY++; $easingY = 0 if $easingY > $EASING_NONE; }
    elsif ( IsKeyPressed(KEY_UP) )    { $easingY             = $easingY == 0 ? $EASING_NONE : $easingY - 1; }
    $d += D_STEP      if IsKeyPressed(KEY_W) && $d < D_MAX - D_STEP;
    $d -= D_STEP      if IsKeyPressed(KEY_Q) && $d > D_MIN + D_STEP;
    $d += D_STEP_FINE if IsKeyDown(KEY_S)    && $d < D_MAX - D_STEP_FINE;
    $d -= D_STEP_FINE if IsKeyDown(KEY_A)    && $d > D_MIN + D_STEP_FINE;

    if ( IsKeyPressed(KEY_SPACE) ||
        IsKeyPressed(KEY_T)     ||
        IsKeyPressed(KEY_RIGHT) ||
        IsKeyPressed(KEY_LEFT)  ||
        IsKeyPressed(KEY_DOWN)  ||
        IsKeyPressed(KEY_UP)    ||
        IsKeyPressed(KEY_W)     ||
        IsKeyPressed(KEY_Q)     ||
        IsKeyDown(KEY_S)        ||
        IsKeyDown(KEY_A)        ||
        ( IsKeyPressed(KEY_ENTER) && $boundedT && $t >= $d ) ) {
        $t            = 0.0;
        $ballPosition = { x => 100.0, y => 100.0 };
        $paused       = 1;
    }
    $paused = !$paused if IsKeyPressed(KEY_ENTER);
    if ( !$paused && ( ( $boundedT && $t < $d ) || !$boundedT ) ) {
        $ballPosition->{x} = $easings[$easingX]{func}->( $t, 100.0, 700.0 - 170.0, $d );
        $ballPosition->{y} = $easings[$easingY]{func}->( $t, 100.0, 400.0 - 170.0, $d );
        $t += 1.0;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( sprintf( 'Easing x: %s', $easings[$easingX]{name} ),                20, FONT_SIZE,                         FONT_SIZE, LIGHTGRAY() );
    DrawText( sprintf( 'Easing y: %s', $easings[$easingY]{name} ),                20, FONT_SIZE * 2,                     FONT_SIZE, LIGHTGRAY() );
    DrawText( sprintf( 't (%s) = %.2f d = %.2f', $boundedT ? 'b' : 'u', $t, $d ), 20, FONT_SIZE * 3,                     FONT_SIZE, LIGHTGRAY() );
    DrawText( 'Use ENTER to play or pause movement, use SPACE to restart',        20, GetScreenHeight() - FONT_SIZE * 2, FONT_SIZE, LIGHTGRAY() );
    DrawText( 'Use Q and W or A and S keys to change duration',                   20, GetScreenHeight() - FONT_SIZE * 3, FONT_SIZE, LIGHTGRAY() );
    DrawText( 'Use LEFT or RIGHT keys to choose easing for the x axis',           20, GetScreenHeight() - FONT_SIZE * 4, FONT_SIZE, LIGHTGRAY() );
    DrawText( 'Use UP or DOWN keys to choose easing for the y axis',              20, GetScreenHeight() - FONT_SIZE * 5, FONT_SIZE, LIGHTGRAY() );
    DrawCircleV( $ballPosition, 16.0, MAROON() );
    EndDrawing();
}
CloseWindow();
