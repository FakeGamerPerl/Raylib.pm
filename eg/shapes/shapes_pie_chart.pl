use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - pie chart
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_pie_chart.c
# Adapted: raygui controls replaced with keyboard controls.
use constant MAX_PIE_SLICES => 10;
use constant DEG2RAD        => 3.14159265358979323846 / 180.0;
use constant RAD2DEG        => 180.0 / 3.14159265358979323846;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - pie chart' );
my $sliceCount       = 7;
my $donutInnerRadius = 25.0;
my @values           = ( 300.0, 100.0, 450.0, 350.0, 600.0, 380.0, 750.0, 0, 0, 0 );
my @labels           = map { sprintf( "Slice %02d", $_ + 1 ) } 0 .. MAX_PIE_SLICES - 1;
my $showValues       = 1;
my $showPercentages  = 0;
my $showDonut        = 0;
my $panelWidth       = 270;
my $panelMargin      = 5;
my $canvas           = { x => 0, y => 0, width => $screenWidth - $panelMargin - $panelWidth, height => $screenHeight + 0.0 };
my $center           = { x => $canvas->{width} / 2.0, y => $canvas->{height} / 2.0 };
my $radius           = 205.0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $sliceCount++ if IsKeyPressed(KEY_RIGHT) && $sliceCount < MAX_PIE_SLICES;
    $sliceCount-- if IsKeyPressed(KEY_LEFT)  && $sliceCount > 1;
    $showValues      = !$showValues      if IsKeyPressed(KEY_V);
    $showPercentages = !$showPercentages if IsKeyPressed(KEY_P);
    $showDonut       = !$showDonut       if IsKeyPressed(KEY_D);
    $donutInnerRadius += 5 if IsKeyDown(KEY_UP);
    $donutInnerRadius -= 5 if IsKeyDown(KEY_DOWN);
    $donutInnerRadius = 5            if $donutInnerRadius < 5;
    $donutInnerRadius = $radius - 10 if $donutInnerRadius > $radius - 10;
    my $total = 0;
    $total += $values[$_] for 0 .. $sliceCount - 1;
    my $mouse   = GetMousePosition();
    my $hovered = -1;

    if ( $mouse->{x} < $canvas->{width} ) {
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
            my $lr = $showDonut ? ( $donutInnerRadius + $radius ) / 2.0 : $radius * 0.7;
            my $lx = $center->{x} + cos( $mid * DEG2RAD ) * $lr - MeasureText( $label, 20 ) / 2;
            my $ly = $center->{y} + sin( $mid * DEG2RAD ) * $lr - 10;
            DrawText( $label, int($lx), int($ly), 20, WHITE() );
        }
        $startAngle += $sweep;
    }
    my $px = $screenWidth - $panelMargin - $panelWidth;
    DrawRectangle( $px, $panelMargin, $panelWidth, $screenHeight - 2 * $panelMargin, Fade( LIGHTGRAY(), 0.5 ) );
    DrawRectangleLines( $px, $panelMargin, $panelWidth, $screenHeight - 2 * $panelMargin, GRAY() );
    DrawText( "Controls:",                                                 $px + 10, 20,  20, DARKGRAY() );
    DrawText( sprintf( "LEFT/RIGHT Slices: %d", $sliceCount ),             $px + 10, 50,  10, BLACK() );
    DrawText( sprintf( "V Values: %s", $showValues ? 'ON' : 'OFF' ),       $px + 10, 70,  10, BLACK() );
    DrawText( sprintf( "P Percent: %s", $showPercentages ? 'ON' : 'OFF' ), $px + 10, 90,  10, BLACK() );
    DrawText( sprintf( "D Donut: %s", $showDonut ? 'ON' : 'OFF' ),         $px + 10, 110, 10, BLACK() );
    DrawText( sprintf( "UP/DOWN Inner: %.0f", $donutInnerRadius ),         $px + 10, 130, 10, BLACK() );
    EndDrawing();
}
CloseWindow();
