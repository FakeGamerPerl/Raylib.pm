use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - recursive tree
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_recursive_tree.c
# Adapted: raygui controls replaced with keyboard controls.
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
    $angle       += 1    if IsKeyDown(KEY_Q);
    $angle       -= 1    if IsKeyDown(KEY_A);
    $length      += 2    if IsKeyDown(KEY_W);
    $length      -= 2    if IsKeyDown(KEY_S);
    $branchDecay += 0.01 if IsKeyDown(KEY_E);
    $branchDecay -= 0.01 if IsKeyDown(KEY_D);
    $treeDepth   += 0.1  if IsKeyDown(KEY_R);
    $treeDepth   -= 0.1  if IsKeyDown(KEY_F);
    $thick       += 0.1  if IsKeyDown(KEY_T);
    $thick       -= 0.1  if IsKeyDown(KEY_G);
    $bezier      = !$bezier if IsKeyPressed(KEY_B);
    $angle       = 0        if $angle < 0;
    $angle       = 180      if $angle > 180;
    $length      = 12       if $length < 12;
    $length      = 240      if $length > 240;
    $branchDecay = 0.1      if $branchDecay < 0.1;
    $branchDecay = 0.78     if $branchDecay > 0.78;
    $treeDepth   = 1        if $treeDepth < 1;
    $treeDepth   = 10       if $treeDepth > 10;
    $thick       = 1        if $thick < 1;
    $thick       = 8        if $thick > 8;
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
    DrawText( sprintf( 'Angle Q/A: %.0f',  $angle ),                 590, 40,  20, DARKGRAY() );
    DrawText( sprintf( 'Length W/S: %.0f', $length ),                590, 70,  20, DARKGRAY() );
    DrawText( sprintf( 'Decay E/D: %.2f',  $branchDecay ),           590, 100, 20, DARKGRAY() );
    DrawText( sprintf( 'Depth R/F: %.0f',  $treeDepth ),             590, 130, 20, DARKGRAY() );
    DrawText( sprintf( 'Thick T/G: %.0f',  $thick ),                 590, 160, 20, DARKGRAY() );
    DrawText( sprintf( 'Bezier B: %s',     $bezier ? 'ON' : 'OFF' ), 590, 190, 20, DARKGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
