use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - highdpi testbed
# https://github.com/raysan5/raylib/blob/master/examples/core/core_highdpi_testbed.c
# NOTE: Testbed behavior is platform-dependent; this ports the core display/logic.
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags( FLAG_WINDOW_HIGHDPI | FLAG_WINDOW_RESIZABLE );
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - highdpi testbed' );
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $dpi = GetWindowScaleDPI();
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'HighDPI testbed', 20, 20, 30, DARKGRAY() );
    DrawText( sprintf( 'GetScreenWidth/Height: %d x %d', GetScreenWidth(), GetScreenHeight() ), 20, 70,  20, BLACK() );
    DrawText( sprintf( 'GetRenderWidth/Height: %d x %d', GetRenderWidth(), GetRenderHeight() ), 20, 100, 20, BLACK() );
    DrawText( sprintf( 'GetWindowScaleDPI: %.3f, %.3f',  $dpi->{x},        $dpi->{y} ),         20, 130, 20, BLACK() );
    DrawRectangleLines( 20, 170, 200, 100, MAROON() );
    DrawText( '200x100 logical rect', 30, 210, 10, MAROON() );
    DrawFPS( 20, 300 );
    EndDrawing();
}
CloseWindow();
