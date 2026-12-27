use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [audio] example - music stream
# https://github.com/raysan5/raylib/blob/master/examples/audio/audio_music_stream.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [audio] example - music stream' );
InitAudioDevice();
my $music = LoadMusicStream('resources/country.mp3');
PlayMusicStream($music);
my $timePlayed = 0.0;
my $pause      = 0;
my $pan        = 0.0;
SetMusicPan( $music, $pan );
my $volume = 0.8;
SetMusicVolume( $music, $volume );
SetTargetFPS(30);

until ( WindowShouldClose() ) {
    UpdateMusicStream($music);
    if ( IsKeyPressed(KEY_SPACE) ) {
        StopMusicStream($music);
        PlayMusicStream($music);
    }
    if ( IsKeyPressed(KEY_P) ) {
        $pause = !$pause;
        if   ($pause) { PauseMusicStream($music) }
        else          { ResumeMusicStream($music) }
    }
    if ( IsKeyDown(KEY_LEFT) ) {
        $pan -= 0.05;
        $pan = -1.0 if $pan < -1.0;
        SetMusicPan( $music, $pan );
    }
    elsif ( IsKeyDown(KEY_RIGHT) ) {
        $pan += 0.05;
        $pan = 1.0 if $pan > 1.0;
        SetMusicPan( $music, $pan );
    }
    if ( IsKeyDown(KEY_DOWN) ) {
        $volume -= 0.05;
        $volume = 0.0 if $volume < 0.0;
        SetMusicVolume( $music, $volume );
    }
    elsif ( IsKeyDown(KEY_UP) ) {
        $volume += 0.05;
        $volume = 1.0 if $volume > 1.0;
        SetMusicVolume( $music, $volume );
    }
    my $length = GetMusicTimeLength($music);
    $timePlayed = $length > 0 ? GetMusicTimePlayed($music) / $length : 0.0;
    $timePlayed = 1.0 if $timePlayed > 1.0;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'MUSIC SHOULD BE PLAYING!',   255, 150, 20, LIGHTGRAY() );
    DrawText( 'LEFT-RIGHT for PAN CONTROL', 320, 74,  10, DARKBLUE() );
    DrawRectangle( 300, 100, 200, 12, LIGHTGRAY() );
    DrawRectangleLines( 300, 100, 200, 12, GRAY() );
    DrawRectangle( int( 300 + ( $pan + 1.0 ) / 2.0 * 200 - 5 ), 92,  10,                       28, DARKGRAY() );
    DrawRectangle( 200,                                         200, 400,                      12, LIGHTGRAY() );
    DrawRectangle( 200,                                         200, int( $timePlayed * 400 ), 12, MAROON() );
    DrawRectangleLines( 200, 200, 400, 12, GRAY() );
    DrawText( 'PRESS SPACE TO RESTART MUSIC',  215, 250, 20, LIGHTGRAY() );
    DrawText( 'PRESS P TO PAUSE/RESUME MUSIC', 208, 280, 20, LIGHTGRAY() );
    DrawText( 'UP-DOWN for VOLUME CONTROL',    320, 334, 10, DARKGREEN() );
    DrawRectangle( 300, 360, 200, 12, LIGHTGRAY() );
    DrawRectangleLines( 300, 360, 200, 12, GRAY() );
    DrawRectangle( int( 300 + $volume * 200 - 5 ), 352, 10, 28, DARKGRAY() );
    EndDrawing();
}
UnloadMusicStream($music);
CloseAudioDevice();
CloseWindow();
