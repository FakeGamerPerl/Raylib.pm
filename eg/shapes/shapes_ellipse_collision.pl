use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - ellipse collision
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_ellipse_collision.c
sub check_collision_point_ellipse {
    my ( $point, $center, $rx, $ry ) = @_;
    my $dx = ( $point->{x} - $center->{x} ) / $rx;
    my $dy = ( $point->{y} - $center->{y} ) / $ry;
    return ( $dx * $dx + $dy * $dy ) <= 1.0;
}

sub check_collision_ellipses {
    my ( $c1, $rx1, $ry1, $c2, $rx2, $ry2 ) = @_;
    my $dx   = $c2->{x} - $c1->{x};
    my $dy   = $c2->{y} - $c1->{y};
    my $dist = sqrt( $dx * $dx + $dy * $dy );
    return 1 if $dist == 0.0;
    my $theta = atan2( $dy, $dx );
    my $cosT  = cos($theta);
    my $sinT  = sin($theta);
    my $r1    = ( $rx1 * $ry1 ) / sqrt( ( $ry1 * $cosT ) * ( $ry1 * $cosT ) + ( $rx1 * $sinT ) * ( $rx1 * $sinT ) );
    my $r2    = ( $rx2 * $ry2 ) / sqrt( ( $ry2 * $cosT ) * ( $ry2 * $cosT ) + ( $rx2 * $sinT ) * ( $rx2 * $sinT ) );
    return $dist <= ( $r1 + $r2 );
}
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - ellipse collision' );
SetTargetFPS(60);
my $ellipseACenter = { x => $screenWidth / 4.0, y => $screenHeight / 2.0 };
my $ellipseARx     = 120.0;
my $ellipseARy     = 70.0;
my $ellipseBCenter = { x => $screenWidth * 3 / 4.0, y => $screenHeight / 2.0 };
my $ellipseBRx     = 90.0;
my $ellipseBRy     = 140.0;
my $controlled     = 0;

until ( WindowShouldClose() ) {
    $controlled = 0 if IsKeyPressed(KEY_A);
    $controlled = 1 if IsKeyPressed(KEY_B);
    my $mouse = GetMousePosition();
    $ellipseACenter = $mouse if $controlled == 0;
    $ellipseBCenter = $mouse if $controlled == 1;
    my $collide  = check_collision_ellipses( $ellipseACenter, $ellipseARx, $ellipseARy, $ellipseBCenter, $ellipseBRx, $ellipseBRy );
    my $mouseInA = check_collision_point_ellipse( $mouse, $ellipseACenter, $ellipseARx, $ellipseARy );
    my $mouseInB = check_collision_point_ellipse( $mouse, $ellipseBCenter, $ellipseBRx, $ellipseBRy );
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawEllipse( int( $ellipseACenter->{x} ), int( $ellipseACenter->{y} ), $ellipseARx, $ellipseARy, $collide ? RED() : BLUE() );
    DrawEllipse( int( $ellipseBCenter->{x} ), int( $ellipseBCenter->{y} ), $ellipseBRx, $ellipseBRy, $collide ? RED() : GREEN() );
    DrawEllipseLines( int( $ellipseACenter->{x} ), int( $ellipseACenter->{y} ), $ellipseARx, $ellipseARy, WHITE() );
    DrawEllipseLines( int( $ellipseBCenter->{x} ), int( $ellipseBCenter->{y} ), $ellipseBRx, $ellipseBRy, WHITE() );
    DrawCircleV( $ellipseACenter, 4, WHITE() );
    DrawCircleV( $ellipseBCenter, 4, WHITE() );
    if   ($collide) { DrawText( 'ELLIPSES COLLIDE', int( $screenWidth / 2 - 120 ), 40, 28, RED() ); }
    else            { DrawText( 'NO COLLISION',     int( $screenWidth / 2 - 80 ),  40, 28, DARKGRAY() ); }
    DrawText( $controlled == 0 ? 'Controlling: A' : 'Controlling: B', 20, $screenHeight - 40, 20, YELLOW() );
    DrawText( 'Mouse inside ellipse A', 20, $screenHeight - 70, 20, BLUE() )  if $mouseInA && $controlled != 0;
    DrawText( 'Mouse inside ellipse B', 20, $screenHeight - 70, 20, GREEN() ) if $mouseInB && $controlled != 1;
    DrawText( 'Press [A] or [B] to switch control', 20, 20, 20, GRAY() );
    EndDrawing();
}
CloseWindow();
