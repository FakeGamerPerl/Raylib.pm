use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - clipboard text
# https://github.com/raysan5/raylib/blob/master/examples/core/core_clipboard_text.c
# NOTE: original uses raygui; this port uses plain raylib drawing/input.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - clipboard text' );
my @sampleTexts = (
    'Hello from raylib!',
    'The quick brown fox jumps over the lazy dog',
    'Clipboard operations are useful!',
    'raylib is a simple and easy-to-use library',
    'Copy and paste me!'
);
my $clipboardText   = GetClipboardText() // '';
my $inputBuffer     = 'Hello from raylib!';
my $textBoxEditMode = 0;
SetTargetFPS(60);

sub draw_button {
    my ( $rect, $text ) = @_;
    my $mouse = GetMousePosition();
    my $hover = CheckCollisionPointRec( $mouse, $rect );
    my $down  = $hover && IsMouseButtonDown(MOUSE_BUTTON_LEFT);
    my $color = $down ? DARKGRAY() : $hover ? LIGHTGRAY() : GRAY();
    DrawRectangleRec( $rect, $color );
    DrawRectangleLinesEx( $rect, 1, DARKGRAY() );
    my $tw = MeasureText( $text, 20 );
    DrawText( $text, int( $rect->{x} + ( $rect->{width} - $tw ) / 2 ), int( $rect->{y} + 10 ), 20, BLACK() );
    return $hover && IsMouseButtonReleased(MOUSE_BUTTON_LEFT);
}
until ( WindowShouldClose() ) {
    my $btnCut    = draw_button( { x => 50, y => 180, width => 158, height => 40 }, 'CUT' );
    my $btnCopy   = draw_button( { x => 215, y => 180, width => 158, height => 40 }, 'COPY' );
    my $btnPaste  = draw_button( { x => 380, y => 180, width => 158, height => 40 }, 'PASTE' );
    my $btnClear  = draw_button( { x => 545, y => 180, width => 158, height => 40 }, 'CLEAR' );
    my $btnRandom = draw_button( { x => 710, y => 120, width => 40, height => 40 }, '#' );
    my $textBox   = { x => 50, y => 120, width => 652, height => 40 };
    my $mouse     = GetMousePosition();
    if ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) ) {
        $textBoxEditMode = CheckCollisionPointRec( $mouse, $textBox ) ? 1 : 0;
    }
    if ($textBoxEditMode) {
        my $key = GetCharPressed();
        while ( $key > 0 ) {
            $inputBuffer .= chr($key) if $key >= 32 && $key <= 125 && length($inputBuffer) < 255;
            $key = GetCharPressed();
        }
        if ( IsKeyPressed(KEY_BACKSPACE) && length($inputBuffer) > 0 ) {
            chop $inputBuffer;
        }
    }
    if ($btnCut)    { SetClipboardText($inputBuffer); $clipboardText = GetClipboardText() // ''; $inputBuffer = ''; }
    if ($btnCopy)   { SetClipboardText($inputBuffer); $clipboardText = GetClipboardText() // ''; }
    if ($btnPaste)  { $clipboardText = GetClipboardText() // ''; $inputBuffer = $clipboardText if defined $clipboardText; }
    if ($btnClear)  { $inputBuffer   = ''; }
    if ($btnRandom) { $inputBuffer   = $sampleTexts[ GetRandomValue( 0, $#sampleTexts ) ]; }
    if ( IsKeyDown(KEY_LEFT_CONTROL) || IsKeyDown(KEY_RIGHT_CONTROL) ) {
        if ( IsKeyPressed(KEY_X) ) { SetClipboardText($inputBuffer); $inputBuffer   = ''; $clipboardText = GetClipboardText() // ''; }
        if ( IsKeyPressed(KEY_C) ) { SetClipboardText($inputBuffer); $clipboardText = GetClipboardText() // ''; }
        if ( IsKeyPressed(KEY_V) ) { $clipboardText = GetClipboardText() // ''; $inputBuffer = $clipboardText if defined $clipboardText; }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Use the BUTTONS or KEY SHORTCUTS:',               50, 20, 20, DARKGRAY() );
    DrawText( '[CTRL+X] - CUT | [CTRL+C] COPY | [CTRL+V] PASTE', 50, 60, 20, MAROON() );
    DrawRectangleRec( $textBox, LIGHTGRAY() );
    DrawRectangleLinesEx( $textBox, 1, $textBoxEditMode ? RED() : DARKGRAY() );
    DrawText( $inputBuffer, 60, 130, 20, MAROON() );

    if ( $textBoxEditMode && ( ( int( GetTime() * 2 ) % 2 ) == 0 ) ) {
        my $tw = MeasureText( $inputBuffer, 20 );
        DrawText( '_', 60 + $tw, 130, 20, MAROON() );
    }

    # redraw buttons on top for visual state (simple port)
    draw_button( { x => 50,  y => 180, width => 158, height => 40 }, 'CUT' );
    draw_button( { x => 215, y => 180, width => 158, height => 40 }, 'COPY' );
    draw_button( { x => 380, y => 180, width => 158, height => 40 }, 'PASTE' );
    draw_button( { x => 545, y => 180, width => 158, height => 40 }, 'CLEAR' );
    draw_button( { x => 710, y => 120, width => 40,  height => 40 }, '#' );
    DrawText( 'Clipboard current text data:', 50, 260, 20, GRAY() );
    DrawRectangle( 50, 300, 700, 40, Fade( LIGHTGRAY(), 0.4 ) );
    DrawRectangleLines( 50, 300, 700, 40, GRAY() );
    DrawText( substr( $clipboardText // '', 0, 80 ),                        60, 310, 20, DARKGRAY() );
    DrawText( 'Try copying text from other applications and pasting here!', 50, 360, 20, GRAY() );
    EndDrawing();
}
CloseWindow();
