use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - rlgl triangle
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_rlgl_triangle.c
# Adapted: rlgl not bound in Raylib.pm; drawn with DrawTriangle/DrawLine.
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_MSAA_4X_HINT);
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - rlgl triangle' );
my @starting      = ( { x => 400.0, y => 150.0 }, { x => 300.0, y => 300.0 }, { x => 500.0, y => 300.0 } );
my @tri           = ( { %{ $starting[0] } }, { %{ $starting[1] } }, { %{ $starting[2] } } );
my $triangleIndex = -1;
my $linesMode     = 0;
my $handleRadius  = 8.0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $linesMode = !$linesMode if IsKeyPressed(KEY_SPACE);
    for my $i ( 0 .. 2 ) {
        if ( CheckCollisionPointCircle( GetMousePosition(), $tri[$i], $handleRadius ) && IsMouseButtonDown(MOUSE_BUTTON_LEFT) ) {
            $triangleIndex = $i;
            last;
        }
    }
    if ( $triangleIndex != -1 ) {
        my $d = GetMouseDelta();
        $tri[$triangleIndex]{x} += $d->{x};
        $tri[$triangleIndex]{y} += $d->{y};
    }
    $triangleIndex = -1 if IsMouseButtonReleased(MOUSE_BUTTON_LEFT);
    if ( IsKeyPressed(KEY_R) ) { @tri = ( { %{ $starting[0] } }, { %{ $starting[1] } }, { %{ $starting[2] } } ); }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ($linesMode) {
        DrawLineEx( $tri[0], $tri[1], 2, RED() );
        DrawLineEx( $tri[1], $tri[2], 2, GREEN() );
        DrawLineEx( $tri[2], $tri[0], 2, BLUE() );
    }
    else {
        # raylib DrawTriangle uses vertex color interpolation in shader? DrawTriangle takes single color.
        # Approximate with solid color gradient not possible; draw filled with MAROON as adaptation.
        DrawTriangle( $tri[0], $tri[2], $tri[1], Fade( MAROON(), 0.5 ) );
        DrawTriangleLines( $tri[0], $tri[1], $tri[2], BLACK() );
    }
    for my $i ( 0 .. 2 ) {
        DrawCircleV( $tri[$i], $handleRadius, Fade( DARKGRAY(), 0.5 ) ) if CheckCollisionPointCircle( GetMousePosition(), $tri[$i], $handleRadius );
        DrawCircleV( $tri[$i], $handleRadius, DARKGRAY() )              if $i == $triangleIndex;
        DrawCircleLinesV( $tri[$i], $handleRadius, BLACK() );
    }
    DrawText( 'SPACE: Toggle lines mode (rlgl adapted)', 10, 10, 20, DARKGRAY() );
    DrawText( 'MOUSE: Click and drag vertex points',     10, 40, 20, DARKGRAY() );
    DrawText( 'R: Reset triangle',                       10, 70, 20, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
