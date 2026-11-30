use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - lines bezier
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_lines_bezier.c
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_MSAA_4X_HINT);
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - lines bezier' );
my $startPoint     = { x => 30.0, y => 30.0 };
my $endPoint       = { x => $screenWidth - 30.0, y => $screenHeight - 30.0 };
my $moveStartPoint = 0;
my $moveEndPoint   = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $mouse = GetMousePosition();
    if    ( CheckCollisionPointCircle( $mouse, $startPoint, 10.0 ) && IsMouseButtonDown(MOUSE_BUTTON_LEFT) ) { $moveStartPoint = 1; }
    elsif ( CheckCollisionPointCircle( $mouse, $endPoint, 10.0 ) && IsMouseButtonDown(MOUSE_BUTTON_LEFT) )   { $moveEndPoint   = 1; }
    if    ($moveStartPoint) { $startPoint = $mouse; $moveStartPoint = 0 if IsMouseButtonReleased(MOUSE_BUTTON_LEFT); }
    if    ($moveEndPoint)   { $endPoint   = $mouse; $moveEndPoint = 0 if IsMouseButtonReleased(MOUSE_BUTTON_LEFT); }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'MOVE START-END POINTS WITH MOUSE', 15, 20, 20, GRAY() );
    DrawLineBezier( $startPoint, $endPoint, 4.0, BLUE() );
    DrawCircleV( $startPoint, CheckCollisionPointCircle( $mouse, $startPoint, 10.0 ) ? 14.0 : 8.0, $moveStartPoint ? RED() : BLUE() );
    DrawCircleV( $endPoint,   CheckCollisionPointCircle( $mouse, $endPoint,   10.0 ) ? 14.0 : 8.0, $moveEndPoint   ? RED() : BLUE() );
    EndDrawing();
}
CloseWindow();
