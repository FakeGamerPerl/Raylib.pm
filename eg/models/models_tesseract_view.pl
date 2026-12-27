use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [models] example - tesseract view
# https://github.com/raysan5/raylib/blob/master/examples/models/models_tesseract_view.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [models] example - tesseract view' );
my $camera = {
    position   => { x => 4, y => 4, z => 4 },
    target     => { x => 0, y => 0, z => 0 },
    up         => { x => 0, y => 0, z => 1 },
    fovy       => 50,
    projection => CAMERA_PERSPECTIVE()
};

# Find the coordinates by setting XYZW to +-1
my @tesseract;
for my $x ( 1, -1 ) {
    for my $y ( 1, -1 ) {
        for my $z ( 1, -1 ) {
            for my $w ( 1, -1 ) {
                push @tesseract, { x => $x, y => $y, z => $z, w => $w };
            }
        }
    }
}
my $rotation = 0.0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $rotation = DEG2RAD() * 45.0 * GetTime();
    my @transformed;
    my @wValues;
    for my $p0 (@tesseract) {
        my %p = %$p0;

        # Rotate the XW part of the vector
        my $rotXW = Vector2Rotate( { x => $p{x}, y => $p{w} }, $rotation );
        $p{x} = $rotXW->{x};
        $p{w} = $rotXW->{y};

        # Projection from XYZW to XYZ from perspective point (0, 0, 0, 3)
        # NOTE: Trace a ray from (0, 0, 0, 3) > p and continue until W = 0
        my $c = 3.0 / ( 3.0 - $p{w} );
        $p{x} *= $c;
        $p{y} *= $c;
        $p{z} *= $c;
        push @transformed, { x => $p{x}, y => $p{y}, z => $p{z} };
        push @wValues, $p{w};
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    for my $i ( 0 .. $#tesseract ) {

        # Draw spheres to indicate the W value
        DrawSphere( $transformed[$i], abs( $wValues[$i] * 0.1 ), RED() );
        for my $j ( $i + 1 .. $#tesseract ) {

            # Two vertices are connected when they differ in exactly one coordinate
            my $diff = 0;
            for my $axis (qw[x y z w]) {
                $diff++ if $tesseract[$i]{$axis} == $tesseract[$j]{$axis};
            }
            DrawLine3D( $transformed[$i], $transformed[$j], MAROON() ) if $diff == 3;
        }
    }
    EndMode3D();
    EndDrawing();
}
CloseWindow();
