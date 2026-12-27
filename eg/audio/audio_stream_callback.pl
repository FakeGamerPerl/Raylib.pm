use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [audio] example - stream callback
# https://github.com/raysan5/raylib/blob/master/examples/audio/audio_stream_callback.c
# Adapted: generate and update audio in the main thread via IsAudioStreamProcessed/
# UpdateAudioStream. Perl audio callbacks are invoked from raylib's audio thread;
# calling back into the same Perl interpreter concurrently is unsafe.
require Affix;
my $BUFFER_SIZE      = 4096;
my $SAMPLE_RATE      = 44100;
my $screenWidth      = 800;
my $screenHeight     = 450;
my $waveFrequency    = 440;
my $newWaveFrequency = 440;
my $waveIndex        = 0;
my $tau              = 2 * PI();

# Keep the last second of generated audio for the on-screen scope
my @displayBuffer = (0) x $SAMPLE_RATE;

sub fill_wave_buffer ( $kind, $frameCount, $samples ) {
    my $wavelength = int( $SAMPLE_RATE / $waveFrequency );
    $wavelength = 1 if $wavelength < 1;
    my $half = int( $wavelength / 2 );
    for my $i ( 0 .. $frameCount - 1 ) {
        my $value;
        if ( $kind == 0 ) {    # sine
            $value = sin( $tau * $waveIndex / $wavelength );
        }
        elsif ( $kind == 1 ) {    # square
            $value = $waveIndex < $half ? 1.0 : -1.0;
        }
        elsif ( $kind == 2 ) {    # triangle
            $value = $waveIndex < $half ? ( -1 + 2.0 * $waveIndex / $half ) : ( 1 - 2.0 * ( $waveIndex - $half ) / $half );
        }
        else {                    # sawtooth
            $value = -1 + 2.0 * $waveIndex / $wavelength;
        }
        $samples->[$i] = $value;
        $waveIndex++;
        if ( $waveIndex >= $wavelength ) {
            $waveFrequency = $newWaveFrequency;
            $wavelength    = int( $SAMPLE_RATE / $waveFrequency );
            $wavelength    = 1 if $wavelength < 1;
            $half          = int( $wavelength / 2 );
            $waveIndex     = 0;
        }
    }
    if ( $frameCount < $SAMPLE_RATE ) {
        @displayBuffer = ( @displayBuffer[ $frameCount .. $#displayBuffer ], @$samples[ 0 .. $frameCount - 1 ] );
    }
    else {
        @displayBuffer = @$samples[ -$SAMPLE_RATE .. -1 ];
    }
}
my @waveNames = qw(sine square triangle sawtooth);
InitWindow( $screenWidth, $screenHeight, 'raylib [audio] example - stream callback' );
InitAudioDevice();
SetAudioStreamBufferSizeDefault($BUFFER_SIZE);
my $stream = LoadAudioStream( $SAMPLE_RATE, 32, 1 );
PlayAudioStream($stream);
my $chunkPtr     = Affix::calloc( $BUFFER_SIZE, Affix::sizeof( Affix::Float() ) );
my $chunkSamples = Affix::cast( $chunkPtr, Affix::Array( [ Affix::Float(), $BUFFER_SIZE ] ) );
my $waveType     = 0;
SetTargetFPS(30);

until ( WindowShouldClose() ) {
    if ( IsKeyDown(KEY_UP) ) {
        $newWaveFrequency += 10;
        $newWaveFrequency = 12500 if $newWaveFrequency > 12500;
    }
    if ( IsKeyDown(KEY_DOWN) ) {
        $newWaveFrequency -= 10;
        $newWaveFrequency = 20 if $newWaveFrequency < 20;
    }
    if ( IsKeyPressed(KEY_LEFT) )  { $waveType = $waveType == 0 ? 3 : $waveType - 1 }
    if ( IsKeyPressed(KEY_RIGHT) ) { $waveType = ( $waveType + 1 ) % 4 }
    while ( IsAudioStreamProcessed($stream) ) {
        fill_wave_buffer( $waveType, $BUFFER_SIZE, $chunkSamples );
        UpdateAudioStream( $stream, $chunkPtr, $BUFFER_SIZE );
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( sprintf( 'frequency: %i', $newWaveFrequency ),     $screenWidth - 220, 10, 20, RED() );
    DrawText( sprintf( 'wave type: %s', $waveNames[$waveType] ), $screenWidth - 220, 30, 20, RED() );
    DrawText( 'Up/down to change frequency',                     10,                 10, 20, DARKGRAY() );
    DrawText( 'Left/right to change wave type',                  10,                 30, 20, DARKGRAY() );
    my $start = $SAMPLE_RATE - int( $SAMPLE_RATE / 100 );

    for my $i ( 0 .. $screenWidth - 2 ) {
        my $a = int( $start + $i * ( $SAMPLE_RATE / 100 ) / $screenWidth );
        my $b = int( $start + ( $i + 1 ) * ( $SAMPLE_RATE / 100 ) / $screenWidth );
        DrawLineV( { x => $i, y => 250 - 50 * $displayBuffer[$a] }, { x => $i + 1, y => 250 - 50 * $displayBuffer[$b] }, RED() );
    }
    EndDrawing();
}
UnloadAudioStream($stream);
CloseAudioDevice();
CloseWindow();
