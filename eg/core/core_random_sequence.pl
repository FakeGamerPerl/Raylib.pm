use v5.40;
use blib;
use Affix  qw[:all];
use Raylib qw[:all];

# Based on raylib [core] example - random sequence
# https://github.com/raysan5/raylib/blob/master/examples/core/core_random_sequence.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - random sequence' );

sub generate_random_color {
    return { r => GetRandomValue( 0, 255 ), g => GetRandomValue( 0, 255 ), b => GetRandomValue( 0, 255 ), a => 255 };
}

sub generate_random_color_rect_sequence {
    my ( $rectCount, $rectWidth, $sw, $sh ) = @_;
    my $seq = LoadRandomSequence( $rectCount, 0, $rectCount - 1 );
    my @seq;
    if ( ref($seq) eq 'ARRAY' ) { @seq = @$seq; }
    else {
        my $arr = Affix::cast( $seq, Affix::Array( [ Affix::Int(), $rectCount ] ) );
        @seq = @$arr;
    }
    my $rectSeqWidth = $rectCount * $rectWidth;
    my $startX       = ( $sw - $rectSeqWidth ) * 0.5;
    my @rects;
    for my $i ( 0 .. $rectCount - 1 ) {
        my $v          = $seq[$i] // 0;
        my $rectHeight = ( $v - 0 ) / ( ( $rectCount - 1 ) || 1 ) * $sh;    # remap
        push @rects,
            {
            color => generate_random_color(),
            rect  => { x => $startX + $i * $rectWidth, y => $sh - $rectHeight, width => $rectWidth, height => $rectHeight }
            };
    }
    UnloadRandomSequence($seq);
    return \@rects;
}

sub shuffle_color_rect_sequence {
    my ( $rects, $rectCount ) = @_;
    my $seq = LoadRandomSequence( $rectCount, 0, $rectCount - 1 );
    my @seq;
    if   ( ref($seq) eq 'ARRAY' ) { @seq    = @$seq; }
    else                          { my $arr = Affix::cast( $seq, Affix::Array( [ Affix::Int(), $rectCount ] ) ); @seq = @$arr; }

    # snapshot original
    my @orig = map { { color => { %{ $_->{color} } }, rect => { %{ $_->{rect} } } } } @$rects;
    for my $i1 ( 0 .. $rectCount - 1 ) {
        my $r2 = $orig[ $seq[$i1] ];
        $rects->[$i1]{color}        = { %{ $r2->{color} } };
        $rects->[$i1]{rect}{height} = $r2->{rect}{height};
        $rects->[$i1]{rect}{y}      = $r2->{rect}{y};
    }
    UnloadRandomSequence($seq);
}
my $rectCount  = 20;
my $rectSize   = $screenWidth / $rectCount;
my $rectangles = generate_random_color_rect_sequence( $rectCount, $rectSize, $screenWidth, 0.75 * $screenHeight );
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ( IsKeyPressed(KEY_SPACE) ) { shuffle_color_rect_sequence( $rectangles, $rectCount ); }
    if ( IsKeyPressed(KEY_UP) ) {
        $rectCount++;
        $rectSize   = $screenWidth / $rectCount;
        $rectangles = generate_random_color_rect_sequence( $rectCount, $rectSize, $screenWidth, 0.75 * $screenHeight );
    }
    if ( IsKeyPressed(KEY_DOWN) && $rectCount >= 4 ) {
        $rectCount--;
        $rectSize   = $screenWidth / $rectCount;
        $rectangles = generate_random_color_rect_sequence( $rectCount, $rectSize, $screenWidth, 0.75 * $screenHeight );
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangleRec( $_->{rect}, $_->{color} ) for @$rectangles;
    DrawText( 'Press SPACE to shuffle the current sequence',                  10, $screenHeight - 96, 20, BLACK() );
    DrawText( 'Press UP to add a rectangle and generate a new sequence',      10, $screenHeight - 64, 20, BLACK() );
    DrawText( 'Press DOWN to remove a rectangle and generate a new sequence', 10, $screenHeight - 32, 20, BLACK() );
    DrawText( "Count: $rectCount rectangles",                                 10, 10,                 20, MAROON() );
    DrawFPS( $screenWidth - 80, 10 );
    EndDrawing();
}
CloseWindow();
