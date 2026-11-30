use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - window should close
# https://github.com/raysan5/raylib/blob/master/examples/core/core_window_should_close.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - window should close' );
SetExitKey(KEY_NULL);
my $exitWindowRequested = 0;
my $exitWindow          = 0;
SetTargetFPS(60);

until ($exitWindow) {
    $exitWindowRequested = 1 if WindowShouldClose() || IsKeyPressed(KEY_ESCAPE);
    if ($exitWindowRequested) {
        if    ( IsKeyPressed(KEY_Y) ) { $exitWindow          = 1; }
        elsif ( IsKeyPressed(KEY_N) ) { $exitWindowRequested = 0; }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ($exitWindowRequested) {
        DrawRectangle( 0, 100, $screenWidth, 200, BLACK() );
        DrawText( 'Are you sure you want to exit program? [Y/N]', 40, 180, 30, WHITE() );
    }
    else {
        DrawText( 'Try to close the window to get confirmation message!', 120, 200, 20, LIGHTGRAY() );
    }
    EndDrawing();
}
CloseWindow();
