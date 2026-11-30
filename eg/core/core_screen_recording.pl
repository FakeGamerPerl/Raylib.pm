use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - screen recording
# https://github.com/raysan5/raylib/blob/master/examples/core/core_screen_recording.c
# NOTE: GIF encoding via msf_gif is not ported; this captures frames as PNG screenshots.
use constant GIF_RECORD_FRAMERATE => 5;
use constant MAX_SINEWAVE_POINTS  => 256;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - screen recording' );
my $gifRecording    = 0;
my $gifFrameCounter = 0;
my $savedFrames     = 0;
my $circlePosition  = { x => 0.0, y => $screenHeight / 2.0 };
my $timeCounter     = 0.0;
my @sinePoints;

for my $i ( 0 .. MAX_SINEWAVE_POINTS - 1 ) {
    push @sinePoints,
        { x => $i * $screenWidth / 180.0, y => $screenHeight / 2.0 + 150 * sin( ( 2 * 3.141592653589793 / 1.5 ) * ( 1.0 / 60.0 ) * $i ) };
}
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $timeCounter += GetFrameTime();
    $circlePosition->{x} += $screenWidth / 180.0;
    $circlePosition->{y} = $screenHeight / 2.0 + 150 * sin( ( 2 * 3.141592653589793 / 1.5 ) * $timeCounter );
    if ( $circlePosition->{x} > $screenWidth ) {
        $circlePosition->{x} = 0.0;
        $circlePosition->{y} = $screenHeight / 2.0;
        $timeCounter         = 0.0;
    }
    if ( IsKeyDown(KEY_LEFT_CONTROL) && IsKeyPressed(KEY_R) ) {
        $gifRecording    = !$gifRecording;
        $gifFrameCounter = 0;
        $savedFrames     = 0 if $gifRecording;
    }
    if ($gifRecording) {
        $gifFrameCounter++;
        if ( $gifFrameCounter > GIF_RECORD_FRAMERATE ) {
            TakeScreenshot( sprintf( 'screenrecording_%04d.png', $savedFrames++ ) );
            $gifFrameCounter = 0;
        }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    for my $i ( 0 .. MAX_SINEWAVE_POINTS - 2 ) {
        DrawLineV( $sinePoints[$i], $sinePoints[ $i + 1 ], MAROON() );
        DrawCircleV( $sinePoints[$i], 3, MAROON() );
    }
    DrawCircleV( $circlePosition, 30, RED() );
    DrawFPS( 10, 10 );
    if ( $gifRecording && int( GetTime() / 0.5 ) % 2 == 1 ) {
        DrawCircle( 30, GetScreenHeight() - 20, 10, MAROON() );
        DrawText( "RECORDING PNG FRAMES (CTRL+R)", 50, GetScreenHeight() - 25, 10, RED() );
    }
    else {
        DrawText( "Press CTRL+R to record PNG frames (GIF not ported)", 10, GetScreenHeight() - 25, 10, DARKGRAY() );
    }
    EndDrawing();
}
CloseWindow();
