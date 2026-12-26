use v5.40;
use blib;
use Affix  qw[:all];
use Raylib qw[:all];

# Based on raylib [core] example - compute hash
# https://github.com/raysan5/raylib/blob/master/examples/core/core_compute_hash.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - compute hash' );
my $textInput        = 'The quick brown fox jumps over the lazy dog.';
my $textBoxEditMode  = 0;
my $btnComputeHashes = 0;
my $hashCRC32        = 0;
my $hashCRCText      = '00000000';
my ( $hashMD5, $hashSHA1, $hashSHA256, $base64Text ) = ( '', '', '', '' );

sub hex_text_from_uint_ptr ( $ptr, $count ) {
    return '00000000' unless $ptr && $count > 0;
    my $arr = Affix::cast( $ptr, Affix::Array( [ Affix::UInt(), $count ] ) );
    return join '', map { sprintf '%08X', $_ } @$arr[ 0 .. $count - 1 ];
}
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ($btnComputeHashes) {
        my $len     = length($textInput);
        my $outSize = Affix::malloc( Affix::sizeof( Affix::Int() ) );
        my $outC    = Affix::cast( $outSize, Affix::Int() );
        $outC        = 0;
        $hashCRC32   = ComputeCRC32( $textInput, $len );
        $hashCRCText = sprintf '%08X', $hashCRC32;
        $hashMD5     = hex_text_from_uint_ptr( ComputeMD5( $textInput, $len ),    4 );
        $hashSHA1    = hex_text_from_uint_ptr( ComputeSHA1( $textInput, $len ),   5 );
        $hashSHA256  = hex_text_from_uint_ptr( ComputeSHA256( $textInput, $len ), 8 );
        my $b64 = EncodeDataBase64( $textInput, $len, $outSize );
        $base64Text = $b64 // '';
    }
    #
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    #
    GuiSetStyle( DEFAULT(), TEXT_SIZE(),    20 );
    GuiSetStyle( DEFAULT(), TEXT_SPACING(), 2 );
    GuiLabel( { x => 40, y => 26, width => 720, height => 32 }, 'INPUT DATA (TEXT):' );
    GuiSetStyle( DEFAULT(), TEXT_SPACING(), 1 );
    GuiSetStyle( DEFAULT(), TEXT_SIZE(),    10 );
    #
    if ( GuiTextBox( { x => 40, y => 64, width => 720, height => 32 }, $textInput, 95, $textBoxEditMode ) ) {
        $textBoxEditMode = !$textBoxEditMode;
    }
    $btnComputeHashes = GuiButton( { x => 40, y => 64 + 40, width => 720, height => 32 }, 'COMPUTE INPUT DATA HASHES' );
    #
    GuiSetStyle( DEFAULT(), TEXT_SIZE(),    20 );
    GuiSetStyle( DEFAULT(), TEXT_SPACING(), 2 );
    GuiLabel( { x => 40, y => 160, width => 720, height => 32 }, 'INPUT DATA HASH VALUES:' );
    GuiSetStyle( DEFAULT(), TEXT_SPACING(), 1 );
    GuiSetStyle( DEFAULT(), TEXT_SIZE(),    10 );
    #
    GuiSetStyle( TEXTBOX(), TEXT_READONLY(), 1 );
    GuiLabel( { x => 40, y => 200, width => 120, height => 32 }, 'CRC32 [32 bit]:' );
    GuiTextBox( { x => 40 + 120, y => 200, width => 720 - 120, height => 32 }, $hashCRCText, 120, 0 );
    GuiLabel( { x => 40, y => 200 + 36, width => 120, height => 32 }, 'MD5 [128 bit]:' );
    GuiTextBox( { x => 40 + 120, y => 200 + 36, width => 720 - 120, height => 32 }, $hashMD5, 120, 0 );
    GuiLabel( { x => 40, y => 200 + 36 * 2, width => 120, height => 32 }, 'SHA1 [160 bit]:' );
    GuiTextBox( { x => 40 + 120, y => 200 + 36 * 2, width => 720 - 120, height => 32 }, $hashSHA1, 120, 0 );
    GuiLabel( { x => 40, y => 200 + 36 * 3, width => 120, height => 32 }, 'SHA256 [256 bit]:' );
    GuiTextBox( { x => 40 + 120, y => 200 + 36 * 3, width => 720 - 120, height => 32 }, $hashSHA256, 120, 0 );
    #
    GuiSetState( STATE_FOCUSED() );
    GuiLabel( { x => 40, y => 200 + 36 * 5 - 30, width => 320, height => 32 }, 'BONUS - BAS64 ENCODED STRING:' );
    GuiSetState( STATE_NORMAL() );
    GuiLabel( { x => 40, y => 200 + 36 * 5, width => 120, height => 32 }, 'BASE64 ENCODING:' );
    GuiTextBox( { x => 40 + 120, y => 200 + 36 * 5, width => 720 - 120, height => 32 }, $base64Text, 120, 0 );
    GuiSetStyle( TEXTBOX(), TEXT_READONLY(), 0 );
    #
    EndDrawing();
}
CloseWindow();
