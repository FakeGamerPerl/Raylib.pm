use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - delta time
# https://github.com/raysan5/raylib/blob/master/examples/core/core_delta_time.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - delta time' );
my $currentFps   = 60;
my $deltaCircle  = { x => 0, y => $screenHeight / 3.0 };
my $frameCircle  = { x => 0, y => $screenHeight * ( 2.0 / 3.0 ) };
my $speed        = 10.0;
my $circleRadius = 32.0;
SetTargetFPS($currentFps);

until ( WindowShouldClose() ) {
    my $mouseWheel = GetMouseWheelMove();
    if ( $mouseWheel != 0 ) {
        $currentFps += int($mouseWheel);
        $currentFps = 0 if $currentFps < 0;
        SetTargetFPS($currentFps);
    }
    $deltaCircle->{x} += GetFrameTime() * 6.0 * $speed;
    $frameCircle->{x} += 0.1 * $speed;
    $deltaCircle->{x} = 0 if $deltaCircle->{x} > $screenWidth;
    $frameCircle->{x} = 0 if $frameCircle->{x} > $screenWidth;
    if ( IsKeyPressed(KEY_R) ) {
        $deltaCircle->{x} = 0;
        $frameCircle->{x} = 0;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawCircleV( $deltaCircle, $circleRadius, RED() );
    DrawCircleV( $frameCircle, $circleRadius, BLUE() );
    my $fpsText = $currentFps <= 0 ? sprintf( 'FPS: unlimited (%i)', GetFPS() ) : sprintf( 'FPS: %i (target: %i)', GetFPS(), $currentFps );
    DrawText( $fpsText,                                                     10, 10,  20, DARKGRAY() );
    DrawText( sprintf( 'Frame time: %02.02f ms', GetFrameTime() * 1000.0 ), 10, 30,  20, DARKGRAY() );
    DrawText( 'Use the scroll wheel to change the fps limit, r to reset',   10, 50,  20, DARKGRAY() );
    DrawText( 'FUNC: x += GetFrameTime()*speed',                            10, 90,  20, RED() );
    DrawText( 'FUNC: x += speed',                                           10, 240, 20, BLUE() );
    EndDrawing();
}
CloseWindow();
