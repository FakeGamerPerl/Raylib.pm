use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - outlines testbed
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_outlines_testbed.c
# Adapted: raygui controls replaced with keyboard controls; *LinesEx functions
# not in raylib 6.0 are emulated or substituted where possible.
sub clampf { my ( $v, $lo, $hi ) = @_; $v < $lo ? $lo : $v > $hi ? $hi : $v }
sub exp2f  { 2**$_[0] }
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - outlines testbed' );
my $camera               = { offset => { x => 0, y => 0 }, target => { x => 0, y => 0 }, rotation => 0.0, zoom => 1.0 };
my $lineOpacity          = 130;
my $lineThickness        = 4.0;
my $rectangleRoundness   = 0.4;
my $rectangleSegments    = 9;
my $ellipseRadiusY       = 0.5;
my $circleStartAngle     = 20.0;
my $circleEndAngle       = 270.0;
my $circleSegments       = 36;
my $ringInnerRadiusScale = 0.3;
my $polygonSides         = 6;
my $optionsBackground    = { x => 510, y => 0, width => 290, height => 450 };
sub zoomPoint { { x => ( $screenWidth - $optionsBackground->{width} ) / 2.0, y => $screenHeight / 2.0 } }
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $mouseWheel = GetMouseWheelMove();
    if ( $mouseWheel != 0 ) {
        my $zp   = zoomPoint();
        my $prev = GetScreenToWorld2D( $zp, $camera );
        $camera->{zoom} *= exp2f( 0.3 * $mouseWheel );
        $camera->{zoom} = clampf( $camera->{zoom}, 0.1, 1000.0 );
        my $world = GetScreenToWorld2D( $zp, $camera );
        $camera->{target}{x} += $prev->{x} - $world->{x};
        $camera->{target}{y} += $prev->{y} - $world->{y};
    }
    if ( IsMouseButtonDown(MOUSE_BUTTON_LEFT) && GetMousePosition()->{x} < $optionsBackground->{x} ) {
        my $md = GetMouseDelta();
        $camera->{target}{x} -= $md->{x} / $camera->{zoom};
        $camera->{target}{y} -= $md->{y} / $camera->{zoom};
    }
    $camera->{target}{x} -= 10.0 / $camera->{zoom} if IsKeyDown(KEY_A);
    $camera->{target}{x} += 10.0 / $camera->{zoom} if IsKeyDown(KEY_D);
    $camera->{target}{y} -= 10.0 / $camera->{zoom} if IsKeyDown(KEY_W);
    $camera->{target}{y} += 10.0 / $camera->{zoom} if IsKeyDown(KEY_S);
    if ( IsKeyDown(KEY_UP) || IsKeyDown(KEY_DOWN) ) {
        my $dir  = IsKeyDown(KEY_UP) ? 1 : -1;
        my $zp   = zoomPoint();
        my $prev = GetScreenToWorld2D( $zp, $camera );
        $camera->{zoom} *= exp2f( 0.1 * $dir );
        $camera->{zoom} = clampf( $camera->{zoom}, 0.1, 1000.0 );
        my $world = GetScreenToWorld2D( $zp, $camera );
        $camera->{target}{x} += $prev->{x} - $world->{x};
        $camera->{target}{y} += $prev->{y} - $world->{y};
    }
    $camera->{target} = { x => 0, y => 0 } if IsKeyPressed(KEY_C);
    if ( IsKeyPressed(KEY_Z) ) {
        my $zp   = zoomPoint();
        my $prev = GetScreenToWorld2D( $zp, $camera );
        $camera->{zoom} = 1.0;
        my $world = GetScreenToWorld2D( $zp, $camera );
        $camera->{target}{x} += $prev->{x} - $world->{x};
        $camera->{target}{y} += $prev->{y} - $world->{y};
    }

    # simple param adjustments
    $lineThickness += 0.5 if IsKeyPressed(KEY_T);
    $lineThickness -= 0.5 if IsKeyPressed(KEY_G);
    $polygonSides++ if IsKeyPressed(KEY_P) && $polygonSides < 12;
    $polygonSides-- if IsKeyPressed(KEY_O) && $polygonSides > 3;
    BeginDrawing();
    ClearBackground( { r => 50, g => 50, b => 55, a => 255 } );
    my $colorOutline = { r => 255, g => 203, b => 0, a => int($lineOpacity) };
    BeginMode2D($camera);
    my $shapeOffset   = 28.0;
    my $shapePaddingX = 60.0;
    my $shapePaddingY = 80.0;
    my $shapeSize     = 46.0;
    my $radiusX       = $shapeSize / 2.0;
    my $radiusY       = $radiusX * $ellipseRadiusY;
    my $ringOuter     = $shapeSize / 2.0;
    my $ringInner     = $ringOuter * $ringInnerRadiusScale;

    for my $row ( 0 .. 2 ) {
        my $posY = $shapeOffset + $shapePaddingY * $row;
        my $th   = $row == 2 ? $lineThickness / $camera->{zoom} : $lineThickness;

        # Rectangle
        my $posX = $shapeOffset;
        DrawRectangleRec( { x => $posX, y => $posY, width => $shapeSize, height => $shapeSize }, DARKBLUE() );
        if ( $row == 0 ) { DrawRectangleLines( int($posX), int($posY), int($shapeSize), int($shapeSize), $colorOutline ); }
        else             { DrawRectangleLinesEx( { x => $posX, y => $posY, width => $shapeSize, height => $shapeSize }, $th, $colorOutline ); }

        # Rounded rect
        $posX += $shapePaddingX;
        DrawRectangleRounded( { x => $posX, y => $posY, width => $shapeSize, height => $shapeSize },
            $rectangleRoundness, int($rectangleSegments), DARKBLUE() );
        if ( $row == 0 ) {
            DrawRectangleRoundedLines( { x => $posX, y => $posY, width => $shapeSize, height => $shapeSize },
                $rectangleRoundness, int($rectangleSegments), $colorOutline );
        }
        else {
            DrawRectangleRoundedLinesEx( { x => $posX, y => $posY, width => $shapeSize, height => $shapeSize },
                $rectangleRoundness, int($rectangleSegments), $th, $colorOutline );
        }

        # Circle
        $posX += $shapePaddingX;
        my $cc = { x => $posX + $shapeSize / 2, y => $posY + $shapeSize / 2 };
        DrawCircleV( $cc, $radiusX, DARKBLUE() );
        if ( $row == 0 ) { DrawCircleLinesV( $cc, $radiusX, $colorOutline ); }
        else             { DrawRing( $cc, $radiusX - $th / 2, $radiusX + $th / 2, 0, 360, 64, $colorOutline ); }

        # Ellipse
        $posX += $shapePaddingX;
        $cc = { x => $posX + $shapeSize / 2, y => $posY + $shapeSize / 2 };
        DrawEllipse( int( $cc->{x} ), int( $cc->{y} ), $radiusX, $radiusY, DARKBLUE() );
        DrawEllipseLines( int( $cc->{x} ), int( $cc->{y} ), $radiusX, $radiusY, $colorOutline );

        # Circle sector
        $posX += $shapePaddingX;
        $cc = { x => $posX + $shapeSize / 2, y => $posY + $shapeSize / 2 };
        DrawCircleSector( $cc, $radiusX, $circleStartAngle, $circleEndAngle, int($circleSegments), DARKBLUE() );
        DrawCircleSectorLines( $cc, $radiusX, $circleStartAngle, $circleEndAngle, int($circleSegments), $colorOutline );

        # Ring
        $posX += $shapePaddingX;
        $cc = { x => $posX + $shapeSize / 2, y => $posY + $shapeSize / 2 };
        DrawRing( $cc, $ringInner, $ringOuter, $circleStartAngle, $circleEndAngle, int($circleSegments), DARKBLUE() );
        DrawRingLines( $cc, $ringInner, $ringOuter, $circleStartAngle, $circleEndAngle, int($circleSegments), $colorOutline );

        # Triangle
        $posX += $shapePaddingX;
        my ( $v1, $v2, $v3 ) = (
            { x => $posX,                    y => $posY + $shapeSize * 0.8 },
            { x => $posX + $shapeSize * 0.6, y => $posY + $shapeSize },
            { x => $posX + $shapeSize,       y => $posY }
        );
        DrawTriangle( $v1, $v2, $v3, DARKBLUE() );
        DrawTriangleLines( $v1, $v2, $v3, $colorOutline );

        # Polygon
        $posX += $shapePaddingX;
        $cc = { x => $posX + $shapeSize / 2, y => $posY + $shapeSize / 2 };
        DrawPoly( $cc, int($polygonSides), $radiusX, 0.0, DARKBLUE() );
        DrawPolyLines( $cc, int($polygonSides), $radiusX, 0.0, $colorOutline );
    }
    EndMode2D();
    DrawRectangleRec( $optionsBackground, Fade( DARKGRAY(), 0.75 ) );
    DrawText( 'Outlines testbed (adapted)',                   520, 10,  10, WHITE() );
    DrawText( 'Mouse drag/WASD move, wheel zoom',             520, 30,  10, ORANGE() );
    DrawText( 'C reset pos, Z reset zoom',                    520, 50,  10, ORANGE() );
    DrawText( 'T/G thickness, O/P poly sides',                520, 70,  10, ORANGE() );
    DrawText( sprintf( 'thickness: %.1f', $lineThickness ),   520, 100, 10, WHITE() );
    DrawText( sprintf( 'polySides: %d', int($polygonSides) ), 520, 120, 10, WHITE() );
    DrawText( 'Row1: Lines, Row2: LinesEx',                   520, 150, 10, LIGHTGRAY() );
    DrawText( 'Row3: screen-space thickness',                 520, 170, 10, LIGHTGRAY() );
    DrawText( '(some *LinesEx missing in 6.0;',               520, 190, 10, GRAY() );
    DrawText( ' emulated/substituted)',                       520, 205, 10, GRAY() );
    EndDrawing();
}
CloseWindow();
