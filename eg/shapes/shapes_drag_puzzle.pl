use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - drag puzzle
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_drag_puzzle.c
# Adapted for raylib 6.0: DrawCircleLinesV/DrawTriangleLines instead of *LinesEx.
sub v2dist { my ( $a, $b ) = @_; my $dx = $a->{x} - $b->{x}; my $dy = $a->{y} - $b->{y}; sqrt( $dx * $dx + $dy * $dy ) }
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - drag puzzle' );
my $rec          = { x => $screenWidth / 2 - 250, y => $screenHeight / 2 + 50, width => 100.0, height => 100.0 };
my $recArea      = { x => $screenWidth / 2 - 60,  y => $screenHeight / 2 - 110, width => 110.0, height => 110.0 };
my $recPickedUp  = 0;
my $circ         = { center => { x => $screenWidth / 2, y => $screenHeight / 2 + 100 }, radius => 50.0 };
my $circArea     = { center => { x => $screenWidth / 2 - 195, y => $screenHeight / 2 - 55 }, radius => 55.0 };
my $circPickedUp = 0;
my $tri          = { v1 => { x => 600, y => 282 }, v2 => { x => 550, y => 369 }, v3 => { x => 650, y => 369 } };
my $triArea      = { v1 => { x => 600, y => 115 }, v2 => { x => 540, y => 222 }, v3 => { x => 660, y => 222 } };
my $triPickedUp  = 0;
my $mouseOffset  = { x => 0.0, y => 0.0 };
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $mousePosition = GetMousePosition();
    my $recPlaced     = 0;
    my $circPlaced    = 0;
    my $triPlaced     = 0;
    if ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) && CheckCollisionPointRec( $mousePosition, $rec ) ) {
        $recPickedUp = 1;
        $mouseOffset = { x => $rec->{x} - $mousePosition->{x}, y => $rec->{y} - $mousePosition->{y} };
    }
    elsif ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) && CheckCollisionPointCircle( $mousePosition, $circ->{center}, $circ->{radius} ) ) {
        $circPickedUp = 1;
        $mouseOffset  = { x => $circ->{center}{x} - $mousePosition->{x}, y => $circ->{center}{y} - $mousePosition->{y} };
    }
    elsif ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) && CheckCollisionPointTriangle( $mousePosition, $tri->{v1}, $tri->{v2}, $tri->{v3} ) ) {
        $triPickedUp = 1;
        $mouseOffset = { x => $tri->{v1}{x} - $mousePosition->{x}, y => $tri->{v1}{y} - $mousePosition->{y} };
    }
    $recPickedUp  = 0 if IsMouseButtonReleased(MOUSE_BUTTON_LEFT) && $recPickedUp;
    $circPickedUp = 0 if IsMouseButtonReleased(MOUSE_BUTTON_LEFT) && $circPickedUp;
    $triPickedUp  = 0 if IsMouseButtonReleased(MOUSE_BUTTON_LEFT) && $triPickedUp;
    if ($recPickedUp) {
        $rec->{x} = $mousePosition->{x} + $mouseOffset->{x};
        $rec->{y} = $mousePosition->{y} + $mouseOffset->{y};
    }
    my $recCol = GetCollisionRec( $recArea, $rec );
    $recPlaced = 1 if $recCol->{width} == $rec->{width} && $recCol->{height} == $rec->{height};
    if ($circPickedUp) {
        $circ->{center}{x} = $mousePosition->{x} + $mouseOffset->{x};
        $circ->{center}{y} = $mousePosition->{y} + $mouseOffset->{y};
    }
    $circPlaced = 1 if v2dist( $circ->{center}, $circArea->{center} ) < $circArea->{radius} - $circ->{radius};
    if ($triPickedUp) {
        my $v2Offset = { x => $tri->{v2}{x} - $tri->{v1}{x}, y => $tri->{v2}{y} - $tri->{v1}{y} };
        my $v3Offset = { x => $tri->{v3}{x} - $tri->{v1}{x}, y => $tri->{v3}{y} - $tri->{v1}{y} };
        $tri->{v1} = { x => $mousePosition->{x} + $mouseOffset->{x}, y => $mousePosition->{y} + $mouseOffset->{y} };
        $tri->{v2} = { x => $tri->{v1}{x} + $v2Offset->{x}, y => $tri->{v1}{y} + $v2Offset->{y} };
        $tri->{v3} = { x => $tri->{v1}{x} + $v3Offset->{x}, y => $tri->{v1}{y} + $v3Offset->{y} };
    }
    if ( CheckCollisionPointTriangle( $tri->{v1}, $triArea->{v1}, $triArea->{v2}, $triArea->{v3} ) &&
        CheckCollisionPointTriangle( $tri->{v2}, $triArea->{v1}, $triArea->{v2}, $triArea->{v3} ) &&
        CheckCollisionPointTriangle( $tri->{v3}, $triArea->{v1}, $triArea->{v2}, $triArea->{v3} ) ) {
        $triPlaced = 1;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangleLinesEx( $recArea, 2.0, $recPlaced                               ? GREEN() : RED() );
    DrawCircleLinesV( $circArea->{center}, $circArea->{radius}, $circPlaced       ? GREEN() : RED() );
    DrawTriangleLines( $triArea->{v1}, $triArea->{v2}, $triArea->{v3}, $triPlaced ? GREEN() : RED() );
    DrawTriangle( $tri->{v1}, $tri->{v2}, $tri->{v3}, VIOLET() ) unless $triPickedUp;
    DrawCircleV( $circ->{center}, $circ->{radius}, BLUE() )      unless $circPickedUp;
    DrawRectangleRec( $rec, ORANGE() )                           unless $recPickedUp;
    DrawTriangle( $tri->{v1}, $tri->{v2}, $tri->{v3}, VIOLET() ) if $triPickedUp;
    DrawCircleV( $circ->{center}, $circ->{radius}, BLUE() )      if $circPickedUp;
    DrawRectangleRec( $rec, ORANGE() )                           if $recPickedUp;
    DrawText( 'Use mouse to drag and drop the objects into the right spot!', 10, 10, 20, GRAY() );
    EndDrawing();
}
CloseWindow();
