use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - input gestures testbed
# https://github.com/raysan5/raylib/blob/master/examples/core/core_input_gestures_testbed.c
use constant GESTURE_LOG_SIZE => 20;
use constant MAX_TOUCH_COUNT  => 32;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - input gestures testbed' );
my $gestureLogPosition = { x => 10,  y => 10 };
my $logButton1         = { x => 20,  y => $screenHeight - 40, width => 100, height => 30 };
my $logButton2         = { x => 130, y => $screenHeight - 40, width => 100, height => 30 };
my $protractorButton   = { x => $screenWidth - 110, y => $screenHeight - 40, width => 100, height => 30 };
my $gestureLogIndex    = 0;
my @gestureLog;
my @gestureLogCount;
my @gestureColor;
my $logMode             = 1;
my $logButton1Colors    = [ GRAY(), GRAY(), MAROON() ];
my $logButton2Colors    = [ GRAY(), GRAY(), MAROON() ];
my $gestureColorIndex   = 0;
my @gestureColors       = ( BLUE(), LIME(), MAROON(), SKYBLUE(), PURPLE(), ORANGE(), BEIGE(), DARKGREEN(), GOLD(), DARKBROWN() );
my $previousGesture     = 0;
my $logPosition         = 2;
my $angleLength         = 90;
my $currentAngleDegrees = 0;
my @finalVector         = { x => 0,   y => 0 };
my $protractorPosition  = { x => 266, y => 315 };
my $enableProtractor    = 1;
my $currentGesture      = 0;
my $currentDragDegrees  = 0;
my $currentPitchDegrees = 0;
my $currentDistance     = 0;
SetTargetFPS(60);

sub get_gesture_name {
    my ($g) = @_;
    return 'None'        if $g == 0;
    return 'Tap'         if $g == GESTURE_TAP();
    return 'Double Tap'  if $g == GESTURE_DOUBLETAP();
    return 'Hold'        if $g == GESTURE_HOLD();
    return 'Drag'        if $g == GESTURE_DRAG();
    return 'Swipe Right' if $g == GESTURE_SWIPE_RIGHT();
    return 'Swipe Left'  if $g == GESTURE_SWIPE_LEFT();
    return 'Swipe Up'    if $g == GESTURE_SWIPE_UP();
    return 'Swipe Down'  if $g == GESTURE_SWIPE_DOWN();
    return 'Pinch In'    if $g == GESTURE_PINCH_IN();
    return 'Pinch Out'   if $g == GESTURE_PINCH_OUT();
    return 'Unknown';
}

sub get_angle {
    my ( $a, $b ) = @_;
    my $dot = $a->{x} * $b->{x} + $a->{y} * $b->{y};
    my $ma  = sqrt( $a->{x} * $a->{x} + $a->{y} * $a->{y} );
    my $mb  = sqrt( $b->{x} * $b->{x} + $b->{y} * $b->{y} );
    return 0 if $ma == 0 || $mb == 0;
    my $angle = $dot / ( $ma * $mb );
    $angle =  1 if $angle > 1;
    $angle = -1 if $angle < -1;
    my $deg = atan2( sqrt( 1 - $angle * $angle ), $angle ) * 180 / 3.141592653589793;
    return $deg;
}
until ( WindowShouldClose() ) {
    my $lastGesture = $currentGesture;
    $currentGesture      = GetGestureDetected();
    $currentDragDegrees  = get_angle( { x => 0, y => -1 }, GetGestureDragVector() );
    $currentPitchDegrees = get_angle( { x => 0, y => -1 }, GetGesturePinchVector() );
    my $pinch = GetGesturePinchVector();
    $currentDistance = sqrt( $pinch->{x} * $pinch->{x} + $pinch->{y} * $pinch->{y} );
    if ( ( IsGestureDetected( GESTURE_TAP() ) && $logMode == 3 ) ||
        ( IsGestureDetected($currentGesture) && $logMode == 1 ) ||
        ( IsGestureDetected($currentGesture) && $logMode == 2 && $currentGesture != $lastGesture ) ) {
        if ( $logMode != 2 || $gestureLogIndex == 0 || $currentGesture != $gestureLog[ $gestureLogIndex - 1 ] ) {
            $gestureLog[$gestureLogIndex]      = $currentGesture;
            $gestureLogCount[$gestureLogIndex] = 1;
            $gestureColor[$gestureLogIndex]    = $gestureColors[$gestureColorIndex];
            $gestureLogIndex++;
            if ( $gestureLogIndex >= GESTURE_LOG_SIZE ) { $gestureLogIndex = 0; $logPosition = 0; $gestureLogIndex = 0; }
            $gestureColorIndex = ( $gestureColorIndex + 1 ) % 10;
        }
        elsif ( $logMode == 2 && $currentGesture == $gestureLog[ $gestureLogIndex - 1 ] ) {
            $gestureLogCount[ $gestureLogIndex - 1 ]++;
        }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangleRec( { x => 0, y => 0, width => $screenWidth, height => $screenHeight - 50 }, RAYWHITE() );
    DrawRectangleRec( { x => 0, y => $screenHeight - 50, width => $screenWidth, height => 50 }, LIGHTGRAY() );
    my $touchCount = GetTouchPointCount();
    $touchCount = MAX_TOUCH_COUNT if $touchCount > MAX_TOUCH_COUNT;
    for my $i ( 0 .. $touchCount - 1 ) {
        my $p = GetTouchPosition($i);
        if ( $p->{x} > 0 && $p->{y} > 0 ) {
            DrawCircleV( $p, 30, Fade( MAROON(), 0.6 ) );
            DrawText( "$i", int( $p->{x} - 8 ), int( $p->{y} - 15 ), 20, BLACK() );
        }
    }
    if ($enableProtractor) {
        DrawCircleV( $protractorPosition, $angleLength, Fade( GRAY(), 0.3 ) );
        DrawLineV( $protractorPosition, { x => $protractorPosition->{x}, y => $protractorPosition->{y} - $angleLength }, GRAY() );
        my $rad = $currentAngleDegrees * 3.141592653589793 / 180.0;
        my $end = { x => $protractorPosition->{x} + sin($rad) * $angleLength, y => $protractorPosition->{y} - cos($rad) * $angleLength };
        DrawLineV( $protractorPosition, $end, RED() );
        DrawText(
            sprintf( 'Angle: %.1f', $currentAngleDegrees ),
            int( $protractorPosition->{x} - 50 ),
            int( $protractorPosition->{y} + 100 ),
            20, MAROON()
        );
    }
    my $y     = int( $gestureLogPosition->{y} );
    my $start = $logPosition == 2 ? 0                : $gestureLogIndex;
    my $count = $logPosition == 2 ? $gestureLogIndex : GESTURE_LOG_SIZE;
    for ( my $i = 0; $i < $count; $i++ ) {
        my $idx = ( $start + $i ) % GESTURE_LOG_SIZE;
        next unless defined $gestureLog[$idx];
        my $name = get_gesture_name( $gestureLog[$idx] );
        my $msg  = $logMode == 2 ? "$name x$gestureLogCount[$idx]" : $name;
        DrawText( $msg, int( $gestureLogPosition->{x} ), $y, 20, $gestureColor[$idx] // DARKGRAY() );
        $y += 20;
    }
    DrawRectangleRec( $logButton1, Fade( $logButton1Colors->[ $logMode == 1 ? 2 : 0 ], 0.8 ) );
    DrawText( 'LOG ALL', int( $logButton1->{x} + 10 ), int( $logButton1->{y} + 7 ), 10, BLACK() );
    DrawRectangleRec( $logButton2, Fade( $logButton2Colors->[ $logMode == 2 ? 2 : 0 ], 0.8 ) );
    DrawText( 'LOG FILTER', int( $logButton2->{x} + 10 ), int( $logButton2->{y} + 7 ), 10, BLACK() );
    DrawRectangleRec( $protractorButton, Fade( GRAY(), $enableProtractor ? 0.8 : 0.4 ) );
    DrawText( 'PROTRACTOR',       int( $protractorButton->{x} + 10 ), int( $protractorButton->{y} + 7 ), 10, BLACK() );
    DrawText( 'GESTURES TESTBED', $screenWidth - 200,                 20,                                20, Fade( GRAY(), 0.5 ) );
    my $mp = GetMousePosition();

    if ( IsMouseButtonReleased(MOUSE_BUTTON_LEFT) ) {
        $logMode          = 1                  if CheckCollisionPointRec( $mp, $logButton1 );
        $logMode          = 2                  if CheckCollisionPointRec( $mp, $logButton2 );
        $enableProtractor = !$enableProtractor if CheckCollisionPointRec( $mp, $protractorButton );
    }
    $currentAngleDegrees = $currentDragDegrees  if IsGestureDetected( GESTURE_DRAG() );
    $currentAngleDegrees = $currentPitchDegrees if IsGestureDetected( GESTURE_PINCH_IN() ) || IsGestureDetected( GESTURE_PINCH_OUT() );
    EndDrawing();
}
CloseWindow();
