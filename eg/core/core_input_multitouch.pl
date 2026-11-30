use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - input multitouch
# https://github.com/raysan5/raylib/blob/master/examples/core/core_input_multitouch.c
use constant MAX_TOUCH_POINTS => 10;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - input multitouch' );
my @touchPositions = map { { x => 0, y => 0 } } 0 .. MAX_TOUCH_POINTS - 1;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $tCount = GetTouchPointCount();
    $tCount = MAX_TOUCH_POINTS if $tCount > MAX_TOUCH_POINTS;
    for my $i ( 0 .. $tCount - 1 ) { $touchPositions[$i] = GetTouchPosition($i); }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    for my $i ( 0 .. $tCount - 1 ) {
        if ( ( $touchPositions[$i]{x} > 0 ) && ( $touchPositions[$i]{y} > 0 ) ) {
            DrawCircleV( $touchPositions[$i], 34, ORANGE() );
            DrawText( "$i", int( $touchPositions[$i]{x} - 10 ), int( $touchPositions[$i]{y} - 70 ), 40, BLACK() );
        }
    }
    DrawText( 'touch the screen at multiple locations to get multiple balls', 10, 10, 20, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
