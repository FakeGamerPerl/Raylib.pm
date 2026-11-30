use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - vr simulator
# https://github.com/raysan5/raylib/blob/master/examples/core/core_vr_simulator.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - vr simulator' );
my $device = {
    hResolution            => 2160,
    vResolution            => 1200,
    hScreenSize            => 0.133793,
    vScreenSize            => 0.0669,
    eyeToScreenDistance    => 0.041,
    lensSeparationDistance => 0.07,
    interpupillaryDistance => 0.07,
    lensDistortionValues   => [ 1.0,    0.22,  0.24,  0.0 ],
    chromaAbCorrection     => [ 0.996, -0.004, 1.014, 0.0 ]
};
my $config      = LoadVrStereoConfig($device);
my $glslVersion = 330;

# Simple heuristic like upstream: desktop defaults to 330. Resources exist for 100/120/330.
my $distortion = LoadShader( undef, "resources/shaders/glsl${glslVersion}/distortion.fs" );

sub _shader_floats ( $values, $uniformType ) {
    my @vals;
    if ( ref($values) eq 'ARRAY' ) {
        @vals = @$values;
    }
    else {
        my $n
            = ( $uniformType == SHADER_UNIFORM_VEC2() ) ? 2 :
            ( $uniformType == SHADER_UNIFORM_VEC4() )   ? 4 :
            ( $uniformType == SHADER_UNIFORM_FLOAT() )  ? 1 :
            4;
        for my $i ( 0 .. $n - 1 ) {
            my $v = eval { $values->[$i] };
            $v = eval { $values->{$i} } if !defined $v;
            push @vals, defined($v) ? ( 0 + $v ) : 0;
        }
    }
    return map { 0 + $_ } @vals;
}

sub _set_shader_floats ( $shader, $name, $values, $uniformType ) {
    require Affix;
    my $loc = GetShaderLocation( $shader, $name );
    return if $loc < 0;
    my @vals = _shader_floats( $values, $uniformType );
    my $n    = scalar @vals;
    return if $n == 0;
    my $buf = Affix::malloc( Affix::sizeof( Affix::Float() ) * $n );
    my $arr = Affix::cast( $buf, Affix::Array( [ Affix::Float(), $n ] ) );
    $arr->[$_] = $vals[$_] for 0 .. $n - 1;
    SetShaderValue( $shader, $loc, $buf, $uniformType );
}

# Update distortion shader with lens and distortion-scale parameters
_set_shader_floats( $distortion, 'leftLensCenter',    $config->{leftLensCenter},       SHADER_UNIFORM_VEC2() );
_set_shader_floats( $distortion, 'rightLensCenter',   $config->{rightLensCenter},      SHADER_UNIFORM_VEC2() );
_set_shader_floats( $distortion, 'leftScreenCenter',  $config->{leftScreenCenter},     SHADER_UNIFORM_VEC2() );
_set_shader_floats( $distortion, 'rightScreenCenter', $config->{rightScreenCenter},    SHADER_UNIFORM_VEC2() );
_set_shader_floats( $distortion, 'scale',             $config->{scale},                SHADER_UNIFORM_VEC2() );
_set_shader_floats( $distortion, 'scaleIn',           $config->{scaleIn},              SHADER_UNIFORM_VEC2() );
_set_shader_floats( $distortion, 'deviceWarpParam',   $device->{lensDistortionValues}, SHADER_UNIFORM_VEC4() );
_set_shader_floats( $distortion, 'chromaAbParam',     $device->{chromaAbCorrection},   SHADER_UNIFORM_VEC4() );

# Debug: show config values once to diagnose black/white output
for my $k (qw(leftLensCenter rightLensCenter leftScreenCenter rightScreenCenter scale scaleIn)) {
    my @v = _shader_floats( $config->{$k}, SHADER_UNIFORM_VEC2() );
    printf STDERR "VR cfg %-18s = [%.6f, %.6f]\n", $k, @v;
}
my $target    = LoadRenderTexture( $device->{hResolution}, $device->{vResolution} );
my $sourceRec = { x => 0, y => 0, width => $target->{texture}{width}, height => -$target->{texture}{height} };
my $destRec   = { x => 0, y => 0, width => GetScreenWidth(), height => GetScreenHeight() };
my $camera    = {
    position   => { x => 5, y => 2, z => 5 },
    target     => { x => 0, y => 2, z => 0 },
    up         => { x => 0, y => 1, z => 0 },
    fovy       => 60,
    projection => CAMERA_PERSPECTIVE()
};
my $cubePosition = { x => 0, y => 0, z => 0 };
DisableCursor();
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    UpdateCamera( $camera, CAMERA_FIRST_PERSON() );
    BeginTextureMode($target);
    ClearBackground( RAYWHITE() );
    BeginVrStereoMode($config);
    BeginMode3D($camera);
    DrawCube( $cubePosition, 2.0, 2.0, 2.0, RED() );
    DrawCubeWires( $cubePosition, 2.0, 2.0, 2.0, MAROON() );
    DrawGrid( 40, 1.0 );
    EndMode3D();
    EndVrStereoMode();
    EndTextureMode();
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginShaderMode($distortion);
    DrawTexturePro( $target->{texture}, $sourceRec, $destRec, { x => 0, y => 0 }, 0.0, WHITE() );
    EndShaderMode();
    DrawFPS( 10, 10 );
    EndDrawing();
}
UnloadVrStereoConfig($config);
UnloadRenderTexture($target);
UnloadShader($distortion);
CloseWindow();
