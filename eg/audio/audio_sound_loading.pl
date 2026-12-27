use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [audio] example - sound loading
# https://github.com/raysan5/raylib/blob/master/examples/audio/audio_sound_loading.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [audio] example - sound loading' );
InitAudioDevice();
my $fxWav = LoadSound('resources/sound.wav');
my $fxOgg = LoadSound('resources/target.ogg');
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    if ( IsKeyPressed(KEY_SPACE) ) { PlaySound($fxWav) }
    if ( IsKeyPressed(KEY_ENTER) ) { PlaySound($fxOgg) }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Press SPACE to PLAY the WAV sound!', 200, 180, 20, LIGHTGRAY() );
    DrawText( 'Press ENTER to PLAY the OGG sound!', 200, 220, 20, LIGHTGRAY() );
    EndDrawing();
}
UnloadSound($fxWav);
UnloadSound($fxOgg);
CloseAudioDevice();
CloseWindow();
