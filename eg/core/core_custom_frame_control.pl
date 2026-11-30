use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - custom frame control
# https://github.com/raysan5/raylib/blob/master/examples/core/core_custom_frame_control.c
# NOTE: The C example requires raylib built with SUPPORT_CUSTOM_FRAME_CONTROL.
# This Perl port uses normal EndDrawing() frame control to avoid black/flicker.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - custom frame control' );
my $previousTime   = GetTime();
my $currentTime    = 0.0;
my $updateDrawTime = 0.0;
my $waitTime       = 0.0;
my $deltaTime      = 1.0 / 60.0;
my $timeCounter    = 0.0;
my $position       = 0.0;
my $pause          = 0;
my $targetFPS      = 60;
SetTargetFPS($targetFPS);

until ( WindowShouldClose() ) {
    $pause = !$pause if IsKeyPressed(KEY_SPACE);
    if ( IsKeyPressed(KEY_UP) ) { $targetFPS += 20; SetTargetFPS( $targetFPS > 0 ? $targetFPS : 0 ); }
    if ( IsKeyPressed(KEY_DOWN) ) { $targetFPS -= 20; $targetFPS = 0 if $targetFPS < 0; SetTargetFPS( $targetFPS > 0 ? $targetFPS : 0 ); }
    $deltaTime = GetFrameTime();
    $deltaTime = 1.0 / 60.0 if $deltaTime <= 0;
    if ( !$pause ) {
        $position += 200 * $deltaTime;
        $position = 0 if $position >= GetScreenWidth();
        $timeCounter += $deltaTime;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    for ( my $i = 0; $i < int( GetScreenWidth() / 200 ); $i++ ) { DrawRectangle( 200 * $i, 0, 1, GetScreenHeight(), SKYBLUE() ); }
    DrawCircle( int($position), int( GetScreenHeight() / 2 - 25 ), 50, RED() );
    DrawText( sprintf( '%03.0f ms', $timeCounter * 1000.0 ), int($position) - 40, int( GetScreenHeight() / 2 - 100 ),                20, MAROON() );
    DrawText( sprintf( 'PosX: %03.0f', $position ),          int($position) - 50, int( GetScreenHeight() / 2 + 40 ),                 20, BLACK() );
    DrawText( "Circle is moving at a constant 200 pixels/sec,\nindependently of the frame rate.", 10,        10,                     20, DARKGRAY() );
    DrawText( 'PRESS SPACE to PAUSE MOVEMENT',                                                    10,        GetScreenHeight() - 60, 20, GRAY() );
    DrawText( 'PRESS UP | DOWN to CHANGE TARGET FPS',                                             10,        GetScreenHeight() - 30, 20, GRAY() );
    DrawText( "TARGET FPS: $targetFPS",                                              GetScreenWidth() - 220, 10,                     20, LIME() );
    DrawText( sprintf( 'CURRENT FPS: %i', GetFPS() ),                                GetScreenWidth() - 220, 40,                     20, GREEN() );
    DrawText( 'NOTE: custom PollInputEvents/SwapScreenBuffer disabled in Perl port', 10,                     GetScreenHeight() - 90, 10, MAROON() );
    EndDrawing();
}
CloseWindow();
