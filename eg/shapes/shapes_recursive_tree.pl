use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - recursive tree
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_recursive_tree.c
# GUI controls use the upstream raygui widgets.
use constant DEG2RAD => 3.14159265358979323846 / 180.0;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - recursive tree' );
my $start       = { x => ( $screenWidth / 2.0 ) - 125.0, y => $screenHeight + 0.0 };
my $angle       = 40.0;
my $thick       = 1.0;
my $treeDepth   = 10.0;
my $branchDecay = 0.66;
my $length      = 120.0;
my $bezier      = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $theta       = $angle * DEG2RAD;
    my $maxBranches = int( 2**int($treeDepth) );
    my @branches;
    my $initialEnd = { x => $start->{x} + $length * sin(0.0), y => $start->{y} - $length * cos(0.0) };
    push @branches, { start => $start, end => $initialEnd, angle => 0.0, length => $length };
    my $i = 0;
    while ( $i < @branches ) {
        my $branch = $branches[$i];
        if ( $branch->{length} >= 2 ) {
            my $nextLength = $branch->{length} * $branchDecay;
            if ( @branches < $maxBranches && $nextLength >= 2 ) {
                my $bs = $branch->{end};
                my $a1 = $branch->{angle} + $theta;
                push @branches,
                    {
                    start  => $bs,
                    end    => { x => $bs->{x} + $nextLength * sin($a1), y => $bs->{y} - $nextLength * cos($a1) },
                    angle  => $a1,
                    length => $nextLength
                    };
                my $a2 = $branch->{angle} - $theta;
                push @branches,
                    {
                    start  => $bs,
                    end    => { x => $bs->{x} + $nextLength * sin($a2), y => $bs->{y} - $nextLength * cos($a2) },
                    angle  => $a2,
                    length => $nextLength
                    };
            }
        }
        $i++;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    for my $branch (@branches) {
        next if $branch->{length} < 2;
        if ($bezier) { DrawLineBezier( $branch->{start}, $branch->{end}, $thick, RED() ); }
        else         { DrawLineEx( $branch->{start}, $branch->{end}, $thick, RED() ); }
    }
    DrawLine( 580, 0, 580, GetScreenHeight(), { r => 218, g => 218, b => 218, a => 255 } );
    DrawRectangle( 580, 0, GetScreenWidth(), GetScreenHeight(), { r => 232, g => 232, b => 232, a => 255 } );
    GuiSliderBar( { x => 640, y => 40,  width => 120, height => 20 }, 'Angle',  sprintf( '%.0f', $angle ),       $angle,       0,    180 );
    GuiSliderBar( { x => 640, y => 70,  width => 120, height => 20 }, 'Length', sprintf( '%.0f', $length ),      $length,      12.0, 240.0 );
    GuiSliderBar( { x => 640, y => 100, width => 120, height => 20 }, 'Decay',  sprintf( '%.2f', $branchDecay ), $branchDecay, 0.1,  0.78 );
    GuiSliderBar( { x => 640, y => 130, width => 120, height => 20 }, 'Depth',  sprintf( '%.0f', $treeDepth ),   $treeDepth,   1.0,  10.0 );
    GuiSliderBar( { x => 640, y => 160, width => 120, height => 20 }, 'Thick',  sprintf( '%.0f', $thick ),       $thick,       1,    8 );
    GuiCheckBox( { x => 640, y => 190, width => 20, height => 20 }, 'Bezier', $bezier );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
