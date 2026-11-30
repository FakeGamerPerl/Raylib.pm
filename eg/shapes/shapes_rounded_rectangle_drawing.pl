use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - rounded rectangle drawing
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_rounded_rectangle_drawing.c
# Adapted: raygui controls replaced with keyboard controls.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - rounded rectangle drawing' );
my $roundness        = 0.2;
my $width            = 200.0;
my $height           = 100.0;
my $segments         = 0.0;
my $lineThick        = 1.0;
my $drawRect         = 0;
my $drawRoundedRect  = 1;
my $drawRoundedLines = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $width     += 5    if IsKeyDown(KEY_RIGHT);
    $width     -= 5    if IsKeyDown(KEY_LEFT);
    $height    += 5    if IsKeyDown(KEY_DOWN);
    $height    -= 5    if IsKeyDown(KEY_UP);
    $roundness += 0.01 if IsKeyDown(KEY_R);
    $roundness = 1.0   if $roundness > 1.0;
    $roundness -= 0.01 if IsKeyDown(KEY_E);
    $roundness = 0.0   if $roundness < 0.0;
    $lineThick += 0.1 if IsKeyDown(KEY_T);
    $lineThick -= 0.1 if IsKeyDown(KEY_G);
    $lineThick = 0 if $lineThick < 0;
    $segments += 1 if IsKeyDown(KEY_Y);
    $segments -= 1 if IsKeyDown(KEY_H);
    $segments         = 0                  if $segments < 0;
    $drawRect         = !$drawRect         if IsKeyPressed(KEY_ONE);
    $drawRoundedRect  = !$drawRoundedRect  if IsKeyPressed(KEY_TWO);
    $drawRoundedLines = !$drawRoundedLines if IsKeyPressed(KEY_THREE);
    my $rec = { x => ( ( $screenWidth - $width - 250 ) / 2.0 ), y => ( ( $screenHeight - $height ) / 2.0 ), width => $width, height => $height };
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawLine( 560, 0, 560, GetScreenHeight(), Fade( LIGHTGRAY(), 0.6 ) );
    DrawRectangle( 560, 0, GetScreenWidth() - 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.3 ) );
    DrawRectangleRec( $rec, Fade( GOLD(), 0.6 ) )                                                      if $drawRect;
    DrawRectangleRounded( $rec, $roundness, int($segments), Fade( MAROON(), 0.2 ) )                    if $drawRoundedRect;
    DrawRectangleRoundedLinesEx( $rec, $roundness, int($segments), $lineThick, Fade( MAROON(), 0.4 ) ) if $drawRoundedLines;
    DrawText( 'Arrows width/height',               570, 30, 10, DARKGRAY() );
    DrawText( 'R/E roundness  T/G thick  Y/H seg', 570, 50, 10, DARKGRAY() );
    DrawText(
        sprintf( '1 rect:%s 2 rounded:%s 3 lines:%s', $drawRect ? 'ON' : 'OFF', $drawRoundedRect ? 'ON' : 'OFF', $drawRoundedLines ? 'ON' : 'OFF' ),
        570, 70, 10, DARKGRAY() );
    DrawText( sprintf( 'round %.2f thick %.2f seg %.0f', $roundness, $lineThick, $segments ), 570, 100, 10, BLACK() );
    DrawText( sprintf( 'MODE: %s', ( $segments >= 4 ) ? 'MANUAL' : 'AUTO' ), 570, 120, 10, ( $segments >= 4 ) ? MAROON() : DARKGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
