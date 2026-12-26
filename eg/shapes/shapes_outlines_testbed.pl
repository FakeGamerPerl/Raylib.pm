use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - outlines testbed
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_outlines_testbed.c
# GUI controls use the upstream raygui widgets; *LinesEx functions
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
GuiSetStyle( LABEL(), TEXT_COLOR_NORMAL(), ColorToInt( WHITE() ) );
SetTargetFPS(60);
my $disableMouseControl = 0;

until ( WindowShouldClose() ) {
    my $mousePosScreen = GetMousePosition();
    my $mouseWheel     = GetMouseWheelMove();
    if ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) && CheckCollisionPointRec( $mousePosScreen, $optionsBackground ) ) {
        $disableMouseControl = 1;
    }
    $disableMouseControl = 0 if IsMouseButtonReleased(MOUSE_BUTTON_LEFT);
    if ( !$disableMouseControl ) {
        if ( $mouseWheel != 0 ) {
            my $zp   = zoomPoint();
            my $prev = GetScreenToWorld2D( $zp, $camera );
            $camera->{zoom} *= exp2f( 0.3 * $mouseWheel );
            $camera->{zoom} = clampf( $camera->{zoom}, 0.1, 1000.0 );
            my $world = GetScreenToWorld2D( $zp, $camera );
            $camera->{target}{x} += $prev->{x} - $world->{x};
            $camera->{target}{y} += $prev->{y} - $world->{y};
        }
        if ( IsMouseButtonDown(MOUSE_BUTTON_LEFT) && $mousePosScreen->{x} < $optionsBackground->{x} ) {
            my $md = GetMouseDelta();
            $camera->{target}{x} -= $md->{x} / $camera->{zoom};
            $camera->{target}{y} -= $md->{y} / $camera->{zoom};
            my $mouseMaxX = int( $optionsBackground->{x} );
            my $mouseMaxY = $screenHeight;
            my $newX      = int( $mousePosScreen->{x} );
            my $newY      = int( $mousePosScreen->{y} );
            $newX = ( ( $newX % $mouseMaxX ) + $mouseMaxX ) % $mouseMaxX;
            $newY = ( ( $newY % $mouseMaxY ) + $mouseMaxY ) % $mouseMaxY;

            if ( $newX != int( $mousePosScreen->{x} ) || $newY != int( $mousePosScreen->{y} ) ) {
                SetMousePosition( $newX, $newY );
            }
        }
    }
    $camera->{target}{x} -= 10.0 / $camera->{zoom} if IsKeyDown(KEY_A);
    $camera->{target}{x} += 10.0 / $camera->{zoom} if IsKeyDown(KEY_D);
    $camera->{target}{y} -= 10.0 / $camera->{zoom} if IsKeyDown(KEY_W);
    $camera->{target}{y} += 10.0 / $camera->{zoom} if IsKeyDown(KEY_S);
    if ( IsKeyDown(KEY_UP) ) {
        my $zp   = zoomPoint();
        my $prev = GetScreenToWorld2D( $zp, $camera );
        $camera->{zoom} *= exp2f(0.1);
        $camera->{zoom} = clampf( $camera->{zoom}, 0.1, 1000.0 );
        my $world = GetScreenToWorld2D( $zp, $camera );
        $camera->{target}{x} += $prev->{x} - $world->{x};
        $camera->{target}{y} += $prev->{y} - $world->{y};
    }
    if ( IsKeyDown(KEY_DOWN) ) {
        my $zp   = zoomPoint();
        my $prev = GetScreenToWorld2D( $zp, $camera );
        $camera->{zoom} *= exp2f(-0.1);
        $camera->{zoom} = clampf( $camera->{zoom}, 0.1, 1000.0 );
        my $world = GetScreenToWorld2D( $zp, $camera );
        $camera->{target}{x} += $prev->{x} - $world->{x};
        $camera->{target}{y} += $prev->{y} - $world->{y};
    }
    if ( IsKeyPressed(KEY_Z) ) {
        my $zp   = zoomPoint();
        my $prev = GetScreenToWorld2D( $zp, $camera );
        $camera->{zoom} = 1.0;
        my $world = GetScreenToWorld2D( $zp, $camera );
        $camera->{target}{x} += $prev->{x} - $world->{x};
        $camera->{target}{y} += $prev->{y} - $world->{y};
    }
    $camera->{target} = { x => 0, y => 0 } if IsKeyPressed(KEY_C);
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
    my $boxWidth      = $shapeSize * 8 + 14 * 7 + 10 * 2;
    my $boxHeight     = $shapeSize + 10 * 2;
    my @groupLabels   = ( 'Draw*Lines()', 'Draw*LinesEx() with *world space* pixel thickness', 'Draw*LinesEx() with *screen space* pixel thickness' );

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
        GuiGroupBox( { x => $shapeOffset - 10, y => $posY - 10, width => $boxWidth, height => $boxHeight }, $groupLabels[$row] );
    }
    EndMode2D();
    DrawRectangleRec( $optionsBackground,                                                                             Fade( DARKGRAY(), 0.75 ) );
    DrawRectangleRec( { x => $optionsBackground->{x}, y => 360, width => $optionsBackground->{width}, height => 90 }, Fade( BLACK(),    0.4 ) );
    DrawLineEx( { x => $optionsBackground->{x}, y => 360 }, { x => $optionsBackground->{x} + $optionsBackground->{width}, y => 360 }, 1.0, BLACK() );
    DrawText( 'Move with the mouse or WASD keys',        int( $optionsBackground->{x} ) + 10, 370, 10, ORANGE() );
    DrawText( 'Zoom with the mouse or UP and DOWN keys', int( $optionsBackground->{x} ) + 10, 390, 10, ORANGE() );
    DrawText( 'Press C to reset position',               int( $optionsBackground->{x} ) + 10, 410, 10, ORANGE() );
    DrawText( 'Press Z to reset zoom',                   int( $optionsBackground->{x} ) + 10, 430, 10, ORANGE() );
    DrawLineEx(
        { x => $optionsBackground->{x}, y => $optionsBackground->{y} },
        { x => $optionsBackground->{x}, y => $optionsBackground->{y} + $optionsBackground->{height} },
        1.0, BLACK()
    );
    GuiSliderBar( { x => 605, y => 10, width => 150, height => 25 }, 'Line Opacity', sprintf( '%d',   int($lineOpacity) ), $lineOpacity, 0,    255 );
    GuiSliderBar( { x => 605, y => 45, width => 150, height => 25 }, 'Thickness',    sprintf( '%.2f', $lineThickness ), $lineThickness, -20.0, 40.0 );
    GuiSliderBar(
        { x => 605, y => 80, width => 150, height => 25 },
        'Rect Roundness',
        sprintf( '%.2f', $rectangleRoundness ),
        $rectangleRoundness, -1.0, 2.0
    );
    GuiSliderBar(
        { x => 605, y => 115, width => 150, height => 25 },
        'Rect Segments',
        sprintf( '%d', int($rectangleSegments) ),
        $rectangleSegments, -1, 100
    );
    GuiSliderBar(
        { x => 605, y => 150, width => 150, height => 25 },
        'Ellipse Radius Y',
        sprintf( '%.2f', $ellipseRadiusY ),
        $ellipseRadiusY, 0.0, 1.25
    );
    GuiSliderBar(
        { x => 605, y => 185, width => 150, height => 25 },
        'Start Angle',     sprintf( '%.2f', $circleStartAngle ),
        $circleStartAngle, -360.0, 360.0
    );
    GuiSliderBar(
        { x => 605, y => 220, width => 150, height => 25 },
        'End Angle',     sprintf( '%.2f', $circleEndAngle ),
        $circleEndAngle, -360.0, 360.0
    );
    GuiSliderBar(
        { x => 605, y => 255, width => 150, height => 25 },
        'Circle Segments',
        sprintf( '%d', int($circleSegments) ),
        $circleSegments, -1, 100
    );
    GuiSliderBar(
        { x => 605, y => 290, width => 150, height => 25 },
        'Ring Radius', sprintf( '%.2f', $ringInnerRadiusScale ),
        $ringInnerRadiusScale, -1.0, 2.0
    );
    GuiSliderBar( { x => 605, y => 325, width => 150, height => 25 }, 'Poly Sides', sprintf( '%d', int($polygonSides) ), $polygonSides, -1, 100 );
    EndDrawing();
}
CloseWindow();
