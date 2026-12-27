use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - 3d drawing
# https://github.com/raysan5/raylib/blob/master/examples/text/text_3d_drawing.c
use constant LETTER_BOUNDRY_SIZE => 0.25;
use constant TEXT_MAX_LAYERS     => 32;
use constant GLSL_VERSION        => 330;
my $showLetterBoundry = 0;
my $showTextBoundry   = 0;

sub v3 ( $x, $y, $z ) { { x => $x, y => $y, z => $z } }

sub random_color ( $s, $v ) {
    my $h = ( GetRandomValue( 0, 360 ) * 1.618033988749895 ) % 360;
    return ColorFromHSV( $h, $s, $v );
}

sub draw_text_codepoint_3d ( $font, $codepoint, $position, $fontSize, $backface, $tint ) {
    my $info  = GetGlyphInfo( $font, $codepoint );
    my $rec   = GetGlyphAtlasRec( $font, $codepoint );
    my $scale = $fontSize / $font->{baseSize};
    my $pad   = $font->{glyphPadding};
    my $pos = {
        x => $position->{x} + ( $info->{offsetX} - $pad ) * $scale,
        y => $position->{y},
        z => $position->{z} + ( $info->{offsetY} - $pad ) * $scale,
    };
    my $src = {
        x      => $rec->{x} - $pad,
        y      => $rec->{y} - $pad,
        width  => $rec->{width} + 2 * $pad,
        height => $rec->{height} + 2 * $pad,
    };
    my $width  = $src->{width} * $scale;
    my $height = $src->{height} * $scale;
    return unless $font->{texture}{id} > 0;
    my $tx = $src->{x} / $font->{texture}{width};
    my $ty = $src->{y} / $font->{texture}{height};
    my $tw = ( $src->{x} + $src->{width} ) / $font->{texture}{width};
    my $th = ( $src->{y} + $src->{height} ) / $font->{texture}{height};
    if ($showLetterBoundry) {
        DrawCubeWiresV(
            v3( $pos->{x} + $width / 2, $pos->{y}, $pos->{z} + $height / 2 ),
            v3( $width, LETTER_BOUNDRY_SIZE(), $height ), VIOLET()
        );
    }
    rlCheckRenderBatchLimit( 4 + 4 * $backface );
    rlSetTexture( $font->{texture}{id} );
    rlPushMatrix();
    rlTranslatef( $pos->{x}, $pos->{y}, $pos->{z} );
    rlBegin(RL_QUADS);
    rlColor4ub( int( $tint->{r} ), int( $tint->{g} ), int( $tint->{b} ), int( $tint->{a} ) );
    rlNormal3f( 0.0, 1.0, 0.0 );
    rlTexCoord2f( $tx, $ty ); rlVertex3f( 0,       0, 0 );
    rlTexCoord2f( $tx, $th ); rlVertex3f( 0,       0, $height );
    rlTexCoord2f( $tw, $th ); rlVertex3f( $width,  0, $height );
    rlTexCoord2f( $tw, $ty ); rlVertex3f( $width,  0, 0 );
    if ($backface) {
        rlNormal3f( 0.0, -1.0, 0.0 );
        rlTexCoord2f( $tx, $ty ); rlVertex3f( 0,      0, 0 );
        rlTexCoord2f( $tw, $ty ); rlVertex3f( $width, 0, 0 );
        rlTexCoord2f( $tw, $th ); rlVertex3f( $width, 0, $height );
        rlTexCoord2f( $tx, $th ); rlVertex3f( 0,      0, $height );
    }
    rlEnd();
    rlPopMatrix();
    rlSetTexture(0);
}

sub draw_text_3d ( $font, $text, $position, $fontSize, $fontSpacing, $lineSpacing, $backface, $tint ) {
    my @chars = split //, $text;
    my $len   = scalar @chars;
    my ( $offY, $offX ) = ( 0.0, 0.0 );
    my $scale = $fontSize / $font->{baseSize};
    my $i     = 0;
    while ( $i < $len ) {
        my $cp   = ord( $chars[$i] );
        my $info = GetGlyphInfo( $font, $cp );
        my $rec  = GetGlyphAtlasRec( $font, $cp );
        if ( $cp == 10 ) {
            $offY += $fontSize + $lineSpacing;
            $offX = 0;
        }
        else {
            if ( $cp != 32 && $cp != 9 ) {
                draw_text_codepoint_3d(
                    $font, $cp,
                    v3( $position->{x} + $offX, $position->{y}, $position->{z} + $offY ),
                    $fontSize, $backface, $tint
                );
            }
            $offX += $info->{advanceX} == 0 ? $rec->{width} * $scale + $fontSpacing : $info->{advanceX} * $scale + $fontSpacing;
        }
        $i++;
    }
}

sub draw_text_wave_3d ( $font, $text, $position, $fontSize, $fontSpacing, $lineSpacing, $backface, $config, $time, $tint ) {
    my @chars = split //, $text;
    my $len   = scalar @chars;
    my ( $offY, $offX ) = ( 0.0, 0.0 );
    my $scale = $fontSize / $font->{baseSize};
    my $wave  = 0;
    my $i = 0;
    my $k = 0;
    while ( $i < $len ) {
        my $cp = ord( $chars[$i] );
        my $cb = 1;
        my $info = GetGlyphInfo( $font, $cp );
        my $rec  = GetGlyphAtlasRec( $font, $cp );
        if ( $cp == 10 ) {
            $offY += $fontSize + $lineSpacing;
            $offX = 0;
            $k = 0;
        }
        elsif ( $cp == 126 ) {
            if ( $i + 1 < $len && ord( $chars[ $i + 1 ] ) == 126 ) {
                $cb   = 2;
                $wave = !$wave;
            }
        }
        else {
            if ( $cp != 32 && $cp != 9 ) {
                my $pos = { %$position };
                if ($wave) {
                    $pos->{x} += sin( $time * $config->{waveSpeed}{x}  - $k * $config->{waveOffset}{x} ) * $config->{waveRange}{x};
                    $pos->{y} += sin( $time * $config->{waveSpeed}{y}  - $k * $config->{waveOffset}{y} ) * $config->{waveRange}{y};
                    $pos->{z} += sin( $time * $config->{waveSpeed}{z}  - $k * $config->{waveOffset}{z} ) * $config->{waveRange}{z};
                }
                draw_text_codepoint_3d(
                    $font, $cp,
                    v3( $pos->{x} + $offX, $pos->{y}, $pos->{z} + $offY ),
                    $fontSize, $backface, $tint
                );
            }
            $offX += $info->{advanceX} == 0 ? $rec->{width} * $scale + $fontSpacing : $info->{advanceX} * $scale + $fontSpacing;
        }
        $i += $cb;
        $k++;
    }
}

sub measure_text_wave_3d ( $font, $text, $fontSize, $fontSpacing, $lineSpacing ) {
    my @chars = split //, $text;
    my $len   = scalar @chars;
    my ( $tempLen, $lenCounter ) = ( 0, 0 );
    my ( $tempWidth, $textWidth ) = ( 0.0, 0.0 );
    my $scale      = $fontSize / $font->{baseSize};
    my $textHeight = $scale;
    for ( my $i = 0; $i < $len; $i++ ) {
        my $cp   = ord( $chars[$i] );
        my $info = GetGlyphInfo( $font, $cp );
        my $rec  = GetGlyphAtlasRec( $font, $cp );
        if ( $cp == 10 ) {
            $tempWidth = $textWidth if $tempWidth < $textWidth;
            $lenCounter = 0;
            $textWidth  = 0.0;
            $textHeight += $fontSize + $lineSpacing;
        }
        elsif ( $cp == 126 && $i + 1 < $len && ord( $chars[ $i + 1 ] ) == 126 ) {
            $i++;
        }
        else {
            $lenCounter++;
            if ( $info->{advanceX} != 0 ) { $textWidth += $info->{advanceX} * $scale }
            else                          { $textWidth += ( $rec->{width} + $info->{offsetX} ) * $scale }
        }
        $tempLen = $lenCounter if $tempLen < $lenCounter;
    }
    $tempWidth = $textWidth if $tempWidth < $textWidth;
    return v3( $tempWidth + ( $tempLen - 1 ) * $fontSpacing, 0.25, $textHeight );
}

my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags( FLAG_MSAA_4X_HINT | FLAG_VSYNC_HINT );
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - 3d drawing' );

my $spin       = 1;
my $multicolor = 0;
my $camera = {
    position   => v3( -10.0, 15.0, -10.0 ),
    target     => v3( 0.0, 0.0, 0.0 ),
    up         => v3( 0.0, 1.0, 0.0 ),
    fovy       => 45.0,
    projection => CAMERA_PERSPECTIVE,
};
my $camera_mode = CAMERA_ORBITAL;
my $cubePosition = v3( 0.0, 1.0, 0.0 );
my $cubeSize     = v3( 2.0, 2.0, 2.0 );
my $font         = GetFontDefault();
my $defaultFont  = $font;
my $fontSize     = 0.8;
my $fontSpacing  = 0.05;
my $lineSpacing  = -0.1;
my $text         = 'Hello ~~World~~ in 3D!';
my $tbox         = v3( 0, 0, 0 );
my $layers       = 1;
my $quads        = 0;
my $layerDistance = 0.01;
my $wcfg = {
    waveSpeed  => v3( 3.0, 3.0, 0.5 ),
    waveOffset => v3( 0.35, 0.35, 0.35 ),
    waveRange  => v3( 0.45, 0.45, 0.45 ),
};
my $time   = 0.0;
my $light  = MAROON();
my $dark   = RED();
my $shader = LoadShader( undef, sprintf( 'resources/shaders/glsl%d/alpha_discard.fs', GLSL_VERSION() ) );
my @multi = map { { r => 0, g => 0, b => 0, a => 0 } } 1 .. TEXT_MAX_LAYERS();
DisableCursor();
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    UpdateCamera( $camera, $camera_mode );
    if ( IsFileDropped() ) {
        my $droppedFiles = LoadDroppedFiles();
        my $path = $droppedFiles->{paths}[0];
        if ( defined $path && IsFileExtension( $path, '.ttf' ) ) {
            $font = LoadFontEx( $path, int($fontSize), undef, 0 );
        }
        elsif ( defined $path && IsFileExtension( $path, '.fnt' ) ) {
            $font     = LoadFont($path);
            $fontSize = $font->{baseSize};
        }
        UnloadDroppedFiles($droppedFiles);
    }
    $showLetterBoundry = !$showLetterBoundry if IsKeyPressed(KEY_F1);
    $showTextBoundry   = !$showTextBoundry   if IsKeyPressed(KEY_F2);
    if ( IsKeyPressed(KEY_F3) ) {
        $spin = !$spin;
        $camera = {
            position   => $spin ? v3( -10.0, 15.0, -10.0 ) : v3( 10.0, 10.0, -10.0 ),
            target     => v3( 0.0, 0.0, 0.0 ),
            up         => v3( 0.0, 1.0, 0.0 ),
            fovy       => 45.0,
            projection => CAMERA_PERSPECTIVE,
        };
        $camera_mode = $spin ? CAMERA_ORBITAL : CAMERA_FREE;
    }
    if ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) ) {
        my $ray = GetScreenToWorldRay( GetMousePosition(), $camera );
        my $collision = GetRayCollisionBox(
            $ray,
            {
                min => v3( $cubePosition->{x} - $cubeSize->{x} / 2, $cubePosition->{y} - $cubeSize->{y} / 2, $cubePosition->{z} - $cubeSize->{z} / 2 ),
                max => v3( $cubePosition->{x} + $cubeSize->{x} / 2, $cubePosition->{y} + $cubeSize->{y} / 2, $cubePosition->{z} + $cubeSize->{z} / 2 ),
            }
        );
        if ( $collision->{hit} ) {
            $light = random_color( 0.5, 0.78 );
            $dark  = random_color( 0.4, 0.58 );
        }
    }
    if    ( IsKeyPressed(KEY_HOME) )      { $layers-- if $layers > 1 }
    elsif ( IsKeyPressed(KEY_END) )       { $layers++ if $layers < TEXT_MAX_LAYERS() }
    if    ( IsKeyPressed(KEY_LEFT) )      { $fontSize -= 0.5 }
    elsif ( IsKeyPressed(KEY_RIGHT) )     { $fontSize += 0.5 }
    elsif ( IsKeyPressed(KEY_UP) )        { $fontSpacing -= 0.1 }
    elsif ( IsKeyPressed(KEY_DOWN) )      { $fontSpacing += 0.1 }
    elsif ( IsKeyPressed(KEY_PAGE_UP) )   { $lineSpacing -= 0.1 }
    elsif ( IsKeyPressed(KEY_PAGE_DOWN) ) { $lineSpacing += 0.1 }
    elsif ( IsKeyDown(KEY_INSERT) )       { $layerDistance -= 0.001 }
    elsif ( IsKeyDown(KEY_DELETE) )       { $layerDistance += 0.001 }
    elsif ( IsKeyPressed(KEY_TAB) ) {
        $multicolor = !$multicolor;
        if ($multicolor) {
            for my $i ( 0 .. TEXT_MAX_LAYERS() - 1 ) {
                $multi[$i]       = random_color( 0.5, 0.8 );
                $multi[$i]{a}    = GetRandomValue( 0, 255 );
            }
        }
    }
    my $ch = GetCharPressed();
    if ( IsKeyPressed(KEY_BACKSPACE) ) { chop $text if length $text }
    elsif ( IsKeyPressed(KEY_ENTER) )  { $text .= "\n" if length($text) < 63 }
    elsif ( $ch > 0 )                  { $text .= chr($ch) if length($text) < 63 }

    $tbox = measure_text_wave_3d( $font, $text, $fontSize, $fontSpacing, $lineSpacing );
    $quads = 0;
    $time += GetFrameTime();

    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    DrawCubeV( $cubePosition, $cubeSize, $dark );
    DrawCubeWires( $cubePosition, 2.1, 2.1, 2.1, $light );
    DrawGrid( 10, 2.0 );
    BeginShaderMode($shader);
    rlPushMatrix();
    rlRotatef( 90.0, 1.0, 0.0, 0.0 );
    rlRotatef( 90.0, 0.0, 0.0, -1.0 );
    for my $i ( 0 .. $layers - 1 ) {
        my $clr = $multicolor ? $multi[$i] : $light;
        draw_text_wave_3d(
            $font, $text,
            v3( -$tbox->{x} / 2, $layerDistance * $i, -4.5 ),
            $fontSize, $fontSpacing, $lineSpacing, 1, $wcfg, $time, $clr
        );
    }
    DrawCubeWiresV( v3( 0.0, 0.0, -4.5 + $tbox->{z} / 2 ), $tbox, $dark ) if $showTextBoundry;
    rlPopMatrix();

    my $slb = $showLetterBoundry;
    $showLetterBoundry = 0;
    rlPushMatrix();
    rlRotatef( 180.0, 0.0, 1.0, 0.0 );
    my $pos = { x => 0.0, y => 0.01, z => 2.0 };
    my @options = (
        [ sprintf( '< SIZE: %2.1f >', $fontSize ),    BLUE(),      0 ],
        [ sprintf( '< SPACING: %2.1f >', $fontSpacing ), BLUE(),   0 ],
        [ sprintf( '< LINE: %2.1f >', $lineSpacing ),  BLUE(),     0 ],
        [ sprintf( '< LBOX: %3s >', $slb ? 'ON' : 'OFF' ), RED(),  0 ],
        [ sprintf( '< TBOX: %3s >', $showTextBoundry ? 'ON' : 'OFF' ), RED(), 0 ],
        [ sprintf( '< LAYER DISTANCE: %.3f >', $layerDistance ), DARKPURPLE(), 0 ],
    );
    for my $entry (@options) {
        my ( $opt, $clr ) = @$entry;
        $quads += length($opt);
        my $m = MeasureTextEx( $defaultFont, $opt, 0.8, 0.1 );
        $pos->{x} = -$m->{x} / 2;
        draw_text_3d( $defaultFont, $opt, $pos, 0.8, 0.1, 0.0, 0, $clr );
        $pos->{z} += 0.5 + $m->{y};
    }
    rlPopMatrix();

    my @info = (
        [ 'All the text displayed here is in 3D',                    DARKBLUE(), 36 ],
        [ 'press [Left]/[Right] to change the font size',           DARKBLUE(), 44 ],
        [ 'press [Up]/[Down] to change the font spacing',           DARKBLUE(), 44 ],
        [ 'press [PgUp]/[PgDown] to change the line spacing',       DARKBLUE(), 48 ],
        [ 'press [F1] to toggle the letter boundary',               DARKBLUE(), 39 ],
        [ 'press [F2] to toggle the text boundary',                 DARKBLUE(), 37 ],
    );
    $pos = { x => 0.0, y => 0.01, z => 2.0 };
    for my $entry (@info) {
        my ( $opt, $clr, $q ) = @$entry;
        $quads += $q;
        my $m = MeasureTextEx( $defaultFont, $opt, $opt eq $info[0][0] ? 1.0 : 0.6, 0.05 );
        my $fs = $opt eq $info[0][0] ? 1.0 : 0.6;
        $pos->{x} = -$m->{x} / 2;
        draw_text_3d( $defaultFont, $opt, $pos, $fs, 0.05, 0.0, 0, $clr );
        $pos->{z} += ( $opt eq $info[0][0] ? 1.5 : 0.5 ) + $m->{y};
    }
    $showLetterBoundry = $slb;
    EndShaderMode();
    EndMode3D();

    DrawText( "Drag & drop a font file to change the font!\nType something, see what happens!\n\nPress [F3] to toggle the camera", 10, 35, 10, BLACK() );
    $quads += length($text) * 2 * $layers;
    my $stats = sprintf( '%2i layer(s) | %s camera | %4i quads (%4i verts)', $layers, $spin ? 'ORBITAL' : 'FREE', $quads, $quads * 4 );
    my $width = MeasureText( $stats, 10 );
    DrawText( $stats, $screenWidth - 20 - $width, 10, 10, DARKGREEN() );
    my @bottomLines = (
        [ '[Home]/[End] to add/remove 3D text layers',                25 ],
        [ '[Insert]/[Delete] to increase/decrease distance between layers', 40 ],
        [ 'click the [CUBE] for a random color',                      55 ],
        [ '[Tab] to toggle multicolor mode',                          70 ],
    );
    for my $entry (@bottomLines) {
        my ( $line, $y ) = @$entry;
        $width = MeasureText( $line, 10 );
        DrawText( $line, $screenWidth - 20 - $width, $y, 10, DARKGRAY() );
    }
    DrawFPS( 10, 10 );
    EndDrawing();
}
UnloadShader($shader);
CloseWindow();
