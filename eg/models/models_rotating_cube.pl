use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [models] example - rotating cube
# https://github.com/raysan5/raylib/blob/master/examples/models/models_rotating_cube.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [models] example - rotating cube' );
my $camera = {
    position   => { x => 0, y => 3, z => 3 },
    target     => { x => 0, y => 0, z => 0 },
    up         => { x => 0, y => 1, z => 0 },
    fovy       => 45,
    projection => CAMERA_PERSPECTIVE()
};

# Load image to create texture for the cube
my $model   = LoadModelFromMesh( GenMeshCube( 1.0, 1.0, 1.0 ) );
my $img     = LoadImage('resources/cubicmap_atlas.png');
my $crop    = ImageFromImage( $img, { x => 0, y => $img->{height} / 2.0, width => $img->{width} / 2.0, height => $img->{height} / 2.0 } );
my $texture = LoadTextureFromImage($crop);
UnloadImage($img);
UnloadImage($crop);

# model.materials[0].maps[MATERIAL_MAP_ALBEDO].texture = texture;
do {
    my $__mats = Affix::cast( $model->{materials}, Affix::Array( [ Material(),    $model->{materialCount} ] ) );
    my $__maps = Affix::cast( $__mats->[0]{maps},  Affix::Array( [ MaterialMap(), 12 ] ) );
    $__maps->[ MATERIAL_MAP_ALBEDO() ]{texture} = $texture;
};
my $rotation = 0.0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $rotation += 1.0;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);

    # Draw model defining: position, size, rotation-axis, rotation (degrees), size, and tint-color
    DrawModelEx( $model, { x => 0, y => 0, z => 0 }, { x => 0.5, y => 1.0, z => 0.0 }, $rotation, { x => 1.0, y => 1.0, z => 1.0 }, WHITE() );
    DrawGrid( 10, 1.0 );
    EndMode3D();
    DrawFPS( 10, 10 );
    EndDrawing();
}
UnloadTexture($texture);
UnloadModel($model);
CloseWindow();
