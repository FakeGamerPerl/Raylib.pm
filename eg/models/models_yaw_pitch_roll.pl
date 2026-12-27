use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [models] example - yaw pitch roll
# https://github.com/raysan5/raylib/blob/master/examples/models/models_yaw_pitch_roll.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [models] example - yaw pitch roll' );
my $camera = {
    position   => { x => 0, y => 50, z => -120 },
    target     => { x => 0, y => 0,  z =>  0 },
    up         => { x => 0, y => 1,  z =>  0 },
    fovy       => 30,
    projection => CAMERA_PERSPECTIVE()
};
my $model   = LoadModel('resources/models/obj/plane.obj');
my $texture = LoadTexture('resources/models/obj/plane_diffuse.png');
SetTextureWrap( $texture, TEXTURE_WRAP_REPEAT() );

# model.materials[0].maps[MATERIAL_MAP_ALBEDO].texture = texture;
do {
    my $__mats = Affix::cast( $model->{materials}, Affix::Array( [ Material(),    $model->{materialCount} ] ) );
    my $__maps = Affix::cast( $__mats->[0]{maps},  Affix::Array( [ MaterialMap(), 12 ] ) );
    $__maps->[ MATERIAL_MAP_ALBEDO() ]{texture} = $texture;
};
my ( $pitch, $roll, $yaw ) = ( 0.0, 0.0, 0.0 );
SetTargetFPS(60);
until ( WindowShouldClose() ) {

    # Plane pitch (x-axis) controls
    if ( IsKeyDown( KEY_DOWN() ) ) {
        $pitch += 0.6;
    }
    elsif ( IsKeyDown( KEY_UP() ) ) {
        $pitch -= 0.6;
    }
    else {
        if    ( $pitch > 0.3 )  { $pitch -= 0.3 }
        elsif ( $pitch < -0.3 ) { $pitch += 0.3 }
    }

    # Plane yaw (y-axis) controls
    if ( IsKeyDown( KEY_S() ) ) {
        $yaw -= 1.0;
    }
    elsif ( IsKeyDown( KEY_A() ) ) {
        $yaw += 1.0;
    }
    else {
        if    ( $yaw > 0.0 ) { $yaw -= 0.5 }
        elsif ( $yaw < 0.0 ) { $yaw += 0.5 }
    }

    # Plane roll (z-axis) controls
    if ( IsKeyDown( KEY_LEFT() ) ) {
        $roll -= 1.0;
    }
    elsif ( IsKeyDown( KEY_RIGHT() ) ) {
        $roll += 1.0;
    }
    else {
        if    ( $roll > 0.0 ) { $roll -= 0.5 }
        elsif ( $roll < 0.0 ) { $roll += 0.5 }
    }

    # Transformation matrix for rotations
    $model->{transform} = MatrixRotateXYZ( { x => DEG2RAD() * $pitch, y => DEG2RAD() * $yaw, z => DEG2RAD() * $roll } );
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    DrawModel( $model, { x => 0, y => -8, z => 0 }, 1.0, WHITE() );
    DrawGrid( 10, 10.0 );
    EndMode3D();
    DrawRectangle( 30, 370, 260, 70, Fade( GREEN(), 0.5 ) );
    DrawRectangleLines( 30, 370, 260, 70, Fade( DARKGREEN(), 0.5 ) );
    DrawText( 'Pitch controlled with: KEY_UP / KEY_DOWN',   40,                 380,                10, DARKGRAY() );
    DrawText( 'Roll controlled with: KEY_LEFT / KEY_RIGHT', 40,                 400,                10, DARKGRAY() );
    DrawText( 'Yaw controlled with: KEY_A / KEY_S',         40,                 420,                10, DARKGRAY() );
    DrawText( '(c) WWI Plane Model created by GiaHanLam',   $screenWidth - 240, $screenHeight - 20, 10, DARKGRAY() );
    EndDrawing();
}
UnloadModel($model);
UnloadTexture($texture);
CloseWindow();
