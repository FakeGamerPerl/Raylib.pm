use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [audio] example - sound multi
# https://github.com/raysan5/raylib/blob/master/examples/audio/audio_sound_multi.c
my $MAX_SOUNDS   = 10;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [audio] example - sound multi' );
InitAudioDevice();
my @sounds;
$sounds[0] = LoadSound('resources/sound.wav');
$sounds[$_] = LoadSoundAlias( $sounds[0] ) for 1 .. $MAX_SOUNDS - 1;
my $currentSound = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    if ( IsKeyPressed(KEY_SPACE) ) {
        PlaySound( $sounds[$currentSound] );
        $currentSound++;
        $currentSound = 0 if $currentSound >= $MAX_SOUNDS;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Press SPACE to PLAY a WAV sound!', 200, 180, 20, LIGHTGRAY() );
    EndDrawing();
}
UnloadSoundAlias($_) for @sounds[ 1 .. $MAX_SOUNDS - 1 ];
UnloadSound( $sounds[0] );
CloseAudioDevice();
CloseWindow();
