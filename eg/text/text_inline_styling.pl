use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - inline styling
# https://github.com/raysan5/raylib/blob/master/examples/text/text_inline_styling.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - inline styling' );

sub draw_text_styled ( $font, $text, $position, $fontSize, $spacing, $color ) {
    $font = GetFontDefault() if $font->{texture}{id} == 0;
    my @chars = split //, $text;
    my $len   = scalar @chars;
    my $front = $color;
    my $back  = { r => 0, g => 0, b => 0, a => 0 };
    my $pad   = 4;
    my ( $offX, $offY ) = ( 0.0, 0.0 );
    my $scale = $fontSize / $font->{baseSize};
    my $i     = 0;

    while ( $i < $len ) {
        my $cp = ord( $chars[$i] );
        if ( $cp == 10 ) {
            $offY += $fontSize;
            $offX = 0;
            $i++;
            next;
        }
        if ( $cp == ord('[') ) {
            if ( $i + 2 < $len && $chars[ $i + 1 ] eq 'r' && $chars[ $i + 2 ] eq ']' ) {
                $front = $color;
                $back  = { r => 0, g => 0, b => 0, a => 0 };
                $i += 3;
                next;
            }
            elsif ( $i + 1 < $len && ( $chars[ $i + 1 ] eq 'c' || $chars[ $i + 1 ] eq 'b' ) ) {
                my $kind = $chars[ $i + 1 ];
                $i += 2;
                my $hex = '';
                while ( $i < $len && $chars[$i] ne ']' ) {
                    if ( $chars[$i] =~ /[0-9A-Fa-f]/ ) { $hex .= $chars[$i]; $i++ }
                    else                               {last}
                }
                my $value = length($hex) ? hex($hex) : 0;
                if   ( $kind eq 'c' ) { $front = GetColor($value) }
                else                  { $back  = GetColor($value) }
                $i++ if $i < $len && $chars[$i] eq ']';
                next;
            }
        }
        my $info = GetGlyphInfo( $font, $cp );
        my $rec  = GetGlyphAtlasRec( $font, $cp );
        my $inc  = $info->{advanceX} == 0 ? $rec->{width} * $scale + $spacing : $info->{advanceX} * $scale + $spacing;
        if ( $back->{a} > 0 ) {
            DrawRectangleRec( { x => $position->{x} + $offX, y => $position->{y} + $offY - $pad, width => $inc, height => $fontSize + 2 * $pad },
                $back );
        }
        if ( $cp != 32 && $cp != 9 ) {
            DrawTextCodepoint( $font, $cp, { x => $position->{x} + $offX, y => $position->{y} + $offY }, $fontSize, $front );
        }
        $offX += $inc;
        $i++;
    }
}

sub measure_text_styled ( $font, $text, $fontSize, $spacing ) {
    my $size = { x => 0.0, y => 0.0 };
    return $size if $font->{texture}{id} == 0 || !length $text;
    my @chars = split //, $text;
    my $len   = scalar @chars;
    my $width = 0.0;
    my $scale = $fontSize / $font->{baseSize};
    my $count = 0;
    my $i     = 0;

    while ( $i < $len ) {
        my $cp = ord( $chars[$i] );
        if ( $cp == ord('[') ) {
            if ( $i + 2 < $len && $chars[ $i + 1 ] eq 'r' && $chars[ $i + 2 ] eq ']' ) {
                $i += 3;
                next;
            }
            elsif ( $i + 1 < $len && ( $chars[ $i + 1 ] eq 'c' || $chars[ $i + 1 ] eq 'b' ) ) {
                $i += 2;
                while ( $i < $len && $chars[$i] ne ']' ) {
                    if   ( $chars[$i] =~ /[0-9A-Fa-f]/ ) { $i++ }
                    else                                 {last}
                }
                $i++ if $i < $len && $chars[$i] eq ']';
                next;
            }
        }
        if ( $cp == 10 ) { $i++; next }
        my $info = GetGlyphInfo( $font, $cp );
        my $rec  = GetGlyphAtlasRec( $font, $cp );
        $width += $info->{advanceX} > 0 ? $info->{advanceX} : $rec->{width} + $info->{offsetX};
        $count++;
        $i++;
    }
    $size->{x} = $width * $scale + ( $count - 1 ) * $spacing;
    $size->{y} = $fontSize;
    return $size;
}
my $colRandom    = RED();
my $frameCounter = 0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $frameCounter++;
    if ( ( $frameCounter % 20 ) == 0 ) {
        $colRandom = { r => GetRandomValue( 0, 255 ), g => GetRandomValue( 0, 255 ), b => GetRandomValue( 0, 255 ), a => 255 };
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    draw_text_styled(
        GetFontDefault(),
        'This changes the [cFF0000FF]foreground color[r] of provided text!!!',
        { x => 100, y => 80 },
        20.0, 2.0, BLACK()
    );
    draw_text_styled(
        GetFontDefault(),
        'This changes the [bFF00FFFF]background color[r] of provided text!!!',
        { x => 100, y => 120 },
        20.0, 2.0, BLACK()
    );
    draw_text_styled(
        GetFontDefault(),
        'This changes the [c00ff00ff][bff0000ff]foreground and background colors[r]!!!',
        { x => 100, y => 160 },
        20.0, 2.0, BLACK()
    );
    draw_text_styled(
        GetFontDefault(),
        'This changes the [c00ff00ff]alpha[r] relative [cffffffff][b000000ff]from source[r] [cff000088]color[r]!!!',
        { x => 100, y => 200 },
        20.0, 2.0, { r => 0, g => 0, b => 0, a => 100 }
    );
    my $text = sprintf( q{Let's be [c%02x%02x%02xFF]CREATIVE[r] !!!}, $colRandom->{r}, $colRandom->{g}, $colRandom->{b} );
    draw_text_styled( GetFontDefault(), $text, { x => 100, y => 240 }, 40.0, 2.0, BLACK() );
    my $textSize = measure_text_styled( GetFontDefault(), $text, 40.0, 2.0 );
    DrawRectangleLines( 100, 240, int( $textSize->{x} ), int( $textSize->{y} ), GREEN() );
    EndDrawing();
}
CloseWindow();
