use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - monitor detector
# https://github.com/raysan5/raylib/blob/master/examples/core/core_monitor_detector.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - monitor detector' );
my $currentMonitorIndex = GetCurrentMonitor();
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $monitorCount   = GetMonitorCount();
    my $maxWidth       = 1;
    my $maxHeight      = 1;
    my $monitorOffsetX = 0;
    my @monitors;
    for my $i ( 0 .. $monitorCount - 1 ) {
        my $pos = GetMonitorPosition($i);
        my $m   = {
            position       => $pos,
            name           => GetMonitorName($i) // '',
            width          => GetMonitorWidth($i),
            height         => GetMonitorHeight($i),
            physicalWidth  => GetMonitorPhysicalWidth($i),
            physicalHeight => GetMonitorPhysicalHeight($i),
            refreshRate    => GetMonitorRefreshRate($i)
        };
        push @monitors, $m;
        $monitorOffsetX = -int( $m->{position}{x} ) if $m->{position}{x} < $monitorOffsetX;
        my $w = int( $m->{position}{x} + $m->{width} );
        my $h = int( $m->{position}{y} + $m->{height} );
        $maxWidth  = $w if $maxWidth < $w;
        $maxHeight = $h if $maxHeight < $h;
    }
    if ( IsKeyPressed(KEY_ENTER) && $monitorCount > 1 ) {
        $currentMonitorIndex++;
        $currentMonitorIndex = 0 if $currentMonitorIndex == $monitorCount;
        SetWindowMonitor($currentMonitorIndex);
    }
    else { $currentMonitorIndex = GetCurrentMonitor(); }
    my $monitorScale = 0.6;
    if   ( $maxHeight > ( $maxWidth + $monitorOffsetX ) ) { $monitorScale *= ( $screenHeight / $maxHeight ); }
    else                                                  { $monitorScale *= ( $screenWidth / ( $maxWidth + $monitorOffsetX ) ); }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Press [Enter] to move window to next monitor available', 20, 20, 20, DARKGRAY() );
    DrawRectangleLines( 20, 60, $screenWidth - 40, $screenHeight - 100, DARKGRAY() );

    for my $i ( 0 .. $#monitors ) {
        my $m   = $monitors[$i];
        my $rec = {
            x      => ( $m->{position}{x} + $monitorOffsetX ) * $monitorScale + 140,
            y      => $m->{position}{y} * $monitorScale + 80,
            width  => $m->{width} * $monitorScale,
            height => $m->{height} * $monitorScale
        };
        DrawText( "[$i] $m->{name}", int( $rec->{x} ) + 10, int( $rec->{y} ) + int( 100 * $monitorScale ), int( 120 * $monitorScale ) || 10, BLUE() );
        DrawText(
            sprintf(
                "Resolution: [%ipx x %ipx]\nRefreshRate: [%ihz]\nPhysical Size: [%imm x %imm]\nPosition: %3.0f x %3.0f",
                $m->{width}, $m->{height}, $m->{refreshRate}, $m->{physicalWidth}, $m->{physicalHeight},
                $m->{position}{x},
                $m->{position}{y}
            ),
            int( $rec->{x} ) + 10,
            int( $rec->{y} ) + int( 200 * $monitorScale ),
            int( 120 * $monitorScale ) || 10,
            DARKGRAY()
        );
        if ( $i == $currentMonitorIndex ) {
            DrawRectangleLinesEx( $rec, 5, RED() );
            my $wp   = GetWindowPosition();
            my $wpos = { x => ( $wp->{x} + $monitorOffsetX ) * $monitorScale + 140, y => $wp->{y} * $monitorScale + 80 };
            DrawRectangleV( $wpos, { x => $screenWidth * $monitorScale, y => $screenHeight * $monitorScale }, Fade( GREEN(), 0.5 ) );
        }
        else { DrawRectangleLinesEx( $rec, 5, GRAY() ); }
    }
    EndDrawing();
}
CloseWindow();
