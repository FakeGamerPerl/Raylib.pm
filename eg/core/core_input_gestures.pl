use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - input gestures
# https://github.com/raysan5/raylib/blob/master/examples/core/core_input_gestures.c
my $MAX_GESTURE_STRINGS = 20;
my $screenWidth         = 800;
my $screenHeight        = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - input gestures' );
my $touchArea      = { x => 220, y => 10, width => $screenWidth - 230, height => $screenHeight - 20 };
my @gestureStrings = ('') x $MAX_GESTURE_STRINGS;
my $gesturesCount  = 0;
my $currentGesture = GESTURE_NONE;
my $lastGesture    = GESTURE_NONE;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $lastGesture    = $currentGesture;
    $currentGesture = GetGestureDetected();
    my $touchPosition = GetTouchPosition(0);
    if ( CheckCollisionPointRec( $touchPosition, $touchArea ) && $currentGesture != GESTURE_NONE ) {
        if ( $currentGesture != $lastGesture ) {
            my $name
                = $currentGesture == GESTURE_TAP       ? 'GESTURE TAP' :
                $currentGesture == GESTURE_DOUBLETAP   ? 'GESTURE DOUBLETAP' :
                $currentGesture == GESTURE_HOLD        ? 'GESTURE HOLD' :
                $currentGesture == GESTURE_DRAG        ? 'GESTURE DRAG' :
                $currentGesture == GESTURE_SWIPE_RIGHT ? 'GESTURE SWIPE RIGHT' :
                $currentGesture == GESTURE_SWIPE_LEFT  ? 'GESTURE SWIPE LEFT' :
                $currentGesture == GESTURE_SWIPE_UP    ? 'GESTURE SWIPE UP' :
                $currentGesture == GESTURE_SWIPE_DOWN  ? 'GESTURE SWIPE DOWN' :
                $currentGesture == GESTURE_PINCH_IN    ? 'GESTURE PINCH IN' :
                $currentGesture == GESTURE_PINCH_OUT   ? 'GESTURE PINCH OUT' :
                '';
            $gestureStrings[$gesturesCount] = $name if $name;
            $gesturesCount++;
            if ( $gesturesCount >= $MAX_GESTURE_STRINGS ) { @gestureStrings = ('') x $MAX_GESTURE_STRINGS; $gesturesCount = 0; }
        }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangleRec( $touchArea, GRAY() );
    DrawRectangle( 225, 15, $screenWidth - 240, $screenHeight - 30, RAYWHITE() );
    DrawText( 'GESTURES TEST AREA', $screenWidth - 270, $screenHeight - 40, 20, Fade( GRAY(), 0.5 ) );
    for my $i ( 0 .. $gesturesCount - 1 ) {
        DrawRectangle( 10, 30 + 20 * $i, 200, 20, Fade( LIGHTGRAY(), $i % 2 == 0 ? 0.5 : 0.3 ) );
        DrawText( $gestureStrings[$i], 35, 36 + 20 * $i, 10, $i < $gesturesCount - 1 ? DARKGRAY() : MAROON() );
    }
    DrawRectangleLines( 10, 29, 200, $screenHeight - 50, GRAY() );
    DrawText( 'DETECTED GESTURES', 50, 15, 10, GRAY() );
    DrawCircleV( $touchPosition, 30, MAROON() ) if $currentGesture != GESTURE_NONE;
    EndDrawing();
}
CloseWindow();
