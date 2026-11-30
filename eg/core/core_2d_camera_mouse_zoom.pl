use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 2d camera mouse zoom
# https://github.com/raysan5/raylib/blob/master/examples/core/core_2d_camera_mouse_zoom.c
sub clamp    { my ( $v, $min, $max ) = @_; $v = $min if $v < $min; $v = $max if $v > $max; return $v; }
sub v2_add   { my ( $a, $b ) = @_; return { x => $a->{x} + $b->{x}, y => $a->{y} + $b->{y} }; }
sub v2_scale { my ( $a, $s ) = @_; return { x => $a->{x} * $s, y => $a->{y} * $s }; }
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 2d camera mouse zoom' );
my $camera   = { offset => { x => 0, y => 0 }, target => { x => 0, y => 0 }, rotation => 0, zoom => 1.0 };
my $zoomMode = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $zoomMode = 0 if IsKeyPressed(KEY_ONE);
    $zoomMode = 1 if IsKeyPressed(KEY_TWO);
    if ( IsMouseButtonDown(MOUSE_BUTTON_LEFT) ) {
        my $delta = GetMouseDelta();
        $delta = v2_scale( $delta, -1.0 / $camera->{zoom} );
        $camera->{target} = v2_add( $camera->{target}, $delta );
    }
    if ( $zoomMode == 0 ) {
        my $wheel = GetMouseWheelMove();
        if ( $wheel != 0 ) {
            my $mouseWorldPos = GetScreenToWorld2D( GetMousePosition(), $camera );
            $camera->{offset} = GetMousePosition();
            $camera->{target} = $mouseWorldPos;
            my $scale = 0.2 * $wheel;
            $camera->{zoom} = clamp( exp( log( $camera->{zoom} ) + $scale ), 0.125, 64.0 );
        }
    }
    else {
        if ( IsMouseButtonPressed(MOUSE_BUTTON_RIGHT) ) {
            my $mouseWorldPos = GetScreenToWorld2D( GetMousePosition(), $camera );
            $camera->{offset} = GetMousePosition();
            $camera->{target} = $mouseWorldPos;
        }
        if ( IsMouseButtonDown(MOUSE_BUTTON_RIGHT) ) {
            my $deltaX = GetMouseDelta()->{x};
            my $scale  = 0.005 * $deltaX;
            $camera->{zoom} = clamp( exp( log( $camera->{zoom} ) + $scale ), 0.125, 64.0 );
        }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode2D($camera);

    # rlgl grid replacement: simple grid lines
    my $gridSize  = 50;
    my $gridCount = 100;
    for ( my $i = -$gridCount; $i <= $gridCount; $i++ ) {
        DrawLine( $i * $gridSize,          -$gridCount * $gridSize, $i * $gridSize,         $gridCount * $gridSize, LIGHTGRAY() );
        DrawLine( -$gridCount * $gridSize, $i * $gridSize,          $gridCount * $gridSize, $i * $gridSize,         LIGHTGRAY() );
    }
    DrawCircle( 0, 0, 50, MAROON() );
    EndMode2D();
    DrawCircleV( GetMousePosition(), 4, DARKGRAY() );
    DrawText( sprintf( '[%i, %i]', GetMouseX(), GetMouseY() ), int( GetMouseX() - 44 ), int( GetMouseY() - 24 ), 20, BLACK() );
    DrawText( '[1][2] Select mouse zoom mode (Wheel or Move)', 20,                      20,                      20, DARKGRAY() );
    if   ( $zoomMode == 0 ) { DrawText( 'Mouse left button drag to move, mouse wheel to zoom',          20, 50, 20, DARKGRAY() ); }
    else                    { DrawText( 'Mouse left button drag to move, mouse press and move to zoom', 20, 50, 20, DARKGRAY() ); }
    EndDrawing();
}
CloseWindow();
