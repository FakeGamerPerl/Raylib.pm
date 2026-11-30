use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - input actions
# https://github.com/raysan5/raylib/blob/master/examples/core/core_input_actions.c
use constant { ACTION_UP => 0, ACTION_LEFT => 1, ACTION_DOWN => 2, ACTION_RIGHT => 3, ACTION_FIRE => 4, MAX_ACTION => 5 };
use constant { INPUT_KEYBOARD => 0, INPUT_GAMEPAD => 1 };
my @actionNames = ( 'up', 'left', 'down', 'right', 'fire' );

# 2D array [input][action] = {type,key/button,axisIndex,axisDir}
my @actionInputs = (
    [    # keyboard
        { type => INPUT_KEYBOARD, index => KEY_W }, { type => INPUT_KEYBOARD, index => KEY_A }, { type => INPUT_KEYBOARD, index => KEY_S },
        { type => INPUT_KEYBOARD, index => KEY_D }, { type => INPUT_KEYBOARD, index => KEY_SPACE }
    ], [    # gamepad
        { type => INPUT_GAMEPAD, index => GAMEPAD_BUTTON_LEFT_FACE_UP,    axis => GAMEPAD_AXIS_LEFT_Y, axisDir => -1 },
        { type => INPUT_GAMEPAD, index => GAMEPAD_BUTTON_LEFT_FACE_LEFT,  axis => GAMEPAD_AXIS_LEFT_X, axisDir => -1 },
        { type => INPUT_GAMEPAD, index => GAMEPAD_BUTTON_LEFT_FACE_DOWN,  axis => GAMEPAD_AXIS_LEFT_Y, axisDir =>  1 },
        { type => INPUT_GAMEPAD, index => GAMEPAD_BUTTON_LEFT_FACE_RIGHT, axis => GAMEPAD_AXIS_LEFT_X, axisDir =>  1 },
        { type => INPUT_GAMEPAD, index => GAMEPAD_BUTTON_RIGHT_FACE_DOWN }
    ]
);
my $gamepadIndex = 0;

sub is_action_pressed {
    my ($action) = @_;
    for my $set (@actionInputs) {
        my $inp = $set->[$action];
        if ( $inp->{type} == INPUT_KEYBOARD ) {
            return 1 if IsKeyPressed( $inp->{index} );
        }
        else {
            return 1 if IsGamepadAvailable($gamepadIndex) && IsGamepadButtonPressed( $gamepadIndex, $inp->{index} );
        }
    }
    return 0;
}

sub is_action_down {
    my ($action) = @_;
    for my $set (@actionInputs) {
        my $inp = $set->[$action];
        if ( $inp->{type} == INPUT_KEYBOARD ) {
            return 1 if IsKeyDown( $inp->{index} );
        }
        else {
            return 1 if IsGamepadAvailable($gamepadIndex) && IsGamepadButtonDown( $gamepadIndex, $inp->{index} );
            if ( IsGamepadAvailable($gamepadIndex) && defined $inp->{axis} ) {
                my $v = GetGamepadAxisMovement( $gamepadIndex, $inp->{axis} );
                return 1 if $inp->{axisDir} < 0 && $v < -0.5;
                return 1 if $inp->{axisDir} > 0 && $v > 0.5;
            }
        }
    }
    return 0;
}

sub is_action_released {
    my ($action) = @_;
    for my $set (@actionInputs) {
        my $inp = $set->[$action];
        if ( $inp->{type} == INPUT_KEYBOARD ) {
            return 1 if IsKeyReleased( $inp->{index} );
        }
        else {
            return 1 if IsGamepadAvailable($gamepadIndex) && IsGamepadButtonReleased( $gamepadIndex, $inp->{index} );
        }
    }
    return 0;
}
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - input actions' );
my $position = { x => $screenWidth / 2.0, y => $screenHeight / 2.0 };
my $log      = '';
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $speed = 300 * GetFrameTime();
    $position->{y} -= $speed if is_action_down(ACTION_UP);
    $position->{y} += $speed if is_action_down(ACTION_DOWN);
    $position->{x} -= $speed if is_action_down(ACTION_LEFT);
    $position->{x} += $speed if is_action_down(ACTION_RIGHT);
    for my $a ( 0 .. MAX_ACTION- 1 ) {
        $log = "Pressed: $actionNames[$a]"  if is_action_pressed($a);
        $log = "Released: $actionNames[$a]" if is_action_released($a);
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Input Actions: W/A/S/D or gamepad dpad/stick, Space/fire', 20, 20, 20, DARKGRAY() );
    DrawText( $log,                                                       20, 50, 20, MAROON() );
    DrawCircleV( $position, 25, BLUE() );
    for my $a ( 0 .. MAX_ACTION- 1 ) {
        my $down = is_action_down($a);
        DrawRectangle( 20 + $a * 120, 400, 110, 30, $down         ? RED()   : LIGHTGRAY() );
        DrawText( $actionNames[$a], 30 + $a * 120, 408, 20, $down ? WHITE() : DARKGRAY() );
    }
    EndDrawing();
}
CloseWindow();
