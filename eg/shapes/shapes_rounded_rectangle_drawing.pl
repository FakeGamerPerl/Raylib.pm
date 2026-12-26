use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - rounded rectangle drawing
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_rounded_rectangle_drawing.c
# GUI controls use the upstream raygui widgets.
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
    my $rec = { x => ( ( $screenWidth - $width - 250 ) / 2.0 ), y => ( ( $screenHeight - $height ) / 2.0 ), width => $width, height => $height };
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawLine( 560, 0, 560, GetScreenHeight(), Fade( LIGHTGRAY(), 0.6 ) );
    DrawRectangle( 560, 0, GetScreenWidth() - 500, GetScreenHeight(), Fade( LIGHTGRAY(), 0.3 ) );
    DrawRectangleRec( $rec, Fade( GOLD(), 0.6 ) )                                                      if $drawRect;
    DrawRectangleRounded( $rec, $roundness, int($segments), Fade( MAROON(), 0.2 ) )                    if $drawRoundedRect;
    DrawRectangleRoundedLinesEx( $rec, $roundness, int($segments), $lineThick, Fade( MAROON(), 0.4 ) ) if $drawRoundedLines;
    GuiSliderBar( { x => 640, y => 40,  width => 105, height => 20 }, 'Width',     sprintf( '%.2f', $width ),     $width,     0, $screenWidth - 300 );
    GuiSliderBar( { x => 640, y => 70,  width => 105, height => 20 }, 'Height',    sprintf( '%.2f', $height ),    $height,    0, $screenHeight - 50 );
    GuiSliderBar( { x => 640, y => 140, width => 105, height => 20 }, 'Roundness', sprintf( '%.2f', $roundness ), $roundness, 0.0, 1.0 );
    GuiSliderBar( { x => 640, y => 170, width => 105, height => 20 }, 'Thickness', sprintf( '%.2f', $lineThick ), $lineThick, 0,   20 );
    GuiSliderBar( { x => 640, y => 240, width => 105, height => 20 }, 'Segments',  sprintf( '%.2f', $segments ),  $segments,  0,   60 );
    GuiCheckBox( { x => 640, y => 320, width => 20, height => 20 }, 'DrawRoundedRect',  $drawRoundedRect );
    GuiCheckBox( { x => 640, y => 350, width => 20, height => 20 }, 'DrawRoundedLines', $drawRoundedLines );
    GuiCheckBox( { x => 640, y => 380, width => 20, height => 20 }, 'DrawRect',         $drawRect );
    DrawText( sprintf( 'MODE: %s', ( $segments >= 4 ) ? 'MANUAL' : 'AUTO' ), 640, 280, 10, ( $segments >= 4 ) ? MAROON() : DARKGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
