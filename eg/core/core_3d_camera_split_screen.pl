use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 3d camera split screen
# https://github.com/raysan5/raylib/blob/master/examples/core/core_3d_camera_split_screen.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 3d camera split screen' );
my $cameraPlayer1 = {
    position   => { x => 0, y => 1, z => -3 },
    target     => { x => 0, y => 1, z =>  0 },
    up         => { x => 0, y => 1, z =>  0 },
    fovy       => 45,
    projection => CAMERA_PERSPECTIVE
};
my $cameraPlayer2 = {
    position   => { x => -3, y => 3, z => 0 },
    target     => { x =>  0, y => 3, z => 0 },
    up         => { x =>  0, y => 1, z => 0 },
    fovy       => 45,
    projection => CAMERA_PERSPECTIVE
};
my $rt1     = LoadRenderTexture( int( $screenWidth / 2 ), $screenHeight );
my $rt2     = LoadRenderTexture( int( $screenWidth / 2 ), $screenHeight );
my $split   = { x => 0, y => 0, width => $rt1->{texture}{width}, height => -$rt1->{texture}{height} };
my $count   = 5;
my $spacing = 4;
SetTargetFPS(60);

sub draw_scene {
    my ($cam) = @_;
    DrawPlane( { x => 0, y => 0, z => 0 }, { x => 50, y => 50 }, BEIGE() );
    for ( my $x = -$count * $spacing; $x <= $count * $spacing; $x += $spacing ) {
        for ( my $z = -$count * $spacing; $z <= $count * $spacing; $z += $spacing ) {
            DrawCube( { x => $x, y => 1.5, z => $z }, 1,    1, 1,    LIME() );
            DrawCube( { x => $x, y => 0.5, z => $z }, 0.25, 1, 0.25, BROWN() );
        }
    }
    DrawCube( $cameraPlayer1->{position}, 1, 1, 1, RED() );
    DrawCube( $cameraPlayer2->{position}, 1, 1, 1, BLUE() );
}
until ( WindowShouldClose() ) {
    my $offset = 10.0 * GetFrameTime();
    if    ( IsKeyDown(KEY_W) )    { $cameraPlayer1->{position}{z} += $offset; $cameraPlayer1->{target}{z} += $offset; }
    elsif ( IsKeyDown(KEY_S) )    { $cameraPlayer1->{position}{z} -= $offset; $cameraPlayer1->{target}{z} -= $offset; }
    if    ( IsKeyDown(KEY_UP) )   { $cameraPlayer2->{position}{x} += $offset; $cameraPlayer2->{target}{x} += $offset; }
    elsif ( IsKeyDown(KEY_DOWN) ) { $cameraPlayer2->{position}{x} -= $offset; $cameraPlayer2->{target}{x} -= $offset; }
    BeginTextureMode($rt1);
    ClearBackground( SKYBLUE() );
    BeginMode3D($cameraPlayer1);
    draw_scene($cameraPlayer1);
    EndMode3D();
    DrawRectangle( 0, 0, int( $screenWidth / 2 ), 40, Fade( RAYWHITE(), 0.8 ) );
    DrawText( 'PLAYER1: W/S to move', 10, 10, 20, MAROON() );
    EndTextureMode();
    BeginTextureMode($rt2);
    ClearBackground( SKYBLUE() );
    BeginMode3D($cameraPlayer2);
    draw_scene($cameraPlayer2);
    EndMode3D();
    DrawRectangle( 0, 0, int( $screenWidth / 2 ), 40, Fade( RAYWHITE(), 0.8 ) );
    DrawText( 'PLAYER2: UP/DOWN to move', 10, 10, 20, DARKBLUE() );
    EndTextureMode();
    BeginDrawing();
    ClearBackground( BLACK() );
    DrawTextureRec( $rt1->{texture}, $split, { x => 0, y => 0 }, WHITE() );
    DrawTextureRec( $rt2->{texture}, $split, { x => $screenWidth / 2.0, y => 0 }, WHITE() );
    DrawRectangle( int( $screenWidth / 2 ) - 2, 0, 4, $screenHeight, LIGHTGRAY() );
    EndDrawing();
}
UnloadRenderTexture($rt1);
UnloadRenderTexture($rt2);
CloseWindow();
