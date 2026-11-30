use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - input virtual controls
# https://github.com/raysan5/raylib/blob/master/examples/core/core_input_virtual_controls.c
# NOTE: Virtual controls are drawn as simple on-screen buttons; multitouch/gamepad
# support depends on platform. This is a desktop-friendly port.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - input virtual controls' );
my $player = { x => $screenWidth / 2.0, y => $screenHeight / 2.0 };
my $speed  = 200;
SetTargetFPS(60);

sub button_down {
    my ( $rec, $key ) = @_;
    my $mouse = GetMousePosition();
    my $down  = ( IsMouseButtonDown(MOUSE_BUTTON_LEFT) && CheckCollisionPointRec( $mouse, $rec ) ) || IsKeyDown($key);
    return $down;
}
until ( WindowShouldClose() ) {
    my $dt    = GetFrameTime();
    my $up    = { x => 80,  y => 300, width => 60, height => 60 };
    my $down  = { x => 80,  y => 370, width => 60, height => 60 };
    my $left  = { x => 15,  y => 335, width => 60, height => 60 };
    my $right = { x => 145, y => 335, width => 60, height => 60 };
    my $fire  = { x => 680, y => 350, width => 80, height => 80 };
    $player->{y} -= $speed * $dt if button_down( $up,    KEY_W ) || button_down( $up,    KEY_UP );
    $player->{y} += $speed * $dt if button_down( $down,  KEY_S ) || button_down( $down,  KEY_DOWN );
    $player->{x} -= $speed * $dt if button_down( $left,  KEY_A ) || button_down( $left,  KEY_LEFT );
    $player->{x} += $speed * $dt if button_down( $right, KEY_D ) || button_down( $right, KEY_RIGHT );
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Virtual controls (mouse/touch) or keyboard arrows/WASD', 20, 20, 20, DARKGRAY() );
    DrawCircleV( $player, 30, MAROON() );
    if ( button_down( $fire, KEY_SPACE ) ) { DrawCircleLines( int( $player->{x} ), int( $player->{y} ), 45, RED() ); }

    for my $b ( [ $up, 'U', KEY_UP ], [ $down, 'D', KEY_DOWN ], [ $left, 'L', KEY_LEFT ], [ $right, 'R', KEY_RIGHT ] ) {
        my ( $rec, $label, $key ) = @$b;
        my $active = button_down( $rec, $key );
        DrawRectangleRec( $rec, $active ? Fade( RED(), 0.7 ) : Fade( LIGHTGRAY(), 0.8 ) );
        DrawRectangleLinesEx( $rec, 2, DARKGRAY() );
        DrawText( $label, int( $rec->{x} + 22 ), int( $rec->{y} + 20 ), 20, BLACK() );
    }
    my $fireActive = button_down( $fire, KEY_SPACE );
    DrawRectangleRec( $fire, $fireActive ? Fade( ORANGE(), 0.8 ) : Fade( LIGHTGRAY(), 0.8 ) );
    DrawRectangleLinesEx( $fire, 2, DARKGRAY() );
    DrawText( 'FIRE', int( $fire->{x} + 18 ), int( $fire->{y} + 30 ), 20, BLACK() );
    EndDrawing();
}
CloseWindow();
