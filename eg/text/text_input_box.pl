use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - input box
# https://github.com/raysan5/raylib/blob/master/examples/text/text_input_box.c
use constant MAX_INPUT_CHARS => 9;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - input box' );
my $name          = '';
my $letterCount   = 0;
my $textBox       = { x => $screenWidth / 2.0 - 100, y => 180, width => 225, height => 50 };
my $mouseOnText   = 0;
my $framesCounter = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $mouseOnText = CheckCollisionPointRec( GetMousePosition(), $textBox ) ? 1 : 0;
    if ($mouseOnText) {
        SetMouseCursor(MOUSE_CURSOR_IBEAM);
        my $key = GetCharPressed();
        while ( $key > 0 ) {
            if ( $key >= 32 && $key <= 125 && $letterCount < MAX_INPUT_CHARS() ) {
                $name .= chr($key);
                $letterCount++;
            }
            $key = GetCharPressed();
        }
        if ( IsKeyPressed(KEY_BACKSPACE) ) {
            $letterCount-- if $letterCount > 0;
            chop $name     if length $name;
        }
    }
    else              { SetMouseCursor(MOUSE_CURSOR_DEFAULT) }
    if ($mouseOnText) { $framesCounter++ }
    else              { $framesCounter = 0 }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'PLACE MOUSE OVER INPUT BOX!', 240, 140, 20, GRAY() );
    DrawRectangleRec( $textBox, LIGHTGRAY() );
    DrawRectangleLines(
        int( $textBox->{x} ),
        int( $textBox->{y} ),
        int( $textBox->{width} ),
        int( $textBox->{height} ),
        $mouseOnText ? RED() : DARKGRAY()
    );
    DrawText( $name,                                                            int( $textBox->{x} ) + 5, int( $textBox->{y} ) + 8, 40, MAROON() );
    DrawText( sprintf( 'INPUT CHARS: %i/%i', $letterCount, MAX_INPUT_CHARS() ), 315,                      250,                      20, DARKGRAY() );

    if ($mouseOnText) {
        if ( $letterCount < MAX_INPUT_CHARS() ) {
            DrawText( '_', int( $textBox->{x} ) + 8 + MeasureText( $name, 40 ), int( $textBox->{y} ) + 12, 40, MAROON() )
                if ( int( $framesCounter / 20 ) % 2 ) == 0;
        }
        else { DrawText( 'Press BACKSPACE to delete chars...', 230, 300, 20, GRAY() ) }
    }
    EndDrawing();
}
CloseWindow();
