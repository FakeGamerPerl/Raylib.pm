use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - splines drawing
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_splines_drawing.c
# GUI controls use the upstream raygui widgets; this port uses DrawSplineSegment*
# functions to avoid Pointer[Void] Vector2 array buffers.
use constant MAX_SPLINE_POINTS => 32;
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_MSAA_4X_HINT);
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - splines drawing' );
my @points
    = ( { x => 50.0, y => 400.0 }, { x => 160.0, y => 220.0 }, { x => 340.0, y => 380.0 }, { x => 520.0, y => 60.0 }, { x => 710.0, y => 260.0 } );
my $pointCount      = 5;
my $selectedPoint   = -1;
my $focusedPoint    = -1;
my $selectedControl = undef;    # ['start'|'end', index]
my $focusedControl  = undef;
my @control;

for my $i ( 0 .. $pointCount - 2 ) {
    $control[$i]
        = { start => { x => $points[$i]{x} + 50, y => $points[$i]{y} }, end => { x => $points[ $i + 1 ]{x} - 50, y => $points[ $i + 1 ]{y} } };
}
my $splineThickness     = 8.0;
my $splineTypeActive    = 0;     # 0 linear 1 basis 2 catmullrom 3 bezier
my $splineHelpersActive = 1;
my $splineTypeEditMode  = 0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $mouse = GetMousePosition();
    if ( IsMouseButtonPressed(MOUSE_BUTTON_RIGHT) && $pointCount < MAX_SPLINE_POINTS() ) {
        $points[$pointCount] = { x => $mouse->{x} + 0.0, y => $mouse->{y} + 0.0 };
        my $i = $pointCount - 1;
        $control[$i]
            = { start => { x => $points[$i]{x} + 50, y => $points[$i]{y} }, end => { x => $points[ $i + 1 ]{x} - 50, y => $points[ $i + 1 ]{y} } };
        $pointCount++;
    }
    if ( $selectedPoint == -1 && ( $splineTypeActive != 3 || !defined $selectedControl ) ) {
        $focusedPoint = -1;
        for my $i ( 0 .. $pointCount - 1 ) {
            if ( CheckCollisionPointCircle( $mouse, $points[$i], 8.0 ) ) { $focusedPoint = $i; last; }
        }
        $selectedPoint = $focusedPoint if IsMouseButtonPressed(MOUSE_BUTTON_LEFT);
    }
    if ( $selectedPoint >= 0 ) {
        $points[$selectedPoint] = { x => $mouse->{x} + 0.0, y => $mouse->{y} + 0.0 };
        $selectedPoint = -1 if IsMouseButtonReleased(MOUSE_BUTTON_LEFT);
    }
    if ( $splineTypeActive == 3 && $focusedPoint == -1 ) {
        if ( !defined $selectedControl ) {
            $focusedControl = undef;
            for my $i ( 0 .. $pointCount - 2 ) {
                if ( CheckCollisionPointCircle( $mouse, $control[$i]{start}, 6.0 ) ) {
                    $focusedControl = [ 'start', $i ];
                    last;
                }
                elsif ( CheckCollisionPointCircle( $mouse, $control[$i]{end}, 6.0 ) ) {
                    $focusedControl = [ 'end', $i ];
                    last;
                }
            }
            $selectedControl = $focusedControl if IsMouseButtonPressed(MOUSE_BUTTON_LEFT);
        }
        if ( defined $selectedControl ) {
            my ( $which, $idx ) = @$selectedControl;
            $control[$idx]{$which} = { x => $mouse->{x} + 0.0, y => $mouse->{y} + 0.0 };
            $selectedControl = undef if IsMouseButtonReleased(MOUSE_BUTTON_LEFT);
        }
    }
    if    ( IsKeyPressed(KEY_ONE) )   { $splineTypeActive = 0; }
    elsif ( IsKeyPressed(KEY_TWO) )   { $splineTypeActive = 1; }
    elsif ( IsKeyPressed(KEY_THREE) ) { $splineTypeActive = 2; }
    elsif ( IsKeyPressed(KEY_FOUR) )  { $splineTypeActive = 3; }
    if    ( IsKeyPressed(KEY_ONE) || IsKeyPressed(KEY_TWO) || IsKeyPressed(KEY_THREE) ) {
        $selectedControl = undef;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    my $thick = $splineThickness + 0.0;
    if ( $splineTypeActive == 0 ) {
        for my $i ( 0 .. $pointCount - 2 ) {
            DrawSplineSegmentLinear( $points[$i], $points[ $i + 1 ], $thick, RED() );
        }
    }
    elsif ( $splineTypeActive == 1 ) {
        for my $i ( 0 .. $pointCount - 4 ) {
            DrawSplineSegmentBasis( $points[$i], $points[ $i + 1 ], $points[ $i + 2 ], $points[ $i + 3 ], $thick, RED() );
        }
    }
    elsif ( $splineTypeActive == 2 ) {
        for my $i ( 0 .. $pointCount - 4 ) {
            DrawSplineSegmentCatmullRom( $points[$i], $points[ $i + 1 ], $points[ $i + 2 ], $points[ $i + 3 ], $thick, RED() );
        }
    }
    elsif ( $splineTypeActive == 3 ) {
        for my $i ( 0 .. $pointCount - 2 ) {
            DrawSplineSegmentBezierCubic( $points[$i], $control[$i]{start}, $control[$i]{end}, $points[ $i + 1 ], $thick, RED() );
        }
        for my $i ( 0 .. $pointCount - 2 ) {
            DrawCircleV( $control[$i]{start}, 6, GOLD() );
            DrawCircleV( $control[$i]{end},   6, GOLD() );
            if ( $focusedControl && $focusedControl->[1] == $i && $focusedControl->[0] eq 'start' ) {
                DrawCircleV( $control[$i]{start}, 8, GREEN() );
            }
            if ( $focusedControl && $focusedControl->[1] == $i && $focusedControl->[0] eq 'end' ) { DrawCircleV( $control[$i]{end}, 8, GREEN() ); }
            DrawLineEx( $points[$i],       $control[$i]{start}, 1.0, LIGHTGRAY() );
            DrawLineEx( $points[ $i + 1 ], $control[$i]{end},   1.0, LIGHTGRAY() );
            DrawLineV( $points[$i],       $control[$i]{start}, GRAY() );
            DrawLineV( $control[$i]{end}, $points[ $i + 1 ],   GRAY() );
        }
    }
    if ($splineHelpersActive) {
        for my $i ( 0 .. $pointCount - 1 ) {
            DrawCircleLinesV( $points[$i], ( $focusedPoint == $i ) ? 12.0 : 8.0, ( $focusedPoint == $i ) ? BLUE() : DARKBLUE() );
            if ( $splineTypeActive != 0 && $splineTypeActive != 3 && $i < $pointCount - 1 ) {
                DrawLineV( $points[$i], $points[ $i + 1 ], GRAY() );
            }
            DrawText( sprintf( '[%.0f, %.0f]', $points[$i]{x}, $points[$i]{y} ), int( $points[$i]{x} ), int( $points[$i]{y} ) + 10, 10, BLACK() );
        }
    }
    if ( $splineTypeEditMode || $selectedPoint != -1 || defined $selectedControl ) { GuiLock(); }
    GuiLabel( { x => 12, y => 62, width => 140, height => 24 }, sprintf( 'Spline thickness: %d', int($splineThickness) ) );
    GuiSliderBar( { x => 12, y => 60 + 24, width => 140, height => 16 }, undef, undef, $splineThickness, 1.0, 40.0 );
    GuiCheckBox( { x => 12, y => 110, width => 20, height => 20 }, 'Show point helpers', $splineHelpersActive );
    if ($splineTypeEditMode) { GuiUnlock(); }
    GuiLabel( { x => 12, y => 10, width => 140, height => 24 }, 'Spline type:' );
    if (
        GuiDropdownBox(
            { x => 12, y => 8 + 24, width => 140, height => 28 },
            'LINEAR;BSPLINE;CATMULLROM;BEZIER',
            $splineTypeActive, $splineTypeEditMode
        )
    ) {
        $splineTypeEditMode = !$splineTypeEditMode;
    }
    GuiUnlock();
    EndDrawing();
}
CloseWindow();
