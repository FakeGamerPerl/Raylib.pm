use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - world screen
# https://github.com/raysan5/raylib/blob/master/examples/core/core_world_screen.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - world screen' );
my $camera = {
    position   => { x => 10.0, y => 10.0, z => 10.0 },
    target     => { x => 0.0,  y => 0.0,  z => 0.0 },
    up         => { x => 0.0,  y => 1.0,  z => 0.0 },
    fovy       => 45.0,
    projection => CAMERA_PERSPECTIVE
};
my $cubePosition = { x => 0.0, y => 0.0, z => 0.0 };
DisableCursor();
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    UpdateCamera( $camera, CAMERA_THIRD_PERSON );
    my $cubeScreenPosition = GetWorldToScreen( { x => $cubePosition->{x}, y => $cubePosition->{y} + 2.5, z => $cubePosition->{z} }, $camera );
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    DrawCube( $cubePosition, 2.0, 2.0, 2.0, RED() );
    DrawCubeWires( $cubePosition, 2.0, 2.0, 2.0, MAROON() );
    DrawGrid( 10, 1.0 );
    EndMode3D();
    my $text = 'Enemy: 100 / 100';
    DrawText( $text, int( $cubeScreenPosition->{x} - MeasureText( $text, 20 ) / 2 ), int( $cubeScreenPosition->{y} ), 20, BLACK() );
    DrawText( sprintf( 'Cube position in screen space coordinates: [%i, %i]', int( $cubeScreenPosition->{x} ), int( $cubeScreenPosition->{y} ) ),
        10, 10, 20, LIME() );
    DrawText( 'Text 2d should be always on top of the cube', 10, 40, 20, GRAY() );
    EndDrawing();
}
CloseWindow();
