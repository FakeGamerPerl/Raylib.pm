use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 3d picking
# https://github.com/raysan5/raylib/blob/master/examples/core/core_3d_picking.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 3d picking' );
my $camera = {
    position   => { x => 10, y => 10, z => 10 },
    target     => { x => 0,  y => 0,  z => 0 },
    up         => { x => 0,  y => 1,  z => 0 },
    fovy       => 45,
    projection => CAMERA_PERSPECTIVE
};
my $cubePosition = { x => 0, y => 1, z => 0 };
my $cubeSize     = { x => 2, y => 2, z => 2 };
my $ray          = { position => { x => 0, y => 0, z => 0 }, direction => { x => 0, y => 0, z => 0 } };
my $collision    = { hit => 0, distance => 0, point => { x => 0, y => 0, z => 0 }, normal => { x => 0, y => 0, z => 0 } };
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    UpdateCamera( $camera, CAMERA_FIRST_PERSON ) if IsCursorHidden();
    if ( IsMouseButtonPressed(MOUSE_BUTTON_RIGHT) ) { IsCursorHidden() ? EnableCursor() : DisableCursor(); }
    if ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) ) {
        if ( !$collision->{hit} ) {
            $ray = GetScreenToWorldRay( GetMousePosition(), $camera );
            my $box = {
                min => {
                    x => $cubePosition->{x} - $cubeSize->{x} / 2,
                    y => $cubePosition->{y} - $cubeSize->{y} / 2,
                    z => $cubePosition->{z} - $cubeSize->{z} / 2
                },
                max => {
                    x => $cubePosition->{x} + $cubeSize->{x} / 2,
                    y => $cubePosition->{y} + $cubeSize->{y} / 2,
                    z => $cubePosition->{z} + $cubeSize->{z} / 2
                }
            };
            $collision = GetRayCollisionBox( $ray, $box );
        }
        else { $collision->{hit} = 0; }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    if ( $collision->{hit} ) {
        DrawCube( $cubePosition, $cubeSize->{x}, $cubeSize->{y}, $cubeSize->{z}, RED() );
        DrawCubeWires( $cubePosition, $cubeSize->{x},       $cubeSize->{y},       $cubeSize->{z},       MAROON() );
        DrawCubeWires( $cubePosition, $cubeSize->{x} + 0.2, $cubeSize->{y} + 0.2, $cubeSize->{z} + 0.2, GREEN() );
    }
    else {
        DrawCube( $cubePosition, $cubeSize->{x}, $cubeSize->{y}, $cubeSize->{z}, GRAY() );
        DrawCubeWires( $cubePosition, $cubeSize->{x}, $cubeSize->{y}, $cubeSize->{z}, DARKGRAY() );
    }
    DrawRay( $ray, MAROON() );
    DrawGrid( 10, 1.0 );
    EndMode3D();
    DrawText( 'Try clicking on the box with your mouse!', 240,                                 10,                         20, DARKGRAY() );
    DrawText( 'BOX SELECTED', int( ( $screenWidth - MeasureText( 'BOX SELECTED', 30 ) ) / 2 ), int( $screenHeight * 0.1 ), 30, GREEN() )
        if $collision->{hit};
    DrawText( 'Right click mouse to toggle camera controls', 10, 430, 10, GRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
