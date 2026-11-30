use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - random values
# https://github.com/raysan5/raylib/blob/master/examples/core/core_random_values.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - random values' );
my $randValue     = GetRandomValue( -8, 5 );
my $framesCounter = 0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $framesCounter++;
    if ( int( $framesCounter / 120 ) % 2 == 1 ) {
        $randValue     = GetRandomValue( -8, 5 );
        $framesCounter = 0;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Every 2 seconds a new random value is generated:', 130, 100, 20, MAROON() );
    DrawText( sprintf( '%i', $randValue ),                        360, 180, 80, LIGHTGRAY() );
    EndDrawing();
}
CloseWindow();
