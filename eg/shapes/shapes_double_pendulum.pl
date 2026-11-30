use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - double pendulum
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_double_pendulum.c
use constant SIMULATION_STEPS => 30;
use constant G                => 9.81;
use constant PI               => 3.14159265358979323846;
sub deg2rad { $_[0] * PI / 180.0 }
sub rad2deg { $_[0] * 180.0 / PI }

sub calc_pendulum_end {
    my ( $l, $theta ) = @_;
    return { x => 10 * $l * sin($theta), y => 10 * $l * cos($theta) };
}

sub calc_double_pendulum_end {
    my ( $l1, $theta1, $l2, $theta2 ) = @_;
    my $e1 = calc_pendulum_end( $l1, $theta1 );
    my $e2 = calc_pendulum_end( $l2, $theta2 );
    return { x => $e1->{x} + $e2->{x}, y => $e1->{y} + $e2->{y} };
}
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_WINDOW_HIGHDPI);
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - double pendulum' );
my $l1               = 15.0;
my $m1               = 0.2;
my $theta1           = deg2rad(170);
my $w1               = 0;
my $l2               = 15.0;
my $m2               = 0.1;
my $theta2           = deg2rad(0);
my $w2               = 0;
my $lengthScaler     = 0.1;
my $totalM           = $m1 + $m2;
my $previousPosition = calc_double_pendulum_end( $l1, $theta1, $l2, $theta2 );
$previousPosition->{x} += $screenWidth / 2;
$previousPosition->{y} += $screenHeight / 2 - 100;
my $L1         = $l1 * $lengthScaler;
my $L2         = $l2 * $lengthScaler;
my $lineThick  = 20;
my $trailThick = 2;
my $fateAlpha  = 0.01;
my $target     = LoadRenderTexture( $screenWidth, $screenHeight );
SetTextureFilter( $target->{texture}, TEXTURE_FILTER_BILINEAR );
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $dt    = GetFrameTime();
    my $step  = $dt / SIMULATION_STEPS;
    my $step2 = $step * $step;
    for ( 1 .. SIMULATION_STEPS ) {
        my $delta = $theta1 - $theta2;
        my $sinD  = sin($delta);
        my $cosD  = cos($delta);
        my $cos2D = cos( 2 * $delta );
        my $ww1   = $w1 * $w1;
        my $ww2   = $w2 * $w2;
        my $a1
            = (
            -G * ( 2 * $m1 + $m2 ) * sin($theta1) - $m2 * G * sin( $theta1 - 2 * $theta2 ) - 2 * $sinD * $m2 * ( $ww2 * $L2 + $ww1 * $L1 * $cosD ) )
            / ( $L1 * ( 2 * $m1 + $m2 - $m2 * $cos2D ) );
        my $a2 = ( 2 * $sinD * ( $ww1 * $L1 * $totalM + G * $totalM * cos($theta1) + $ww2 * $L2 * $m2 * $cosD ) )
            / ( $L2 * ( 2 * $m1 + $m2 - $m2 * $cos2D ) );
        $theta1 += $w1 * $step + 0.5 * $a1 * $step2;
        $theta2 += $w2 * $step + 0.5 * $a2 * $step2;
        $w1     += $a1 * $step;
        $w2     += $a2 * $step;
    }
    my $currentPosition = calc_double_pendulum_end( $l1, $theta1, $l2, $theta2 );
    $currentPosition->{x} += $screenWidth / 2;
    $currentPosition->{y} += $screenHeight / 2 - 100;
    BeginTextureMode($target);
    DrawRectangle( 0, 0, $screenWidth, $screenHeight, Fade( BLACK(), $fateAlpha ) );
    DrawCircleV( $previousPosition, $trailThick, RED() );
    DrawLineEx( $previousPosition, $currentPosition, $trailThick * 2, RED() );
    EndTextureMode();
    $previousPosition = $currentPosition;
    BeginDrawing();
    ClearBackground( BLACK() );
    DrawTextureRec(
        $target->{texture},
        { x => 0, y => 0, width => $target->{texture}{width}, height => -$target->{texture}{height} },
        { x => 0, y => 0 }, WHITE()
    );
    DrawRectanglePro(
        { x => $screenWidth / 2.0, y => $screenHeight / 2.0 - 100, width => 10 * $l1, height => $lineThick },
        { x => 0, y => $lineThick * 0.5 },
        90 - rad2deg($theta1),
        RAYWHITE()
    );
    my $endpoint1 = calc_pendulum_end( $l1, $theta1 );
    DrawRectanglePro(
        { x => $screenWidth / 2.0 + $endpoint1->{x}, y => $screenHeight / 2.0 - 100 + $endpoint1->{y}, width => 10 * $l2, height => $lineThick },
        { x => 0, y => $lineThick * 0.5 },
        90 - rad2deg($theta2),
        RAYWHITE()
    );
    EndDrawing();
}
UnloadRenderTexture($target);
CloseWindow();
