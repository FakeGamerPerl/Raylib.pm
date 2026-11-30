use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - bouncing ball
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_bouncing_ball.c
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_MSAA_4X_HINT);
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - bouncing ball' );
my $ballPosition  = { x => GetScreenWidth() / 2.0, y => GetScreenHeight() / 2.0 };
my $ballSpeed     = { x => 5.0, y => 4.0 };
my $ballRadius    = 20;
my $pause         = 0;
my $framesCounter = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    if ( IsKeyPressed(KEY_SPACE) ) { $pause = !$pause; }
    if ( !$pause ) {
        $ballPosition->{x} += $ballSpeed->{x};
        $ballPosition->{y} += $ballSpeed->{y};
        if ( $ballPosition->{x} >= ( GetScreenWidth() - $ballRadius ) || $ballPosition->{x} <= $ballRadius ) {
            $ballSpeed->{x} *= -1.0;
        }
        if ( $ballPosition->{y} >= ( GetScreenHeight() - $ballRadius ) || $ballPosition->{y} <= $ballRadius ) {
            $ballSpeed->{y} *= -1.0;
        }
    }
    else {
        $framesCounter++;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawCircleV( $ballPosition, $ballRadius, MAROON() );
    DrawText( 'PRESS SPACE to PAUSE BALL MOVEMENT', 10, GetScreenHeight() - 25, 20, LIGHTGRAY() );
    if ( $pause && ( ( int( $framesCounter / 30 ) % 2 ) == 0 ) ) {
        DrawText( 'PAUSED', 350, 200, 30, GRAY() );
    }
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
