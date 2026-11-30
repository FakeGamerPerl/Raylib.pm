use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 3d camera free
# https://github.com/raysan5/raylib/blob/master/examples/core/core_3d_camera_free.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 3d camera free' );
my $camera = {
    position   => { x => 10, y => 10, z => 10 },
    target     => { x => 0,  y => 0,  z => 0 },
    up         => { x => 0,  y => 1,  z => 0 },
    fovy       => 45,
    projection => CAMERA_PERSPECTIVE
};
my $cubePosition = { x => 0, y => 0, z => 0 };
DisableCursor();
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    UpdateCamera( $camera, CAMERA_FREE );
    $camera->{target} = { x => 0, y => 0, z => 0 } if IsKeyPressed(KEY_Z);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    DrawCube( $cubePosition, 2, 2, 2, RED() );
    DrawCubeWires( $cubePosition, 2, 2, 2, MAROON() );
    DrawGrid( 10, 1.0 );
    EndMode3D();
    DrawRectangle( 10, 10, 320, 93, Fade( SKYBLUE(), 0.5 ) );
    DrawRectangleLines( 10, 10, 320, 93, BLUE() );
    DrawText( 'Free camera default controls:', 20, 20, 10, BLACK() );
    DrawText( '- Mouse Wheel to Zoom in-out',  40, 40, 10, DARKGRAY() );
    DrawText( '- Mouse Wheel Pressed to Pan',  40, 60, 10, DARKGRAY() );
    DrawText( '- Z to zoom to (0, 0, 0)',      40, 80, 10, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
