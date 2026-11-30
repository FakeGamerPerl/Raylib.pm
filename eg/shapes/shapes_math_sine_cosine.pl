use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - math sine cosine
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_math_sine_cosine.c
# Adapted: raygui controls replaced with simple Perl/raylib controls (no raygui dependency).
# DrawSplineLinear not used (Pointer[Void] buffer crash in Affix binding); waves drawn as lines.
use constant DEG2RAD => 3.14159265358979323846 / 180.0;
sub clampf { my ( $v, $lo, $hi ) = @_; $v < $lo ? $lo : $v > $hi ? $hi : $v }

sub wrapf {
    my ( $v, $min, $max ) = @_;
    my $r = $max - $min;
    $v -= $r while $v >= $max;
    $v += $r while $v < $min;
    return $v;
}

sub gui_toggle {
    my ( $rec, $text, $active ) = @_;
    my $mouse = GetMousePosition();
    my $hover = CheckCollisionPointRec( $mouse, $rec );
    $$active = !$$active if $hover && IsMouseButtonPressed( MOUSE_BUTTON_LEFT() );
    my $bg     = $$active ? ColorAlpha( LIME(), 0.35 ) : ( $hover ? LIGHTGRAY() : RAYWHITE() );
    my $border = $$active ? DARKGREEN()                : GRAY();
    DrawRectangleRec( $rec, $bg );
    DrawRectangleLinesEx( $rec, 1, $border );
    my $fs = 10;
    my $tw = MeasureText( $text, $fs );
    DrawText( $text, int( $rec->{x} + ( $rec->{width} - $tw ) / 2 ), int( $rec->{y} + ( $rec->{height} - $fs ) / 2 ), $fs, DARKGRAY() );
}

sub gui_slider_bar {
    my ( $rec, $label, $valueText, $value, $min, $max ) = @_;
    my $mouse = GetMousePosition();
    my $hover = CheckCollisionPointRec( $mouse, $rec );
    if ( $hover && IsMouseButtonDown( MOUSE_BUTTON_LEFT() ) ) {
        my $t = ( $mouse->{x} - $rec->{x} ) / $rec->{width};
        $t      = clampf( $t, 0.0, 1.0 );
        $$value = $min + $t * ( $max - $min );
    }
    $$value = clampf( $$value, $min, $max );
    DrawRectangleRec( $rec, RAYWHITE() );
    my $t    = ( $max - $min ) != 0 ? ( $$value - $min ) / ( $max - $min ) : 0;
    my $fill = { x => $rec->{x}, y => $rec->{y}, width => $rec->{width} * $t, height => $rec->{height} };
    DrawRectangleRec( $fill, ColorAlpha( LIME(), 0.45 ) );
    DrawRectangleLinesEx( $rec, 1, GRAY() );
    DrawText( $label, int( $rec->{x} - 45 ), int( $rec->{y} + 5 ), 10, GRAY() );
    my $tw = MeasureText( $valueText, 10 );
    DrawText( $valueText, int( $rec->{x} + $rec->{width} - $tw - 4 ), int( $rec->{y} + 5 ), 10, LIME() );
}

sub gui_group_box {
    my ( $rec, $title ) = @_;
    DrawRectangleLinesEx( $rec, 1, GRAY() );
    my $tw = MeasureText( $title, 10 );
    DrawRectangleRec( { x => $rec->{x} + 8, y => $rec->{y} - 6, width => $tw + 6, height => 12 }, { r => 232, g => 232, b => 232, a => 255 } );
    DrawText( $title, int( $rec->{x} + 11 ), int( $rec->{y} - 5 ), 10, GRAY() );
}

sub draw_arc_lines {
    my ( $center, $radius, $startDeg, $endDeg, $segments, $color ) = @_;
    my $step = ( $endDeg - $startDeg ) / $segments;
    my $prev = { x => $center->{x} + cos( $startDeg * DEG2RAD ) * $radius, y => $center->{y} + sin( $startDeg * DEG2RAD ) * $radius };
    for my $i ( 1 .. $segments ) {
        my $a   = ( $startDeg + $step * $i ) * DEG2RAD;
        my $cur = { x => $center->{x} + cos($a) * $radius, y => $center->{y} + sin($a) * $radius };
        DrawLineEx( $prev, $cur, 1.0, $color );
        $prev = $cur;
    }
}
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_MSAA_4X_HINT);
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - math sine cosine' );
my $WAVE_POINTS = 36;
my $center      = { x => $screenWidth / 2.0 - 30.0, y => $screenHeight / 2.0 };
my $start       = { x => 20.0, y => $screenHeight - 120.0, width => 200.0, height => 100.0 };
my $radius      = 130.0;
my $angle       = 0.0;
my $pause       = 0;
my @sinePoints;
my @cosPoints;

for my $i ( 0 .. $WAVE_POINTS - 1 ) {
    my $t  = $i / ( $WAVE_POINTS - 1 );
    my $ca = $t * 360.0 * DEG2RAD;
    push @sinePoints, { x => $start->{x} + $t * $start->{width}, y => $start->{y} + $start->{height} / 2.0 - sin($ca) * ( $start->{height} / 2.0 ) };
    push @cosPoints,  { x => $start->{x} + $t * $start->{width}, y => $start->{y} + $start->{height} / 2.0 - cos($ca) * ( $start->{height} / 2.0 ) };
}
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $angleRad      = $angle * DEG2RAD;
    my $cosRad        = cos($angleRad);
    my $sinRad        = sin($angleRad);
    my $point         = { x => $center->{x} + $cosRad * $radius, y => $center->{y} - $sinRad * $radius };
    my $limitMin      = { x => $center->{x} - $radius, y => $center->{y} - $radius };
    my $limitMax      = { x => $center->{x} + $radius, y => $center->{y} + $radius };
    my $complementary = 90.0 - $angle;
    my $supplementary = 180.0 - $angle;
    my $explementary  = 360.0 - $angle;
    my $tangent
        = clampf( sin($angleRad) / ( abs( cos($angleRad) ) < 0.0001 ? ( cos($angleRad) < 0 ? -0.0001 : 0.0001 ) : cos($angleRad) ), -10.0, 10.0 );
    my $cotangent      = ( abs($tangent) > 0.001 ) ? clampf( 1.0 / $tangent, -$radius, $radius ) : 0.0;
    my $tangentPoint   = { x => $center->{x} + $radius, y => $center->{y} - $tangent * $radius };
    my $cotangentPoint = { x => $center->{x} + $cotangent * $radius, y => $center->{y} - $radius };
    $angle = wrapf( $angle + ( $pause ? 0.0 : 1.0 ), 0.0, 360.0 );
    BeginDrawing();
    ClearBackground( RAYWHITE() );

    # Cotangent (orange)
    DrawLineEx( { x => $center->{x}, y => $limitMin->{y} }, { x => $cotangentPoint->{x}, y => $limitMin->{y} }, 2.0, ORANGE() );
    DrawLineDashed( $center, $cotangentPoint, 10, 4, ORANGE() );

    # Side background
    DrawLine( 580, 0, 580, GetScreenHeight(), { r => 218, g => 218, b => 218, a => 255 } );
    DrawRectangle( 580, 0, GetScreenWidth(), GetScreenHeight(), { r => 232, g => 232, b => 232, a => 255 } );

    # Base circle and axes
    DrawCircleLinesV( $center, $radius, GRAY() );
    DrawLineEx( { x => $center->{x},   y => $limitMin->{y} }, { x => $center->{x},   y => $limitMax->{y} }, 1.0, GRAY() );
    DrawLineEx( { x => $limitMin->{x}, y => $center->{y} },   { x => $limitMax->{x}, y => $center->{y} },   1.0, GRAY() );

    # Wave graph axes
    DrawLineEx( { x => $start->{x}, y => $start->{y} }, { x => $start->{x}, y => $start->{y} + $start->{height} }, 2.0, GRAY() );
    DrawLineEx(
        { x => $start->{x} + $start->{width}, y => $start->{y} },
        { x => $start->{x} + $start->{width}, y => $start->{y} + $start->{height} },
        2.0, GRAY()
    );
    DrawLineEx(
        { x => $start->{x},                   y => $start->{y} + $start->{height} / 2 },
        { x => $start->{x} + $start->{width}, y => $start->{y} + $start->{height} / 2 },
        2.0, GRAY()
    );
    DrawText( '1',   int( $start->{x} - 8 ),                   int( $start->{y} ),                            6, GRAY() );
    DrawText( '0',   int( $start->{x} - 8 ),                   int( $start->{y} + $start->{height} / 2 - 6 ), 6, GRAY() );
    DrawText( '-1',  int( $start->{x} - 12 ),                  int( $start->{y} + $start->{height} - 8 ),     6, GRAY() );
    DrawText( '0',   int( $start->{x} - 2 ),                   int( $start->{y} + $start->{height} + 4 ),     6, GRAY() );
    DrawText( '360', int( $start->{x} + $start->{width} - 8 ), int( $start->{y} + $start->{height} + 4 ),     6, GRAY() );

    # Sine (red)
    DrawLineEx( { x => $center->{x}, y => $center->{y} }, { x => $center->{x}, y => $point->{y} }, 2.0, RED() );
    DrawLineDashed( { x => $point->{x}, y => $center->{y} }, { x => $point->{x}, y => $point->{y} }, 10, 4, RED() );
    DrawText( sprintf( 'Sine %.2f', $sinRad ), 640, 190, 6, RED() );
    DrawCircleV( { x => $start->{x} + ( $angle / 360.0 ) * $start->{width}, y => $start->{y} + ( ( -$sinRad + 1 ) * $start->{height} / 2.0 ) },
        4.0, RED() );
    for my $i ( 0 .. $#sinePoints - 1 ) { DrawLineEx( $sinePoints[$i], $sinePoints[ $i + 1 ], 1.0, RED() ); }

    # Cosine (blue)
    DrawLineEx( { x => $center->{x}, y => $center->{y} }, { x => $point->{x}, y => $center->{y} }, 2.0, BLUE() );
    DrawLineDashed( { x => $center->{x}, y => $point->{y} }, { x => $point->{x}, y => $point->{y} }, 10, 4, BLUE() );
    DrawText( sprintf( 'Cosine %.2f', $cosRad ), 640, 210, 6, BLUE() );
    DrawCircleV( { x => $start->{x} + ( $angle / 360.0 ) * $start->{width}, y => $start->{y} + ( ( -$cosRad + 1 ) * $start->{height} / 2.0 ) },
        4.0, BLUE() );
    for my $i ( 0 .. $#cosPoints - 1 ) { DrawLineEx( $cosPoints[$i], $cosPoints[ $i + 1 ], 1.0, BLUE() ); }

    # Tangent (purple)
    DrawLineEx( { x => $limitMax->{x}, y => $center->{y} }, { x => $limitMax->{x}, y => $tangentPoint->{y} }, 2.0, PURPLE() );
    DrawLineDashed( $center, $tangentPoint, 10, 4, PURPLE() );
    DrawText( sprintf( 'Tangent %.2f',   $tangent ),   640, 230, 6, PURPLE() );
    DrawText( sprintf( 'Cotangent %.2f', $cotangent ), 640, 250, 6, ORANGE() );

    # Angle arcs (manual lines: DrawCircleSectorLines was producing stray geometry)
    draw_arc_lines( $center, $radius * 0.6, -$angle, -90.0, 36, BEIGE() );
    DrawText( sprintf( 'Complementary  %.0f', $complementary ), 640, 150, 6, BEIGE() );
    draw_arc_lines( $center, $radius * 0.5, -$angle, -180.0, 36, DARKBLUE() );
    DrawText( sprintf( 'Supplementary  %.0f', $supplementary ), 640, 130, 6, DARKBLUE() );
    draw_arc_lines( $center, $radius * 0.4, -$angle, -360.0, 36, PINK() );
    DrawText( sprintf( 'Explementary  %.0f', $explementary ), 640, 170, 6, PINK() );
    draw_arc_lines( $center, $radius * 0.7, -$angle, 0.0, 36, LIME() );

    # Current angle radius and endpoint
    DrawLineEx( $center, $point, 2.0, BLACK() );
    DrawCircleV( $point, 4.0, BLACK() );

    # Right panel GUI controls (raygui-style replacements)
    gui_group_box( { x => 620, y => 110, width => 140, height => 170 }, 'Angle Values' );
    gui_toggle( { x => 640, y => 70, width => 120, height => 20 }, 'Pause', \$pause );
    gui_slider_bar( { x => 640, y => 40, width => 120, height => 20 }, 'Angle', sprintf( '%.0f', $angle ), \$angle, 0.0, 360.0 );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
