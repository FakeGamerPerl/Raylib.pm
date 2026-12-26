use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - clipboard text
# https://github.com/raysan5/raylib/blob/master/examples/core/core_clipboard_text.c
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
my ( $btnCutPressed, $btnCopyPressed, $btnPastePressed, $btnClearPressed, $btnRandomPressed ) = ( 0, 0, 0, 0, 0 );
GuiSetStyle( DEFAULT(), TEXT_SIZE(), 20 );
GuiSetIconScale(2);
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    if ($btnCutPressed) {
        SetClipboardText($inputBuffer);
        $clipboardText = GetClipboardText() // '';
        $inputBuffer   = '';
    }
    if ($btnCopyPressed) {
        SetClipboardText($inputBuffer);
        $clipboardText = GetClipboardText() // '';
    }
    if ($btnPastePressed) {
        $clipboardText = GetClipboardText() // '';
        $inputBuffer   = $clipboardText if defined $clipboardText;
    }
    if ($btnClearPressed) { $inputBuffer = ''; }
    if ($btnRandomPressed) { $inputBuffer = $sampleTexts[ GetRandomValue( 0, $#sampleTexts ) ]; }

    if ( IsKeyDown(KEY_LEFT_CONTROL()) || IsKeyDown(KEY_RIGHT_CONTROL()) ) {
        if ( IsKeyPressed(KEY_X()) ) {
            SetClipboardText($inputBuffer);
            $inputBuffer   = '';
            $clipboardText = GetClipboardText() // '';
        }
        if ( IsKeyPressed(KEY_C()) ) {
            SetClipboardText($inputBuffer);
            $clipboardText = GetClipboardText() // '';
        }
        if ( IsKeyPressed(KEY_V()) ) {
            $clipboardText = GetClipboardText() // '';
            $inputBuffer   = $clipboardText if defined $clipboardText;
        }
    }

    BeginDrawing();
    ClearBackground( RAYWHITE() );

    GuiLabel( { x => 50, y => 20, width => 700, height => 36 }, 'Use the BUTTONS or KEY SHORTCUTS:' );
    DrawText( '[CTRL+X] - CUT | [CTRL+C] COPY | [CTRL+V] | PASTE', 50, 60, 20, MAROON() );

    if ( GuiTextBox( { x => 50, y => 120, width => 652, height => 40 }, $inputBuffer, 256, $textBoxEditMode ) ) {
        $textBoxEditMode = !$textBoxEditMode;
    }
    $btnRandomPressed = GuiButton( { x => 50 + 652 + 8, y => 120, width => 40, height => 40 }, '#77#' );

    $btnCutPressed    = GuiButton( { x => 50,           y => 180, width => 158, height => 40 }, '#17#CUT' );
    $btnCopyPressed   = GuiButton( { x => 50 + 165,     y => 180, width => 158, height => 40 }, '#16#COPY' );
    $btnPastePressed  = GuiButton( { x => 50 + 165 * 2, y => 180, width => 158, height => 40 }, '#18#PASTE' );
    $btnClearPressed  = GuiButton( { x => 50 + 165 * 3, y => 180, width => 158, height => 40 }, '#143#CLEAR' );

    GuiSetState( STATE_DISABLED() );
    GuiLabel( { x => 50, y => 260, width => 700, height => 40 }, 'Clipboard current text data:' );
    GuiSetStyle( TEXTBOX(), TEXT_READONLY(), 1 );
    GuiTextBox( { x => 50, y => 300, width => 700, height => 40 }, $clipboardText, 256, 0 );
    GuiSetStyle( TEXTBOX(), TEXT_READONLY(), 0 );
    GuiLabel( { x => 50, y => 360, width => 700, height => 40 }, 'Try copying text from other applications and pasting here!' );
    GuiSetState( STATE_NORMAL() );

    EndDrawing();
}
CloseWindow();
