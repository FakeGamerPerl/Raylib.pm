use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - highdpi demo
# https://github.com/raysan5/raylib/blob/master/examples/core/core_highdpi_demo.c
# NOTE: High-DPI flag behavior depends on platform/window system.
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags( FLAG_WINDOW_HIGHDPI | FLAG_WINDOW_RESIZABLE );
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - highdpi demo' );
SetTargetFPS(60);
my $gridSpacing = 40;
until ( WindowShouldClose() ) {
    my $scale = GetWindowScaleDPI();
    my $rw    = GetRenderWidth();
    my $rh    = GetRenderHeight();
    my $sw    = GetScreenWidth();
    my $sh    = GetScreenHeight();
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    for ( my $x = 0; $x < $sw; $x += $gridSpacing ) { DrawLine( $x, 0,  $x,  $sh, LIGHTGRAY() ); }
    for ( my $y = 0; $y < $sh; $y += $gridSpacing ) { DrawLine( 0,  $y, $sw, $y,  LIGHTGRAY() ); }
    DrawText( 'HighDPI demo',                                                20, 20,  40, DARKGRAY() );
    DrawText( sprintf( 'Screen: %d x %d', $sw, $sh ),                        20, 80,  20, BLACK() );
    DrawText( sprintf( 'Render: %d x %d', $rw, $rh ),                        20, 110, 20, BLACK() );
    DrawText( sprintf( 'DPI scale: %.2f x %.2f', $scale->{x}, $scale->{y} ), 20, 140, 20, BLACK() );
    DrawText( 'Resize window to observe logical vs render size',             20, 180, 20, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
