use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - input mouse
# https://github.com/raysan5/raylib/blob/master/examples/core/core_input_mouse.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - input mouse' );
my $ballPosition = { x => -100.0, y => -100.0 };
my $ballColor    = DARKBLUE();
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ( IsKeyPressed(KEY_H) ) {
        if   ( IsCursorHidden() ) { ShowCursor(); }
        else                      { HideCursor(); }
    }
    $ballPosition = GetMousePosition();
    if    ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) )    { $ballColor = MAROON(); }
    elsif ( IsMouseButtonPressed(MOUSE_BUTTON_MIDDLE) )  { $ballColor = LIME(); }
    elsif ( IsMouseButtonPressed(MOUSE_BUTTON_RIGHT) )   { $ballColor = DARKBLUE(); }
    elsif ( IsMouseButtonPressed(MOUSE_BUTTON_SIDE) )    { $ballColor = PURPLE(); }
    elsif ( IsMouseButtonPressed(MOUSE_BUTTON_EXTRA) )   { $ballColor = YELLOW(); }
    elsif ( IsMouseButtonPressed(MOUSE_BUTTON_FORWARD) ) { $ballColor = ORANGE(); }
    elsif ( IsMouseButtonPressed(MOUSE_BUTTON_BACK) )    { $ballColor = BEIGE(); }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawCircleV( $ballPosition, 40, $ballColor );
    DrawText( 'move ball with mouse and click mouse button to change color', 10, 10, 20, DARKGRAY() );
    DrawText( "Press 'H' to toggle cursor visibility",                       10, 30, 20, DARKGRAY() );
    if   ( IsCursorHidden() ) { DrawText( 'CURSOR HIDDEN',  20, 60, 20, RED() ); }
    else                      { DrawText( 'CURSOR VISIBLE', 20, 60, 20, LIME() ); }
    EndDrawing();
}
CloseWindow();
