use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - keyboard testbed
# https://github.com/raysan5/raylib/blob/master/examples/core/core_keyboard_testbed.c
# Simplified port: shows key press/repeat/down/up and key code.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - keyboard testbed' );
SetTargetFPS(60);
my @pressed;
until ( WindowShouldClose() ) {
    my $key = GetKeyPressed();
    while ( $key != 0 ) {
        push @pressed, $key;
        shift @pressed if @pressed > 20;
        $key = GetKeyPressed();
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Keyboard testbed',                                       20, 20, 30, DARKGRAY() );
    DrawText( 'Type keys; shows recent key codes from GetKeyPressed()', 20, 60, 20, GRAY() );
    DrawText( 'Hold SPACE to test IsKeyDown / IsKeyPressedRepeat',      20, 90, 20, GRAY() );
    DrawText( 'SPACE down: ' . ( IsKeyDown(KEY_SPACE)            ? 'YES' : 'NO' ), 20, 130, 20, IsKeyDown(KEY_SPACE)          ? RED() : DARKGRAY() );
    DrawText( 'SPACE repeat: ' . ( IsKeyPressedRepeat(KEY_SPACE) ? 'YES' : 'NO' ), 20, 160, 20, IsKeyPressedRepeat(KEY_SPACE) ? RED() : DARKGRAY() );
    DrawText( 'Recent keys:', 20, 210, 20, BLACK() );

    for my $i ( 0 .. $#pressed ) {
        DrawText( sprintf( '%d', $pressed[$i] ), 20 + ( $i % 10 ) * 60, 240 + int( $i / 10 ) * 30, 20, MAROON() );
    }
    EndDrawing();
}
CloseWindow();
