use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - kaleidoscope
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_kaleidoscope.c
# GUI buttons use the upstream raygui widgets. Vector2 helpers are in Perl.
use constant MAX_DRAW_LINES => 8192;
use constant DEG2RAD        => 3.14159265358979323846 / 180.0;
sub v2sub { my ( $a, $b ) = @_; { x => $a->{x} - $b->{x}, y => $a->{y} - $b->{y} } }
sub v2mul { my ( $a, $b ) = @_; { x => $a->{x} * $b->{x}, y => $a->{y} * $b->{y} } }

sub v2rotate {
    my ( $v, $deg ) = @_;
    my $r = $deg * DEG2RAD;
    my $c = cos($r);
    my $s = sin($r);
    { x => $v->{x} * $c - $v->{y} * $s, y => $v->{x} * $s + $v->{y} * $c };
}
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - kaleidoscope' );
my $symmetry    = 6;
my $angle       = 360.0 / $symmetry;
my $thickness   = 3.0;
my $offset      = { x      => GetRenderWidth() / 2.0, y => GetRenderHeight() / 2.0 };
my $scaleVector = { x      => 1.0, y => -1.0 };
my $camera      = { offset => $offset, target => { x => 0, y => 0 }, rotation => 0.0, zoom => 1.0 };
my @lines;
my $currentLineCounter = 0;
my $totalLineCounter   = 0;
my $resetButtonClicked = 0;
my $backButtonClicked  = 0;
my $nextButtonClicked  = 0;
my $resetButtonRec     = { x => $screenWidth - 55.0, y => 5.0, width => 50, height => 25 };
my $backButtonRec      = { x => $screenWidth - 55.0, y => $screenHeight - 30.0, width => 25, height => 25 };
my $nextButtonRec      = { x => $screenWidth - 30.0, y => $screenHeight - 30.0, width => 25, height => 25 };
my $mousePos           = { x => 0, y => 0 };
my $prevMousePos       = { x => 0, y => 0 };
SetTargetFPS(20);

until ( WindowShouldClose() ) {
    $prevMousePos = $mousePos;
    $mousePos     = GetMousePosition();
    my $lineStart = v2sub( $mousePos,     $offset );
    my $lineEnd   = v2sub( $prevMousePos, $offset );
    if ( IsMouseButtonDown(MOUSE_BUTTON_LEFT) &&
        !CheckCollisionPointRec( $mousePos, $resetButtonRec ) &&
        !CheckCollisionPointRec( $mousePos, $backButtonRec )  &&
        !CheckCollisionPointRec( $mousePos, $nextButtonRec ) ) {
        for ( my $s = 0; $s < $symmetry && $totalLineCounter < MAX_DRAW_LINES - 1; $s++ ) {
            $lineStart                      = v2rotate( $lineStart, $angle );
            $lineEnd                        = v2rotate( $lineEnd,   $angle );
            $lines[$totalLineCounter]       = { start => $lineStart, end => $lineEnd };
            $lines[ $totalLineCounter + 1 ] = { start => v2mul( $lineStart, $scaleVector ), end => v2mul( $lineEnd, $scaleVector ) };
            $totalLineCounter += 2;
            $currentLineCounter = $totalLineCounter;
        }
    }
    if ($resetButtonClicked) {
        @lines              = ();
        $currentLineCounter = 0;
        $totalLineCounter   = 0;
    }
    if ( $backButtonClicked && $currentLineCounter > 0 ) { $currentLineCounter -= 1; }
    if ( $nextButtonClicked && $currentLineCounter < MAX_DRAW_LINES && ( $currentLineCounter + 1 ) <= $totalLineCounter ) {
        $currentLineCounter += 1;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode2D($camera);
    for my $s ( 1 .. $symmetry ) {
        for ( my $i = 0; $i < $currentLineCounter; $i += 2 ) {
            my $a = $lines[$i];
            my $b = $lines[ $i + 1 ];
            DrawLineEx( $a->{start}, $a->{end}, $thickness, BLACK() );
            DrawLineEx( $b->{start}, $b->{end}, $thickness, BLACK() );
        }
    }
    EndMode2D();
    if ( ( $currentLineCounter - 1 ) < 0 ) { GuiDisable(); }
    $backButtonClicked = GuiButton( $backButtonRec, '<' );
    GuiEnable();
    if ( ( $currentLineCounter + 1 ) > $totalLineCounter ) { GuiDisable(); }
    $nextButtonClicked = GuiButton( $nextButtonRec, '>' );
    GuiEnable();
    $resetButtonClicked = GuiButton( $resetButtonRec, 'Reset' );
    DrawText( sprintf( 'LINES: %d/%d', $currentLineCounter, MAX_DRAW_LINES ), 10, $screenHeight - 30, 20, MAROON() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
