use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [models] example - waving cubes
# https://github.com/raysan5/raylib/blob/master/examples/models/models_waving_cubes.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [models] example - waving cubes' );
my $camera = {
    position   => { x => 30, y => 20, z => 30 },
    target     => { x => 0,  y => 0,  z => 0 },
    up         => { x => 0,  y => 1,  z => 0 },
    fovy       => 70,
    projection => CAMERA_PERSPECTIVE()
};
my $numBlocks = 15;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $time = GetTime();

    # Calculate time scale for cube position and size
    my $scale = ( 2.0 + sin($time) ) * 0.7;

    # Move camera around the scene
    my $cameraTime = $time * 0.3;
    $camera->{position}{x} = cos($cameraTime) * 40.0;
    $camera->{position}{z} = sin($cameraTime) * 40.0;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    DrawGrid( 10, 5.0 );

    for my $x ( 0 .. $numBlocks - 1 ) {
        for my $y ( 0 .. $numBlocks - 1 ) {
            for my $z ( 0 .. $numBlocks - 1 ) {

                # Scale of the blocks depends on x/y/z positions
                my $blockScale = ( $x + $y + $z ) / 30.0;

                # Scatter makes the waving effect by adding blockScale over time
                my $scatter = sin( $blockScale * 20.0 + $time * 4.0 );

                # Calculate the cube position
                my $cubePos = {
                    x => ( $x - $numBlocks / 2.0 ) * ( $scale * 3.0 ) + $scatter,
                    y => ( $y - $numBlocks / 2.0 ) * ( $scale * 2.0 ) + $scatter,
                    z => ( $z - $numBlocks / 2.0 ) * ( $scale * 3.0 ) + $scatter
                };

                # Pick a color with a hue depending on cube position for the rainbow color effect
                my $cubeColor = ColorFromHSV( ( ( $x + $y + $z ) * 18 ) % 360, 0.75, 0.9 );

                # Calculate cube size
                my $cubeSize = ( 2.4 - $scale ) * $blockScale;
                DrawCube( $cubePos, $cubeSize, $cubeSize, $cubeSize, $cubeColor );
            }
        }
    }
    EndMode3D();
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
