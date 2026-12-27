use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - strings management
# https://github.com/raysan5/raylib/blob/master/examples/text/text_strings_management.c
use constant MAX_TEXT_PARTICLES => 100;
use constant FONT_SIZE          => 30;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - strings management' );

sub random_color {
    return { r => GetRandomValue( 0, 255 ), g => GetRandomValue( 0, 255 ), b => GetRandomValue( 0, 255 ), a => 255 };
}

sub create_text_particle ( $text, $x, $y, $color ) {
    my $pad = 5.0;
    return {
        text        => $text,
        rect        => { x => $x,                          y => $y, width => 0, height => 0 },
        vel         => { x => GetRandomValue( -200, 200 ), y => GetRandomValue( -200, 200 ) },
        ppos        => { x => 0.0,                         y => 0.0 },
        padding     => $pad,
        borderWidth => 5.0,
        friction    => 0.99,
        elasticity  => 0.9,
        color       => $color,
        grabbed     => 0
    };
}

sub finalize_text_particle ($tp) {
    $tp->{rect}{width}  = MeasureText( $tp->{text}, FONT_SIZE() ) + $tp->{padding} * 2;
    $tp->{rect}{height} = FONT_SIZE() + $tp->{padding} * 2;
    return $tp;
}

sub prepare_first_text_particle ($text) {
    my $tp = create_text_particle( $text, $screenWidth / 2.0, $screenHeight / 2.0, RAYWHITE() );
    return [ finalize_text_particle($tp) ];
}

sub realocate_text_particles ( $particles, $pos ) {
    splice @$particles, $pos, 1;
}

sub slice_text_particle ( $tp, $particlePos, $sliceLength, $particles ) {
    my $len = length $tp->{text};
    return unless $len > 1 && @$particles + $len < MAX_TEXT_PARTICLES();
    for ( my $i = 0; $i < $len; $i += $sliceLength ) {
        my $text = $sliceLength == 1 ? substr( $tp->{text}, $i, 1 ) : TextSubtext( $tp->{text}, $i, $sliceLength );
        push @$particles,
            finalize_text_particle( create_text_particle( $text, $tp->{rect}{x} + $i * $tp->{rect}{width} / $len, $tp->{rect}{y}, random_color() ) );
    }
    realocate_text_particles( $particles, $particlePos );
}

sub slice_text_particle_by_char ( $tp, $charToSlice, $particles ) {
    my @tokens = split /\Q$charToSlice\E/, $tp->{text}, -1;
    return unless @tokens > 1;
    my $len = length $tp->{text};
    for my $i ( 0 .. $len - 1 ) {
        if ( substr( $tp->{text}, $i, 1 ) eq $charToSlice ) {
            push @$particles, finalize_text_particle( create_text_particle( $charToSlice, $tp->{rect}{x}, $tp->{rect}{y}, random_color() ) );
        }
    }
    for my $i ( 0 .. $#tokens ) {
        my $tlen = length $tokens[$i];
        push @$particles,
            finalize_text_particle(
            create_text_particle( $tokens[$i], $tp->{rect}{x} + $i * $tp->{rect}{width} / $tlen, $tp->{rect}{y}, random_color() ) );
    }
    realocate_text_particles( $particles, 0 );
}

sub shatter_text_particle ( $tp, $particlePos, $particles ) {
    slice_text_particle( $tp, $particlePos, 1, $particles );
}

sub glue_text_particles ( $grabbed, $target, $particles ) {
    my ( $p1, $p2 ) = ( -1, -1 );
    for my $i ( 0 .. $#$particles ) {
        $p1 = $i if $particles->[$i] == $grabbed;
        $p2 = $i if $particles->[$i] == $target;
    }
    return if $p1 < 0 || $p2 < 0;
    my $tp
        = finalize_text_particle( create_text_particle( $grabbed->{text} . $target->{text}, $grabbed->{rect}{x}, $grabbed->{rect}{y}, RAYWHITE() ) );
    $tp->{grabbed} = 1;
    push @$particles, $tp;
    $grabbed->{grabbed} = 0;
    if ( $p1 < $p2 ) {
        realocate_text_particles( $particles, $p2 );
        realocate_text_particles( $particles, $p1 );
    }
    else {
        realocate_text_particles( $particles, $p1 );
        realocate_text_particles( $particles, $p2 );
    }
}
my $particles    = prepare_first_text_particle('raylib => fun videogames programming!');
my $grabbedIndex = -1;
my $pressOffset  = { x => 0.0, y => 0.0 };
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $delta    = GetFrameTime();
    my $mousePos = GetMousePosition();
    if ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) ) {
        for ( my $i = $#$particles; $i >= 0; $i-- ) {
            my $tp = $particles->[$i];
            $pressOffset->{x} = $mousePos->{x} - $tp->{rect}{x};
            $pressOffset->{y} = $mousePos->{y} - $tp->{rect}{y};
            if ( CheckCollisionPointRec( $mousePos, $tp->{rect} ) ) {
                $tp->{grabbed} = 1;
                $grabbedIndex = $i;
                last;
            }
        }
    }
    if ( IsMouseButtonReleased(MOUSE_BUTTON_LEFT) ) {
        if ( $grabbedIndex >= 0 ) {
            $particles->[$grabbedIndex]{grabbed} = 0;
            $grabbedIndex = -1;
        }
    }
    if ( IsMouseButtonPressed(MOUSE_BUTTON_RIGHT) ) {
        for ( my $i = $#$particles; $i >= 0; $i-- ) {
            my $tp = $particles->[$i];
            if ( CheckCollisionPointRec( $mousePos, $tp->{rect} ) ) {
                if ( IsKeyDown(KEY_LEFT_SHIFT) ) { shatter_text_particle( $tp, $i, $particles ) }
                else                             { slice_text_particle( $tp, $i, int( length( $tp->{text} ) / 2 ), $particles ) }
                last;
            }
        }
    }
    if ( IsMouseButtonPressed(MOUSE_BUTTON_MIDDLE) ) {
        for my $tp (@$particles) {
            $tp->{vel} = { x => GetRandomValue( -2000, 2000 ), y => GetRandomValue( -2000, 2000 ) } unless $tp->{grabbed};
        }
    }
    $particles    = prepare_first_text_particle('raylib => fun videogames programming!')                if IsKeyPressed(KEY_ONE);
    $particles    = prepare_first_text_particle( TextToUpper('raylib => fun videogames programming!') ) if IsKeyPressed(KEY_TWO);
    $particles    = prepare_first_text_particle( TextToLower('raylib => fun videogames programming!') ) if IsKeyPressed(KEY_THREE);
    $particles    = prepare_first_text_particle( TextToPascal('raylib_fun_videogames_programming') )    if IsKeyPressed(KEY_FOUR);
    $particles    = prepare_first_text_particle( TextToSnake('RaylibFunVideogamesProgramming') )        if IsKeyPressed(KEY_FIVE);
    $particles    = prepare_first_text_particle( TextToCamel('raylib_fun_videogames_programming') )     if IsKeyPressed(KEY_SIX);
    $grabbedIndex = -1 if $grabbedIndex < 0 || $grabbedIndex > $#$particles;
    my $ch = GetCharPressed();

    if ( $ch >= ord('A') && $ch <= ord('z') && @$particles == 1 ) {
        slice_text_particle_by_char( $particles->[0], chr($ch), $particles );
    }
    for my $i ( 0 .. $#$particles ) {
        my $tp = $particles->[$i];
        if ( !$tp->{grabbed} ) {
            $tp->{rect}{x} += $tp->{vel}{x} * $delta;
            $tp->{rect}{y} += $tp->{vel}{y} * $delta;
            if ( ( $tp->{rect}{x} + $tp->{rect}{width} ) >= $screenWidth ) {
                $tp->{rect}{x} = $screenWidth - $tp->{rect}{width};
                $tp->{vel}{x}  = -$tp->{vel}{x} * $tp->{elasticity};
            }
            elsif ( $tp->{rect}{x} <= 0 ) {
                $tp->{rect}{x} = 0.0;
                $tp->{vel}{x}  = -$tp->{vel}{x} * $tp->{elasticity};
            }
            if ( ( $tp->{rect}{y} + $tp->{rect}{height} ) >= $screenHeight ) {
                $tp->{rect}{y} = $screenHeight - $tp->{rect}{height};
                $tp->{vel}{y}  = -$tp->{vel}{y} * $tp->{elasticity};
            }
            elsif ( $tp->{rect}{y} <= 0 ) {
                $tp->{rect}{y} = 0.0;
                $tp->{vel}{y}  = -$tp->{vel}{y} * $tp->{elasticity};
            }
            $tp->{vel}{x} *= $tp->{friction};
            $tp->{vel}{y} *= $tp->{friction};
        }
        else {
            $tp->{rect}{x} = $mousePos->{x} - $pressOffset->{x};
            $tp->{rect}{y} = $mousePos->{y} - $pressOffset->{y};
            $tp->{vel}{x}  = ( $tp->{rect}{x} - $tp->{ppos}{x} ) / $delta;
            $tp->{vel}{y}  = ( $tp->{rect}{y} - $tp->{ppos}{y} ) / $delta;
            $tp->{ppos}{x} = $tp->{rect}{x};
            $tp->{ppos}{y} = $tp->{rect}{y};
            if ( IsKeyDown(KEY_LEFT_CONTROL) ) {
                for my $j ( 0 .. $#$particles ) {
                    next if $particles->[$j] == $tp || !$tp->{grabbed};
                    if ( CheckCollisionRecs( $tp->{rect}, $particles->[$j]{rect} ) ) {
                        glue_text_particles( $tp, $particles->[$j], $particles );
                        $grabbedIndex = $#$particles;
                    }
                }
            }
        }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    for my $tp (@$particles) {
        DrawRectangleRec(
            {   x      => $tp->{rect}{x} - $tp->{borderWidth},
                y      => $tp->{rect}{y} - $tp->{borderWidth},
                width  => $tp->{rect}{width} + $tp->{borderWidth} * 2,
                height => $tp->{rect}{height} + $tp->{borderWidth} * 2
            },
            BLACK()
        );
        DrawRectangleRec( $tp->{rect}, $tp->{color} );
        DrawText( $tp->{text}, int( $tp->{rect}{x} + $tp->{padding} ), int( $tp->{rect}{y} + $tp->{padding} ), FONT_SIZE(), BLACK() );
    }
    DrawText( 'grab a text particle by pressing with the mouse and throw it by releasing',                      10, 10,  10, DARKGRAY() );
    DrawText( 'slice a text particle by pressing it with the mouse right button',                               10, 30,  10, DARKGRAY() );
    DrawText( 'shatter a text particle keeping left shift pressed and pressing it with the mouse right button', 10, 50,  10, DARKGRAY() );
    DrawText( 'glue text particles by grabbing than and keeping left control pressed',                          10, 70,  10, DARKGRAY() );
    DrawText( '1 to 6 to reset',                                                                                10, 90,  10, DARKGRAY() );
    DrawText( 'when you have only one text particle, you can slice it by pressing a char',                      10, 110, 10, DARKGRAY() );
    DrawText( sprintf( 'TEXT PARTICLE COUNT: %d', scalar @$particles ),                                         10, $screenHeight - 30, 20, BLACK() );
    EndDrawing();
}
CloseWindow();
