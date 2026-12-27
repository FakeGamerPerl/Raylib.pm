use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - rectangle bounds
# https://github.com/raysan5/raylib/blob/master/examples/text/text_rectangle_bounds.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - rectangle bounds' );

sub draw_text_boxed_selectable ( $font, $text, $rec, $fontSize, $spacing, $wordWrap, $tint, $selectStart, $selectLength, $selectTint,
    $selectBackTint ) {
    my @chars     = split //, $text;
    my $length    = scalar @chars;
    my $scale     = $fontSize / $font->{baseSize};
    my $state     = $wordWrap ? 0 : 1;
    my $startLine = -1;
    my $endLine   = -1;
    my $lastk     = -1;
    my ( $offX, $offY ) = ( 0.0, 0.0 );
    my $i = 0;
    my $k = 0;

    while ( $i < $length ) {
        my $cp   = ord( $chars[$i] );
        my $info = GetGlyphInfo( $font, $cp );
        my $src  = GetGlyphAtlasRec( $font, $cp );
        my $gw   = 0.0;
        if ( $cp != 10 ) {
            $gw = $info->{advanceX} == 0 ? $src->{width} * $scale : $info->{advanceX} * $scale;
            $gw += $spacing if $i + 1 < $length;
        }
        if ( $state == 0 ) {
            $endLine = $i if $cp == 32 || $cp == 9 || $cp == 10;
            if ( ( $offX + $gw ) > $rec->{width} ) {
                $endLine = $i if $endLine < 1;
                $endLine -= 1 if $i == $endLine;
                $endLine = $i - 1 if ( $startLine + 1 ) == $endLine;
                $state   = 1;
            }
            elsif ( ( $i + 1 ) == $length ) {
                $endLine = $i;
                $state   = 1;
            }
            elsif ( $cp == 10 ) { $state = 1 }
            if    ( $state == 1 ) {
                $offX = 0;
                $i    = $startLine;
                $gw   = 0;
                my $tmp = $lastk;
                $lastk = $k - 1;
                $k     = $tmp;
            }
        }
        else {
            if ( $cp == 10 ) {
                if ( !$wordWrap ) {
                    $offY += ( $font->{baseSize} + $font->{baseSize} / 2 ) * $scale;
                    $offX = 0;
                }
            }
            else {
                if ( !$wordWrap && ( ( $offX + $gw ) > $rec->{width} ) ) {
                    $offY += ( $font->{baseSize} + $font->{baseSize} / 2 ) * $scale;
                    $offX = 0;
                }
                last if ( $offY + $font->{baseSize} * $scale ) > $rec->{height};
                my $selected = 0;
                if ( $selectStart >= 0 && $k >= $selectStart && $k < ( $selectStart + $selectLength ) ) {
                    DrawRectangleRec( { x => $rec->{x} + $offX - 1, y => $rec->{y} + $offY, width => $gw, height => $font->{baseSize} * $scale },
                        $selectBackTint );
                    $selected = 1;
                }
                if ( $cp != 32 && $cp != 9 ) {
                    DrawTextCodepoint( $font, $cp, { x => $rec->{x} + $offX, y => $rec->{y} + $offY }, $fontSize, $selected ? $selectTint : $tint );
                }
            }
            if ( $wordWrap && $i == $endLine ) {
                $offY += ( $font->{baseSize} + $font->{baseSize} / 2 ) * $scale;
                $offX      = 0;
                $startLine = $endLine;
                $endLine   = -1;
                $gw        = 0;
                $selectStart += $lastk - $k;
                $k     = $lastk;
                $state = 0;
            }
        }
        $offX += $gw if $offX != 0 || $cp != 32;
        $i++;
        $k++;
    }
}

sub draw_text_boxed ( $font, $text, $rec, $fontSize, $spacing, $wordWrap, $tint ) {
    draw_text_boxed_selectable( $font, $text, $rec, $fontSize, $spacing, $wordWrap, $tint, 0, 0, WHITE(), WHITE() );
}
my $text = "Text cannot escape\tthis container\t...word wrap also works when active so here's a long text for testing.\n\n" .
    'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Nec ullamcorper sit amet risus nullam eget felis eget.';
my $resizing    = 0;
my $wordWrap    = 1;
my $container   = { x => 25.0, y => 25.0, width => $screenWidth - 50.0, height => $screenHeight - 250.0 };
my $resizer     = { x => $container->{x} + $container->{width} - 17, y => $container->{y} + $container->{height} - 17, width => 14, height => 14 };
my $minWidth    = 60;
my $minHeight   = 60;
my $maxWidth    = $screenWidth - 50.0;
my $maxHeight   = $screenHeight - 160.0;
my $lastMouse   = { x => 0.0, y => 0.0 };
my $borderColor = MAROON();
my $font        = GetFontDefault();
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $wordWrap = !$wordWrap if IsKeyPressed(KEY_SPACE);
    my $mouse = GetMousePosition();
    if    ( CheckCollisionPointRec( $mouse, $container ) ) { $borderColor = Fade( MAROON(), 0.4 ) }
    elsif ( !$resizing )                                   { $borderColor = MAROON() }
    if    ($resizing) {
        $resizing = 0 if IsMouseButtonReleased(MOUSE_BUTTON_LEFT);
        my $width = $container->{width} + ( $mouse->{x} - $lastMouse->{x} );
        $container->{width} = $width > $minWidth ? ( $width < $maxWidth ? $width : $maxWidth ) : $minWidth;
        my $height = $container->{height} + ( $mouse->{y} - $lastMouse->{y} );
        $container->{height} = $height > $minHeight ? ( $height < $maxHeight ? $height : $maxHeight ) : $minHeight;
    }
    else {
        $resizing = 1 if IsMouseButtonDown(MOUSE_BUTTON_LEFT) && CheckCollisionPointRec( $mouse, $resizer );
    }
    $resizer->{x} = $container->{x} + $container->{width} - 17;
    $resizer->{y} = $container->{y} + $container->{height} - 17;
    $lastMouse    = {%$mouse};
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangleLinesEx( $container, 3, $borderColor );
    draw_text_boxed( $font, $text,
        { x => $container->{x} + 4, y => $container->{y} + 4, width => $container->{width} - 4, height => $container->{height} - 4 },
        20.0, 2.0, $wordWrap, GRAY() );
    DrawRectangleRec( $resizer, $borderColor );
    DrawRectangle( 0, $screenHeight - 54, $screenWidth, 54, GRAY() );
    DrawRectangleRec( { x => 382.0, y => $screenHeight - 34.0, width => 12.0, height => 12.0 }, MAROON() );
    DrawText( 'Word Wrap: ',                                      313, $screenHeight - 115, 20, BLACK() );
    DrawText( $wordWrap ? 'ON' : 'OFF',                           447, $screenHeight - 115, 20, $wordWrap ? RED() : BLACK() );
    DrawText( 'Press [SPACE] to toggle word wrap',                218, $screenHeight - 86,  20, GRAY() );
    DrawText( 'Click hold & drag the    to resize the container', 155, $screenHeight - 38,  20, RAYWHITE() );
    EndDrawing();
}
CloseWindow();
