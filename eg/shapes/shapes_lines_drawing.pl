use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - lines drawing
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_lines_drawing.c
sub v2dist { my ( $a, $b ) = @_; my $dx = $a->{x} - $b->{x}; my $dy = $a->{y} - $b->{y}; sqrt( $dx * $dx + $dy * $dy ) }
sub clampf { my ( $v, $lo, $hi ) = @_; $v < $lo ? $lo : $v > $hi ? $hi : $v }
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - lines drawing' );
my $startText             = 1;
my $mousePositionPrevious = GetMousePosition();
my $canvas                = LoadRenderTexture( $screenWidth, $screenHeight );
my $lineThickness         = 8.0;
my $lineHue               = 0.0;
BeginTextureMode($canvas);
ClearBackground( RAYWHITE() );
EndTextureMode();
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $startText = 0 if IsMouseButtonPressed(MOUSE_BUTTON_LEFT) && $startText;
    if ( IsMouseButtonPressed(MOUSE_BUTTON_MIDDLE) ) {
        BeginTextureMode($canvas);
        ClearBackground( RAYWHITE() );
        EndTextureMode();
    }
    my $left  = IsMouseButtonDown(MOUSE_BUTTON_LEFT);
    my $right = IsMouseButtonDown(MOUSE_BUTTON_RIGHT);
    if ( $left || $right ) {
        my $drawColor = RAYWHITE();
        if ($left) {
            $lineHue += v2dist( $mousePositionPrevious, GetMousePosition() ) / 3.0;
            $lineHue -= 360.0 while $lineHue >= 360.0;
            $drawColor = ColorFromHSV( $lineHue, 1.0, 1.0 );
        }
        BeginTextureMode($canvas);
        DrawCircleV( $mousePositionPrevious, $lineThickness / 2.0, $drawColor );
        DrawCircleV( GetMousePosition(),     $lineThickness / 2.0, $drawColor );
        DrawLineEx( $mousePositionPrevious, GetMousePosition(), $lineThickness, $drawColor );
        EndTextureMode();
    }
    $lineThickness         = clampf( $lineThickness + GetMouseWheelMove(), 1.0, 500.0 );
    $mousePositionPrevious = GetMousePosition();
    BeginDrawing();
    DrawTextureRec(
        $canvas->{texture},
        { x => 0, y => 0, width => $canvas->{texture}{width}, height => -$canvas->{texture}{height} },
        { x => 0, y => 0 }, WHITE()
    );
    DrawCircleLinesV( GetMousePosition(), $lineThickness / 2.0, { r => 127, g => 127, b => 127, a => 127 } ) unless $left;
    DrawText( 'try clicking and dragging!', 275, 215, 20, LIGHTGRAY() ) if $startText;
    EndDrawing();
}
UnloadRenderTexture($canvas);
CloseWindow();
