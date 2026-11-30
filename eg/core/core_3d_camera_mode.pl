use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 3d camera mode
# https://github.com/raysan5/raylib/blob/master/examples/core/core_3d_camera_mode.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 3d camera mode' );
my $camera = {
    position   => { x => 0.0, y => 10.0, z => 10.0 },
    target     => { x => 0.0, y => 0.0,  z => 0.0 },
    up         => { x => 0.0, y => 1.0,  z => 0.0 },
    fovy       => 45.0,
    projection => CAMERA_PERSPECTIVE
};
my $cubePosition = { x => 0.0, y => 0.0, z => 0.0 };
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    DrawCube( $cubePosition, 2.0, 2.0, 2.0, RED() );
    DrawCubeWires( $cubePosition, 2.0, 2.0, 2.0, MAROON() );
    DrawGrid( 10, 1.0 );
    EndMode3D();
    DrawText( 'Welcome to the third dimension!', 10, 40, 20, DARKGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
