use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - basic screen manager
# https://github.com/raysan5/raylib/blob/master/examples/core/core_basic_screen_manager.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - basic screen manager' );
my $currentScreen = 'LOGO';
my $framesCounter = 0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ( $currentScreen eq 'LOGO' ) {
        $framesCounter++;
        $currentScreen = 'TITLE' if $framesCounter > 120;
    }
    elsif ( $currentScreen eq 'TITLE' ) {
        if ( IsKeyPressed(KEY_ENTER) || IsGestureDetected(GESTURE_TAP) ) {
            $currentScreen = 'GAMEPLAY';
        }
    }
    elsif ( $currentScreen eq 'GAMEPLAY' ) {
        $currentScreen = 'ENDING' if IsKeyPressed(KEY_ENTER) || IsGestureDetected(GESTURE_TAP);
    }
    elsif ( $currentScreen eq 'ENDING' ) {
        $currentScreen = 'TITLE' if IsKeyPressed(KEY_ENTER) || IsGestureDetected(GESTURE_TAP);
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ( $currentScreen eq 'LOGO' ) {
        DrawText( 'LOGO SCREEN',           20,  20,  40, LIGHTGRAY() );
        DrawText( 'WAIT for 2 SECONDS...', 290, 220, 20, GRAY() );
    }
    elsif ( $currentScreen eq 'TITLE' ) {
        DrawRectangle( 0, 0, $screenWidth, $screenHeight, GREEN() );
        DrawText( 'TITLE SCREEN',                                  20,  20,  40, DARKGREEN() );
        DrawText( 'PRESS ENTER or TAP to JUMP to GAMEPLAY SCREEN', 120, 220, 20, DARKGREEN() );
    }
    elsif ( $currentScreen eq 'GAMEPLAY' ) {
        DrawRectangle( 0, 0, $screenWidth, $screenHeight, PURPLE() );
        DrawText( 'GAMEPLAY SCREEN',                             20,  20,  40, MAROON() );
        DrawText( 'PRESS ENTER or TAP to JUMP to ENDING SCREEN', 130, 220, 20, MAROON() );
    }
    elsif ( $currentScreen eq 'ENDING' ) {
        DrawRectangle( 0, 0, $screenWidth, $screenHeight, BLUE() );
        DrawText( 'ENDING SCREEN',                                20,  20,  40, DARKBLUE() );
        DrawText( 'PRESS ENTER or TAP to RETURN to TITLE SCREEN', 120, 220, 20, DARKBLUE() );
    }
    EndDrawing();
}
CloseWindow();
