use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [audio] example - sound positioning
# https://github.com/raysan5/raylib/blob/master/examples/audio/audio_sound_positioning.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [audio] example - sound positioning' );
InitAudioDevice();
my $sound  = LoadSound('resources/coin.wav');
my $camera = {
    position   => { x => 0, y => 5, z => 5 },
    target     => { x => 0, y => 0, z => 0 },
    up         => { x => 0, y => 1, z => 0 },
    fovy       => 60,
    projection => CAMERA_PERSPECTIVE()
};
DisableCursor();

sub clamp_value ( $value, $min, $max ) {
    return $min if $value < $min;
    return $max if $value > $max;
    return $value;
}

# Set sound 3D position using the listener camera
sub set_sound_position ( $listener, $sound, $position, $maxDist ) {
    my $direction = Vector3Subtract( $position, $listener->{position} );
    my $distance  = Vector3Length($direction);

    # Logarithmic distance attenuation, clamped to [0..1]
    my $attenuation = 1.0 / ( 1.0 + $distance / $maxDist );
    $attenuation = clamp_value( $attenuation, 0.0, 1.0 );

    # Normalized vectors for spatial positioning
    my $normalizedDirection = Vector3Normalize($direction);
    my $forward             = Vector3Normalize( Vector3Subtract( $listener->{target}, $listener->{position} ) );
    my $right               = Vector3Normalize( Vector3CrossProduct( $forward, $listener->{up} ) );

    # Reduce volume for sounds behind the listener
    my $dotProduct = Vector3DotProduct( $forward, $normalizedDirection );
    $attenuation *= ( 1.0 + $dotProduct * 0.5 ) if $dotProduct < 0.0;
    my $pan = Vector3DotProduct( $normalizedDirection, $right );
    SetSoundVolume( $sound, $attenuation );
    SetSoundPan( $sound, $pan );
}
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    UpdateCamera( $camera, CAMERA_FREE() );
    my $th        = GetTime();
    my $spherePos = { x => 5.0 * cos($th), y => 0.0, z => 5.0 * sin($th) };
    set_sound_position( $camera, $sound, $spherePos, 1.0 );
    PlaySound($sound) unless IsSoundPlaying($sound);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    DrawGrid( 10, 2 );
    DrawSphere( $spherePos, 0.5, RED() );
    EndMode3D();
    EndDrawing();
}
UnloadSound($sound);
CloseAudioDevice();
CloseWindow();
