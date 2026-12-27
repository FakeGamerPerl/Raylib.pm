use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [models] example - rlgl solar system
# https://github.com/raysan5/raylib/blob/master/examples/models/models_rlgl_solar_system.c
# NOTE: This example uses [rlgl] module functionality (pseudo-OpenGL 1.1 style coding).
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [models] example - rlgl solar system' );
my $camera = {
    position   => { x => 16, y => 16, z => 16 },
    target     => { x => 0,  y => 0,  z => 0 },
    up         => { x => 0,  y => 1,  z => 0 },
    fovy       => 45,
    projection => CAMERA_PERSPECTIVE()
};
my $sunRadius          = 4.0;
my $earthRadius        = 0.6;
my $earthOrbitRadius   = 8.0;
my $moonRadius         = 0.16;
my $moonOrbitRadius    = 1.5;
my $rotationSpeed      = 0.2;
my $earthRotation      = 0.0;
my $earthOrbitRotation = 0.0;
my $moonRotation       = 0.0;
my $moonOrbitRotation  = 0.0;
SetTargetFPS(60);

# Draw sphere without any matrix transformation.
# NOTE: Sphere is drawn in world position (0, 0, 0) with radius 1.0.
sub draw_sphere_basic ($color) {
    my $rings  = 16;
    my $slices = 16;

    # Make sure there is enough space in the internal render batch buffer
    rlCheckRenderBatchLimit( ( $rings + 2 ) * $slices * 6 );
    rlBegin( RL_TRIANGLES() );
    rlColor4ub( @{$color}{qw[r g b a]} );
    for my $i ( 0 .. $rings + 1 ) {
        for my $j ( 0 .. $slices - 1 ) {
            my $lat0 = DEG2RAD() * ( 270 + ( 180.0 / ( $rings + 1 ) ) * $i );
            my $lat1 = DEG2RAD() * ( 270 + ( 180.0 / ( $rings + 1 ) ) * ( $i + 1 ) );
            my $lon0 = DEG2RAD() * ( $j * 360.0 / $slices );
            my $lon1 = DEG2RAD() * ( ( $j + 1 ) * 360.0 / $slices );
            rlVertex3f( cos($lat0) * sin($lon0), sin($lat0), cos($lat0) * cos($lon0) );
            rlVertex3f( cos($lat1) * sin($lon1), sin($lat1), cos($lat1) * cos($lon1) );
            rlVertex3f( cos($lat1) * sin($lon0), sin($lat1), cos($lat1) * cos($lon0) );
            rlVertex3f( cos($lat0) * sin($lon0), sin($lat0), cos($lat0) * cos($lon0) );
            rlVertex3f( cos($lat0) * sin($lon1), sin($lat0), cos($lat0) * cos($lon1) );
            rlVertex3f( cos($lat1) * sin($lon1), sin($lat1), cos($lat1) * cos($lon1) );
        }
    }
    rlEnd();
    return;
}
until ( WindowShouldClose() ) {
    $earthRotation      += ( 5.0 * $rotationSpeed );
    $earthOrbitRotation += ( 365 / 360.0 * ( 5.0 * $rotationSpeed ) * $rotationSpeed );
    $moonRotation       += ( 2.0 * $rotationSpeed );
    $moonOrbitRotation  += ( 8.0 * $rotationSpeed );
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    rlPushMatrix();
    rlScalef( $sunRadius, $sunRadius, $sunRadius );    # Scale Sun
    draw_sphere_basic( GOLD() );                       # Draw the Sun
    rlPopMatrix();
    rlPushMatrix();
    rlRotatef( $earthOrbitRotation, 0.0, 1.0, 0.0 );    # Earth orbit around Sun
    rlTranslatef( $earthOrbitRadius, 0.0, 0.0 );
    rlPushMatrix();
    rlRotatef( $earthRotation, 0.25, 1.0, 0.0 );        # Earth itself
    rlScalef( $earthRadius, $earthRadius, $earthRadius );
    draw_sphere_basic( BLUE() );                        # Draw the Earth
    rlPopMatrix();
    rlRotatef( $moonOrbitRotation, 0.0, 1.0, 0.0 );     # Moon orbit around Earth
    rlTranslatef( $moonOrbitRadius, 0.0, 0.0 );
    rlRotatef( $moonRotation, 0.0, 1.0, 0.0 );          # Moon itself
    rlScalef( $moonRadius, $moonRadius, $moonRadius );
    draw_sphere_basic( LIGHTGRAY() );                   # Draw the Moon
    rlPopMatrix();

    # Some reference elements (not affected by previous matrix transformations)
    DrawCircle3D( { x => 0, y => 0, z => 0 }, $earthOrbitRadius, { x => 1, y => 0, z => 0 }, 90.0, Fade( RED(), 0.5 ) );
    DrawGrid( 20, 1.0 );
    EndMode3D();
    DrawText( 'EARTH ORBITING AROUND THE SUN!', 400, 10, 20, MAROON() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
