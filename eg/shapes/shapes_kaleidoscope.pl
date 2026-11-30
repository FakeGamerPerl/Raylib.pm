use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - kaleidoscope
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_kaleidoscope.c
# Adapted: raygui buttons replaced with keyboard/mouse controls. Vector2 helpers in Perl.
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
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $mousePos     = GetMousePosition();
    my $prevMousePos = { x => $mousePos->{x} - GetMouseDelta()->{x}, y => $mousePos->{y} - GetMouseDelta()->{y} };
    my $lineStart    = v2sub( $mousePos,     $offset );
    my $lineEnd      = v2sub( $prevMousePos, $offset );
    if ( IsMouseButtonDown(MOUSE_BUTTON_LEFT) ) {
        for ( 1 .. $symmetry ) {
            last if scalar(@lines) >= MAX_DRAW_LINES - 1;
            $lineStart = v2rotate( $lineStart, $angle );
            $lineEnd   = v2rotate( $lineEnd,   $angle );
            push @lines, { start => $lineStart, end => $lineEnd };
            push @lines, { start => v2mul( $lineStart, $scaleVector ), end => v2mul( $lineEnd, $scaleVector ) };
        }
        $currentLineCounter = scalar(@lines);
    }
    if ( IsKeyPressed(KEY_R) ) { @lines = (); $currentLineCounter = 0; }
    $currentLineCounter -= 2 if IsKeyPressed(KEY_LEFT)  && $currentLineCounter >= 2;
    $currentLineCounter += 2 if IsKeyPressed(KEY_RIGHT) && $currentLineCounter + 2 <= scalar(@lines);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode2D($camera);
    for my $i ( 0 .. int( $currentLineCounter / 2 ) - 1 ) {
        my $a = $lines[ $i * 2 ];
        my $b = $lines[ $i * 2 + 1 ];
        DrawLineEx( $a->{start}, $a->{end}, $thickness, BLACK() );
        DrawLineEx( $b->{start}, $b->{end}, $thickness, BLACK() );
    }
    EndMode2D();
    DrawText( sprintf( "LINES: %d/%d | R reset | LEFT/RIGHT undo/redo", $currentLineCounter, MAX_DRAW_LINES ), 10, $screenHeight - 30, 20, MAROON() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
