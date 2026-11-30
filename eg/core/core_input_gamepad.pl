use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - input gamepad
# https://github.com/raysan5/raylib/blob/master/examples/core/core_input_gamepad.c
# NOTE: Uses raylib 6.0 gamepad API as bound by Raylib.pm.
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_MSAA_4X_HINT);
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - input gamepad' );
SetTargetFPS(60);

sub draw_gamepad_button {
    my ( $x, $y, $label, $down ) = @_;
    DrawRectangle( $x, $y, 35, 25, $down ? RED() : LIGHTGRAY() );
    DrawRectangleLines( $x, $y, 35, 25, DARKGRAY() );
    DrawText( $label, $x + 4, $y + 6, 10, $down ? WHITE() : BLACK() );
}
until ( WindowShouldClose() ) {
    my $gamepad = 0;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ( IsGamepadAvailable($gamepad) ) {
        DrawText( "Gamepad name: " . ( GetGamepadName($gamepad) // '' ), 10, 10, 20, BLACK() );
        DrawText( "Axes: " . GetGamepadAxisCount($gamepad),              10, 35, 20, DARKGRAY() );
        my @buttons = (
            [ GAMEPAD_BUTTON_LEFT_FACE_UP,     'UP' ],
            [ GAMEPAD_BUTTON_LEFT_FACE_RIGHT,  'RIGHT' ],
            [ GAMEPAD_BUTTON_LEFT_FACE_DOWN,   'DOWN' ],
            [ GAMEPAD_BUTTON_LEFT_FACE_LEFT,   'LEFT' ],
            [ GAMEPAD_BUTTON_RIGHT_FACE_UP,    'Y' ],
            [ GAMEPAD_BUTTON_RIGHT_FACE_RIGHT, 'B' ],
            [ GAMEPAD_BUTTON_RIGHT_FACE_DOWN,  'A' ],
            [ GAMEPAD_BUTTON_RIGHT_FACE_LEFT,  'X' ],
            [ GAMEPAD_BUTTON_LEFT_TRIGGER_1,   'L1' ],
            [ GAMEPAD_BUTTON_LEFT_TRIGGER_2,   'L2' ],
            [ GAMEPAD_BUTTON_RIGHT_TRIGGER_1,  'R1' ],
            [ GAMEPAD_BUTTON_RIGHT_TRIGGER_2,  'R2' ],
            [ GAMEPAD_BUTTON_MIDDLE_LEFT,      'BACK' ],
            [ GAMEPAD_BUTTON_MIDDLE,           'HOME' ],
            [ GAMEPAD_BUTTON_MIDDLE_RIGHT,     'START' ],
            [ GAMEPAD_BUTTON_LEFT_THUMB,       'L3' ],
            [ GAMEPAD_BUTTON_RIGHT_THUMB,      'R3' ]
        );
        for my $i ( 0 .. $#buttons ) {
            my ( $btn, $label ) = @{ $buttons[$i] };
            my $down = IsGamepadButtonDown( $gamepad, $btn );
            draw_gamepad_button( 10 + ( $i % 9 ) * 45, 80 + int( $i / 9 ) * 35, $label, $down );
        }
        DrawText( "Last button: " . GetGamepadButtonPressed(), 10, 190, 20, MAROON() );
        my $lx = GetGamepadAxisMovement( $gamepad, GAMEPAD_AXIS_LEFT_X );
        my $ly = GetGamepadAxisMovement( $gamepad, GAMEPAD_AXIS_LEFT_Y );
        my $rx = GetGamepadAxisMovement( $gamepad, GAMEPAD_AXIS_RIGHT_X );
        my $ry = GetGamepadAxisMovement( $gamepad, GAMEPAD_AXIS_RIGHT_Y );
        DrawText( sprintf( 'Left stick: %.2f, %.2f',  $lx, $ly ), 10, 220, 20, DARKGRAY() );
        DrawText( sprintf( 'Right stick: %.2f, %.2f', $rx, $ry ), 10, 245, 20, DARKGRAY() );
        DrawCircle( 550 + int( $lx * 60 ), 300 + int( $ly * 60 ), 20, MAROON() );
        DrawCircleLines( 550, 300, 60, DARKGRAY() );
        DrawCircle( 700 + int( $rx * 60 ), 300 + int( $ry * 60 ), 20, DARKBLUE() );
        DrawCircleLines( 700, 300, 60, DARKGRAY() );
    }
    else {
        DrawText( 'No gamepad available',            10, 10, 20, GRAY() );
        DrawText( 'Connect a gamepad to test input', 10, 40, 20, LIGHTGRAY() );
    }
    DrawFPS( $screenWidth - 90, 10 );
    EndDrawing();
}
CloseWindow();
