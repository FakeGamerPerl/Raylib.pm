use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 3d camera first person
# https://github.com/raysan5/raylib/blob/master/examples/core/core_3d_camera_first_person.c
my $MAX_COLUMNS  = 20;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 3d camera first person' );
my $camera = {
    position   => { x => 0, y => 2, z => 4 },
    target     => { x => 0, y => 2, z => 0 },
    up         => { x => 0, y => 1, z => 0 },
    fovy       => 60,
    projection => CAMERA_PERSPECTIVE
};
my $cameraMode = CAMERA_FIRST_PERSON;
my ( @heights, @positions, @colors );

for ( 0 .. $MAX_COLUMNS - 1 ) {
    my $h = GetRandomValue( 1, 12 );
    push @heights, $h;
    push @positions, { x => GetRandomValue( -15, 15 ), y => $h / 2.0, z => GetRandomValue( -15, 15 ) };
    push @colors, { r => GetRandomValue( 20, 255 ), g => GetRandomValue( 10, 55 ), b => 30, a => 255 };
}
DisableCursor();
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ( IsKeyPressed(KEY_ONE) )   { $cameraMode = CAMERA_FREE;         $camera->{up} = { x => 0, y => 1, z => 0 }; }
    if ( IsKeyPressed(KEY_TWO) )   { $cameraMode = CAMERA_FIRST_PERSON; $camera->{up} = { x => 0, y => 1, z => 0 }; }
    if ( IsKeyPressed(KEY_THREE) ) { $cameraMode = CAMERA_THIRD_PERSON; $camera->{up} = { x => 0, y => 1, z => 0 }; }
    if ( IsKeyPressed(KEY_FOUR) )  { $cameraMode = CAMERA_ORBITAL;      $camera->{up} = { x => 0, y => 1, z => 0 }; }
    if ( IsKeyPressed(KEY_P) ) {
        if ( $camera->{projection} == CAMERA_PERSPECTIVE ) {
            $cameraMode           = CAMERA_THIRD_PERSON;
            $camera->{position}   = { x => 0, y => 2, z => -100 };
            $camera->{target}     = { x => 0, y => 2, z =>  0 };
            $camera->{up}         = { x => 0, y => 1, z =>  0 };
            $camera->{projection} = CAMERA_ORTHOGRAPHIC;
            $camera->{fovy}       = 20;
        }
        else {
            $cameraMode           = CAMERA_THIRD_PERSON;
            $camera->{position}   = { x => 0, y => 2, z => 10 };
            $camera->{target}     = { x => 0, y => 2, z => 0 };
            $camera->{up}         = { x => 0, y => 1, z => 0 };
            $camera->{projection} = CAMERA_PERSPECTIVE;
            $camera->{fovy}       = 60;
        }
    }
    UpdateCamera( $camera, $cameraMode );
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    DrawPlane( { x => 0, y => 0, z => 0 }, { x => 32, y => 32 }, LIGHTGRAY() );
    DrawCube( { x => -16, y => 2.5, z => 0 },  1,  5, 32, BLUE() );
    DrawCube( { x =>  16, y => 2.5, z => 0 },  1,  5, 32, LIME() );
    DrawCube( { x =>  0,  y => 2.5, z => 16 }, 32, 5, 1,  GOLD() );

    for my $i ( 0 .. $MAX_COLUMNS - 1 ) {
        DrawCube( $positions[$i], 2, $heights[$i], 2, $colors[$i] );
        DrawCubeWires( $positions[$i], 2, $heights[$i], 2, MAROON() );
    }
    if ( $cameraMode == CAMERA_THIRD_PERSON ) {
        DrawCube( $camera->{target}, 0.5, 0.5, 0.5, PURPLE() );
        DrawCubeWires( $camera->{target}, 0.5, 0.5, 0.5, DARKPURPLE() );
    }
    EndMode3D();
    DrawRectangle( 5, 5, 330, 100, Fade( SKYBLUE(), 0.5 ) );
    DrawRectangleLines( 5, 5, 330, 100, BLUE() );
    DrawText( 'Camera controls:',                                 15, 15, 10, BLACK() );
    DrawText( '- Move keys: W, A, S, D, Space, Left-Ctrl',        15, 30, 10, BLACK() );
    DrawText( '- Look around: arrow keys or mouse',               15, 45, 10, BLACK() );
    DrawText( '- Camera mode keys: 1, 2, 3, 4',                   15, 60, 10, BLACK() );
    DrawText( '- Zoom keys: num-plus, num-minus or mouse scroll', 15, 75, 10, BLACK() );
    DrawText( '- Camera projection key: P',                       15, 90, 10, BLACK() );
    DrawRectangle( 600, 5, 195, 100, Fade( SKYBLUE(), 0.5 ) );
    DrawRectangleLines( 600, 5, 195, 100, BLUE() );
    DrawText( 'Camera status:', 610, 15, 10, BLACK() );
    my $mode
        = $cameraMode == CAMERA_FREE       ? 'FREE' :
        $cameraMode == CAMERA_FIRST_PERSON ? 'FIRST_PERSON' :
        $cameraMode == CAMERA_THIRD_PERSON ? 'THIRD_PERSON' :
        $cameraMode == CAMERA_ORBITAL      ? 'ORBITAL' :
        'CUSTOM';
    my $proj = $camera->{projection} == CAMERA_PERSPECTIVE ? 'PERSPECTIVE' : 'ORTHOGRAPHIC';
    DrawText( "- Mode: $mode",       610, 30, 10, BLACK() );
    DrawText( "- Projection: $proj", 610, 45, 10, BLACK() );
    DrawText( sprintf( '- Position: (%06.3f, %06.3f, %06.3f)', $camera->{position}{x}, $camera->{position}{y}, $camera->{position}{z} ),
        610, 60, 10, BLACK() );
    DrawText( sprintf( '- Target: (%06.3f, %06.3f, %06.3f)', $camera->{target}{x}, $camera->{target}{y}, $camera->{target}{z} ),
        610, 75, 10, BLACK() );
    DrawText( sprintf( '- Up: (%06.3f, %06.3f, %06.3f)', $camera->{up}{x}, $camera->{up}{y}, $camera->{up}{z} ), 610, 90, 10, BLACK() );
    EndDrawing();
}
CloseWindow();
