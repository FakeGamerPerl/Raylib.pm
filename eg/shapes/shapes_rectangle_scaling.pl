use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - rectangle scaling
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_rectangle_scaling.c
use constant MOUSE_SCALE_MARK_SIZE => 12;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - rectangle scaling' );
my $rec             = { x => 100.0, y => 100.0, width => 200.0, height => 80.0 };
my $mouseScaleReady = 0;
my $mouseScaleMode  = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $mousePosition = GetMousePosition();
    my $mark          = {
        x      => $rec->{x} + $rec->{width} - MOUSE_SCALE_MARK_SIZE,
        y      => $rec->{y} + $rec->{height} - MOUSE_SCALE_MARK_SIZE,
        width  => MOUSE_SCALE_MARK_SIZE + 0.0,
        height => MOUSE_SCALE_MARK_SIZE + 0.0
    };
    if ( CheckCollisionPointRec( $mousePosition, $mark ) ) {
        $mouseScaleReady = 1;
        $mouseScaleMode  = 1 if IsMouseButtonPressed(MOUSE_BUTTON_LEFT);
    }
    else {
        $mouseScaleReady = 0;
    }
    if ($mouseScaleMode) {
        $mouseScaleReady = 1;
        $rec->{width}    = $mousePosition->{x} - $rec->{x};
        $rec->{height}   = $mousePosition->{y} - $rec->{y};
        $rec->{width}    = MOUSE_SCALE_MARK_SIZE         if $rec->{width} < MOUSE_SCALE_MARK_SIZE;
        $rec->{height}   = MOUSE_SCALE_MARK_SIZE         if $rec->{height} < MOUSE_SCALE_MARK_SIZE;
        $rec->{width}    = GetScreenWidth() - $rec->{x}  if $rec->{width} > GetScreenWidth() - $rec->{x};
        $rec->{height}   = GetScreenHeight() - $rec->{y} if $rec->{height} > GetScreenHeight() - $rec->{y};
        $mouseScaleMode  = 0                             if IsMouseButtonReleased(MOUSE_BUTTON_LEFT);
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Scale rectangle dragging from bottom-right corner!', 10, 10, 20, GRAY() );
    DrawRectangleRec( $rec, Fade( GREEN(), 0.5 ) );
    if ($mouseScaleReady) {
        DrawRectangleLinesEx( $rec, 1, RED() );
        DrawTriangle(
            { x => $rec->{x} + $rec->{width} - MOUSE_SCALE_MARK_SIZE, y => $rec->{y} + $rec->{height} },
            { x => $rec->{x} + $rec->{width},                         y => $rec->{y} + $rec->{height} },
            { x => $rec->{x} + $rec->{width},                         y => $rec->{y} + $rec->{height} - MOUSE_SCALE_MARK_SIZE }, RED()
        );
    }
    EndDrawing();
}
CloseWindow();
