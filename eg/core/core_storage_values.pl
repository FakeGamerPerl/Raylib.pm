use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - storage values
# https://github.com/raysan5/raylib/blob/master/examples/core/core_storage_values.c
# NOTE: raylib 6.0 does not expose SaveStorageValue/LoadStorageValue in this binding;
# this port uses a simple local file for the same behavior.
my $STORAGE_DATA_FILE = 'storage.data';
my $screenWidth       = 800;
my $screenHeight      = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - storage values' );
my $score         = 0;
my $hiscore       = 0;
my $framesCounter = 0;

sub save_storage_value {
    my ( $position, $value ) = @_;
    my @data = ( 0, 0 );
    if ( -e $STORAGE_DATA_FILE ) {
        open my $fh, '<:raw', $STORAGE_DATA_FILE or return 0;
        local $/;
        my $buf = <$fh> // '';
        close $fh;
        my @ints = unpack( 'l*', $buf );
        @data = @ints if @ints;
    }
    $data[$position] = int($value);
    open my $fh, '>:raw', $STORAGE_DATA_FILE or return 0;
    print {$fh} pack( 'l*', @data );
    close $fh;
    return 1;
}

sub load_storage_value {
    my ($position) = @_;
    return 0 unless -e $STORAGE_DATA_FILE;
    open my $fh, '<:raw', $STORAGE_DATA_FILE or return 0;
    local $/;
    my $buf = <$fh> // '';
    close $fh;
    my @ints = unpack( 'l*', $buf );
    return int( $ints[$position] // 0 );
}
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ( IsKeyPressed(KEY_R) ) {
        $score   = GetRandomValue( 1000, 2000 );
        $hiscore = GetRandomValue( 2000, 4000 );
    }
    if ( IsKeyPressed(KEY_ENTER) ) {
        save_storage_value( 0, $score );
        save_storage_value( 1, $hiscore );
    }
    elsif ( IsKeyPressed(KEY_SPACE) ) {
        $score   = load_storage_value(0);
        $hiscore = load_storage_value(1);
    }
    $framesCounter++;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( sprintf( 'SCORE: %i', $score ),          280, 130, 40, MAROON() );
    DrawText( sprintf( 'HI-SCORE: %i', $hiscore ),     210, 200, 50, BLACK() );
    DrawText( sprintf( 'frames: %i', $framesCounter ), 10,  10,  20, LIME() );
    DrawText( 'Press R to generate random numbers',    220, 40,  20, LIGHTGRAY() );
    DrawText( 'Press ENTER to SAVE values',            250, 310, 20, LIGHTGRAY() );
    DrawText( 'Press SPACE to LOAD values',            252, 350, 20, LIGHTGRAY() );
    EndDrawing();
}
CloseWindow();
