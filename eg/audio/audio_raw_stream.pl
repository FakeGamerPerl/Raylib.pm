use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [audio] example - raw stream
# https://github.com/raysan5/raylib/blob/master/examples/audio/audio_raw_stream.c
require Affix;
my $BUFFER_SIZE  = 4096;
my $SAMPLE_RATE  = 44100;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [audio] example - raw stream' );
InitAudioDevice();
SetAudioStreamBufferSizeDefault($BUFFER_SIZE);
my $bufferPtr = Affix::calloc( $BUFFER_SIZE, Affix::sizeof( Affix::Float() ) );
my $buffer    = Affix::cast( $bufferPtr, Affix::Array( [ Affix::Float(), $BUFFER_SIZE ] ) );
my $stream    = LoadAudioStream( $SAMPLE_RATE, 32, 1 );
my $pan       = 0.0;
SetAudioStreamPan( $stream, $pan );
PlayAudioStream($stream);
my $sineFrequency    = 440;
my $newSineFrequency = 440;
my $sineIndex        = 0;
my $sineStartTime    = 0.0;
my $tau              = 2 * PI();
SetTargetFPS(30);

until ( WindowShouldClose() ) {
    if ( IsKeyDown(KEY_UP) ) {
        $newSineFrequency += 10;
        $newSineFrequency = 12500 if $newSineFrequency > 12500;
    }
    if ( IsKeyDown(KEY_DOWN) ) {
        $newSineFrequency -= 10;
        $newSineFrequency = 20 if $newSineFrequency < 20;
    }
    if ( IsKeyDown(KEY_LEFT) ) {
        $pan -= 0.01;
        $pan = -1.0 if $pan < -1.0;
        SetAudioStreamPan( $stream, $pan );
    }
    if ( IsKeyDown(KEY_RIGHT) ) {
        $pan += 0.01;
        $pan = 1.0 if $pan > 1.0;
        SetAudioStreamPan( $stream, $pan );
    }
    if ( IsAudioStreamProcessed($stream) ) {
        for my $i ( 0 .. $BUFFER_SIZE - 1 ) {
            my $wavelength = int( $SAMPLE_RATE / $sineFrequency );
            $buffer->[$i] = sin( $tau * $sineIndex / $wavelength );
            $sineIndex++;
            if ( $sineIndex >= $wavelength ) {
                $sineFrequency = $newSineFrequency;
                $sineIndex     = 0;
                $sineStartTime = GetTime();
            }
        }
        UpdateAudioStream( $stream, $bufferPtr, $BUFFER_SIZE );
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( sprintf( 'sine frequency: %i', $sineFrequency ), $screenWidth - 220, 10, 20, RED() );
    DrawText( sprintf( 'pan: %.2f', $pan ),                    $screenWidth - 220, 30, 20, RED() );
    DrawText( 'Up/down to change frequency',                   10,                 10, 20, DARKGRAY() );
    DrawText( 'Left/right to pan',                             10,                 30, 20, DARKGRAY() );
    my $windowStart = int( ( GetTime() - $sineStartTime ) * $SAMPLE_RATE );
    my $windowSize  = int( $SAMPLE_RATE / 10 );
    my $wavelength  = int( $SAMPLE_RATE / $sineFrequency );

    for my $i ( 0 .. $screenWidth - 1 ) {
        my $t0 = $windowStart + int( $i * $windowSize / $screenWidth );
        my $t1 = $windowStart + int( ( $i + 1 ) * $windowSize / $screenWidth );
        DrawLineV( { x => $i, y => 250 + 50 * sin( $tau * $t0 / $wavelength ) },
            { x => $i + 1, y => 250 + 50 * sin( $tau * $t1 / $wavelength ) }, RED() );
    }
    EndDrawing();
}
UnloadAudioStream($stream);
CloseAudioDevice();
CloseWindow();
