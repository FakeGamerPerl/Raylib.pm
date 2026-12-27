use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - words alignment
# https://github.com/raysan5/raylib/blob/master/examples/text/text_words_alignment.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - words alignment' );
sub lerp { my ( $a, $b, $t ) = @_; return $a + ( $b - $a ) * $t }
my $textContainerRect = {
    x      => $screenWidth / 2 - $screenWidth / 4,
    y      => $screenHeight / 2 - $screenHeight / 3,
    width  => $screenWidth / 2,
    height => $screenHeight * 2 / 3
};
my @textAlignNameH = ( 'Left', 'Centre', 'Right' );
my @textAlignNameV = ( 'Top',  'Middle', 'Bottom' );
my @words          = split / /, 'raylib is a simple and easy-to-use library to enjoy videogames programming';
my $wordCount      = scalar @words;
my $fontSize       = 40;
my $font           = GetFontDefault();
my $hAlign         = 1;                  # TEXT_ALIGN_CENTRE
my $vAlign         = 1;                  # TEXT_ALIGN_MIDDLE
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $hAlign-- if IsKeyPressed(KEY_LEFT)  && $hAlign > 0;
    $hAlign++ if IsKeyPressed(KEY_RIGHT) && $hAlign < 2;
    $vAlign-- if IsKeyPressed(KEY_UP)    && $vAlign > 0;
    $vAlign++ if IsKeyPressed(KEY_DOWN)  && $vAlign < 2;
    my $wordIndex = $wordCount > 0 ? int( GetTime() ) % $wordCount : 0;
    BeginDrawing();
    ClearBackground( DARKBLUE() );
    DrawText( 'Use Arrow Keys to change the text alignment',                                                              20, 20, 20, LIGHTGRAY() );
    DrawText( sprintf( 'Alignment: Horizontal = %s, Vertical = %s', $textAlignNameH[$hAlign], $textAlignNameV[$vAlign] ), 20, 40, 20, LIGHTGRAY() );
    DrawRectangleRec( $textContainerRect, BLUE() );
    my $textSize = MeasureTextEx( $font, $words[$wordIndex], $fontSize, $fontSize * .1 );
    my $textPos  = {
        x => $textContainerRect->{x} + lerp( 0.0, $textContainerRect->{width} - $textSize->{x},  $hAlign * 0.5 ),
        y => $textContainerRect->{y} + lerp( 0.0, $textContainerRect->{height} - $textSize->{y}, $vAlign * 0.5 )
    };
    DrawTextEx( $font, $words[$wordIndex], $textPos, $fontSize, $fontSize * .1, RAYWHITE() );
    EndDrawing();
}
CloseWindow();
