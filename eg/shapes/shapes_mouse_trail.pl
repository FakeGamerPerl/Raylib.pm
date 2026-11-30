use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - mouse trail
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_mouse_trail.c
use constant MAX_TRAIL_LENGTH => 30;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - mouse trail' );
my @trail = map { { x => 0.0, y => 0.0 } } 1 .. MAX_TRAIL_LENGTH;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $mp            = GetMousePosition();
    my $mousePosition = { x => $mp->{x} + 0.0, y => $mp->{y} + 0.0 };
    for ( my $i = MAX_TRAIL_LENGTH - 1; $i > 0; $i-- ) {
        $trail[$i] = { x => $trail[ $i - 1 ]{x}, y => $trail[ $i - 1 ]{y} };
    }
    $trail[0] = $mousePosition;
    BeginDrawing();
    ClearBackground( BLACK() );
    for my $i ( 0 .. MAX_TRAIL_LENGTH - 1 ) {
        next if $trail[$i]{x} == 0.0 && $trail[$i]{y} == 0.0;
        my $ratio       = ( MAX_TRAIL_LENGTH - $i ) / MAX_TRAIL_LENGTH;
        my $trailColor  = Fade( SKYBLUE(), $ratio * 0.5 + 0.5 );
        my $trailRadius = 15.0 * $ratio;
        DrawCircleV( $trail[$i], $trailRadius, $trailColor );
    }
    DrawCircleV( $mousePosition, 15.0, WHITE() );
    DrawText( 'Move the mouse to see the trail effect!', 10, $screenHeight - 30, 20, LIGHTGRAY() );
    EndDrawing();
}
CloseWindow();
