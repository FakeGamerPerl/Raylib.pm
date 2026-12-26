use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - pie chart
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_pie_chart.c
# GUI controls use the upstream raygui widgets. TextFormat() is sprintf().
use constant MAX_PIE_SLICES => 10;
use constant DEG2RAD        => 3.14159265358979323846 / 180.0;
use constant RAD2DEG        => 180.0 / 3.14159265358979323846;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - pie chart' );
my $sliceCount          = 7;
my $donutInnerRadius    = 25.0;
my @values              = ( 300.0, 100.0, 450.0, 350.0, 600.0, 380.0, 750.0, 0, 0, 0 );
my @labels              = map { sprintf( 'Slice %02d', $_ + 1 ) } 0 .. MAX_PIE_SLICES() - 1;
my @editingLabel        = (0) x MAX_PIE_SLICES();
my $showValues          = 1;
my $showPercentages     = 0;
my $showDonut           = 0;
my $scrollContentOffset = { x => 0, y => 0 };
my $view                = { x => 0, y => 0, width => 0, height => 0 };
my $panelWidth          = 270;
my $panelMargin         = 5;
my $panelPos            = { x => $screenWidth - $panelMargin - $panelWidth, y => $panelMargin };
my $panelRect           = { x => $panelPos->{x}, y => $panelPos->{y}, width => $panelWidth, height => $screenHeight - 2 * $panelMargin };
my $canvas              = { x => 0, y => 0, width => $panelPos->{x}, height => $screenHeight + 0.0 };
my $center              = { x => $canvas->{width} / 2.0, y => $canvas->{height} / 2.0 };
my $radius              = 205.0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $total = 0;
    $total += $values[$_] for 0 .. $sliceCount - 1;
    my $mouse   = GetMousePosition();
    my $hovered = -1;
    if ( CheckCollisionPointRec( $mouse, $canvas ) ) {
        my $dx   = $mouse->{x} - $center->{x};
        my $dy   = $mouse->{y} - $center->{y};
        my $dist = sqrt( $dx * $dx + $dy * $dy );
        if ( $dist <= $radius && ( !$showDonut || $dist >= $donutInnerRadius ) ) {
            my $ang = atan2( $dy, $dx ) * RAD2DEG;
            $ang += 360 if $ang < 0;
            my $cur = 0;
            for my $i ( 0 .. $sliceCount - 1 ) {
                my $sweep = $total > 0 ? ( $values[$i] / $total ) * 360.0 : 0;
                if ( $ang >= $cur && $ang < $cur + $sweep ) { $hovered = $i; last; }
                $cur += $sweep;
            }
        }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    my $startAngle = 0.0;
    for my $i ( 0 .. $sliceCount - 1 ) {
        my $sweep     = $total > 0 ? ( $values[$i] / $total ) * 360.0 : 0;
        my $mid       = $startAngle + $sweep / 2.0;
        my $color     = ColorFromHSV( $i / $sliceCount * 360.0, 0.75, 0.9 );
        my $curRadius = $i == $hovered ? $radius + 20 : $radius;
        if ($showDonut) { DrawRing( $center, $donutInnerRadius, $curRadius, $startAngle, $startAngle + $sweep, 120, $color ); }
        else            { DrawCircleSector( $center, $curRadius, $startAngle, $startAngle + $sweep, 120, $color ); }
        if ( $values[$i] > 0 ) {
            my $label = '';
            if    ( $showValues && $showPercentages ) { $label = sprintf( "%.1f (%.0f%%)", $values[$i], $values[$i] / $total * 100 ); }
            elsif ($showValues)      { $label = sprintf( "%.1f",   $values[$i] ); }
            elsif ($showPercentages) { $label = sprintf( "%.0f%%", $values[$i] / $total * 100 ); }
            my $textSize = MeasureTextEx( GetFontDefault(), $label, 20, 1 );
            my $lr       = $showDonut ? ( $donutInnerRadius + $radius ) / 2.0 : $radius * 0.7;
            my $lx       = $center->{x} + cos( $mid * DEG2RAD ) * $lr - $textSize->{x} / 2.0;
            my $ly       = $center->{y} + sin( $mid * DEG2RAD ) * $lr - $textSize->{y} / 2.0;
            DrawText( $label, int($lx), int($ly), 20, WHITE() );
        }
        $startAngle += $sweep;
    }
    DrawRectangleRec( $panelRect, Fade( LIGHTGRAY(), 0.5 ) );
    DrawRectangleLinesEx( $panelRect, 1.0, GRAY() );
    GuiSpinner( { x => $panelPos->{x} + 95, y => $panelPos->{y} + 12.0, width => 125, height => 25 }, 'Slices ', $sliceCount, 1, MAX_PIE_SLICES(),
        0 );
    GuiCheckBox( { x => $panelPos->{x} + 20, y => $panelPos->{y} + 12.0 + 40,  width => 20, height => 20 }, 'Show Values',      $showValues );
    GuiCheckBox( { x => $panelPos->{x} + 20, y => $panelPos->{y} + 12.0 + 70,  width => 20, height => 20 }, 'Show Percentages', $showPercentages );
    GuiCheckBox( { x => $panelPos->{x} + 20, y => $panelPos->{y} + 12.0 + 100, width => 20, height => 20 }, 'Make Donut',       $showDonut );
    if ( !$showDonut ) { GuiDisable(); }
    GuiSliderBar( { x => $panelPos->{x} + 80, y => $panelPos->{y} + 12.0 + 130, width => $panelRect->{width} - 100, height => 30 },
        'Inner Radius', undef, $donutInnerRadius, 5.0, $radius - 10.0 );
    GuiEnable();
    GuiLine( { x => $panelPos->{x} + 10, y => $panelPos->{y} + 12.0 + 170, width => $panelRect->{width} - 20, height => 1 }, undef );
    my $scrollPanelBounds = {
        x      => $panelPos->{x} + $panelMargin,
        y      => $panelPos->{y} + 12.0 + 190,
        width  => $panelRect->{width} - $panelMargin * 2,
        height => $panelRect->{y} + $panelRect->{height} - ( $panelPos->{y} + 12.0 + 190 ) - $panelMargin
    };
    my $contentHeight = $sliceCount * 35;
    GuiScrollPanel( $scrollPanelBounds, undef, { x => 0, y => 0, width => $panelRect->{width} - 25, height => $contentHeight },
        $scrollContentOffset, $view );
    my $contentX = $view->{x} + $scrollContentOffset->{x};
    my $contentY = $view->{y} + $scrollContentOffset->{y};
    BeginScissorMode( int( $view->{x} ), int( $view->{y} ), int( $view->{width} ), int( $view->{height} ) );

    for my $i ( 0 .. $sliceCount - 1 ) {
        my $rowY  = int( $contentY + 5 + $i * 35 );
        my $color = ColorFromHSV( $i / $sliceCount * 360.0, 0.75, 0.9 );
        DrawRectangle( int( $contentX + 15 ), $rowY + 5, 20, 20, $color );
        if ( GuiTextBox( { x => $contentX + 45, y => $rowY * 1.0, width => 75, height => 30 }, $labels[$i], 32, $editingLabel[$i] ) ) {
            $editingLabel[$i] = !$editingLabel[$i];
        }
        GuiSliderBar( { x => $contentX + 130, y => $rowY * 1.0, width => 110, height => 30 }, undef, undef, $values[$i], 0.0, 1000.0 );
    }
    EndScissorMode();
    EndDrawing();
}
CloseWindow();
