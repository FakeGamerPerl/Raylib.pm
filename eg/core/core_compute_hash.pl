use v5.40;
use blib;
use Affix  qw[:all];
use Raylib qw[:all];

# Based on raylib [core] example - compute hash
# https://github.com/raysan5/raylib/blob/master/examples/core/core_compute_hash.c
# NOTE: original uses raygui; this port uses plain raylib drawing.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - compute hash' );
my $textInput       = 'The quick brown fox jumps over the lazy dog.';
my $textBoxEditMode = 0;
my $hashCRC32       = 0;
my ( $hashMD5, $hashSHA1, $hashSHA256, $base64Text ) = ( '', '', '', '' );

sub hex_text_from_uint_ptr {
    my ( $ptr, $count ) = @_;
    return '00000000' unless $ptr && $count > 0;
    my $arr = Affix::cast( $ptr, Affix::Array( [ Affix::UInt(), $count ] ) );
    return join '', map { sprintf '%08X', $_ } @$arr[ 0 .. $count - 1 ];
}
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $mouse = GetMousePosition();
    my $box   = { x => 40, y => 64, width => 720, height => 32 };
    if ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) ) { $textBoxEditMode = CheckCollisionPointRec( $mouse, $box ) ? 1 : 0; }
    if ($textBoxEditMode) {
        my $k = GetCharPressed();
        while ( $k > 0 ) { $textInput .= chr($k) if $k >= 32 && $k <= 126 && length($textInput) < 95; $k = GetCharPressed(); }
        chop $textInput if IsKeyPressed(KEY_BACKSPACE) && length($textInput);
    }
    my $btn     = { x => 40, y => 104, width => 720, height => 32 };
    my $compute = CheckCollisionPointRec( $mouse, $btn ) && IsMouseButtonReleased(MOUSE_BUTTON_LEFT);
    if ($compute) {
        my $len     = length($textInput);
        my $outSize = Affix::malloc( Affix::sizeof( Affix::Int() ) );
        my $outC    = Affix::cast( $outSize, Affix::Int() );
        $outC       = 0;
        $hashCRC32  = ComputeCRC32( $textInput, $len );
        $hashMD5    = hex_text_from_uint_ptr( ComputeMD5( $textInput, $len ),    4 );
        $hashSHA1   = hex_text_from_uint_ptr( ComputeSHA1( $textInput, $len ),   5 );
        $hashSHA256 = hex_text_from_uint_ptr( ComputeSHA256( $textInput, $len ), 8 );
        my $b64 = EncodeDataBase64( $textInput, $len, $outSize );
        $base64Text = $b64 // '';
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'INPUT DATA (TEXT):', 40, 26, 20, DARKGRAY() );
    DrawRectangleRec( $box, LIGHTGRAY() );
    DrawRectangleLinesEx( $box, 1, $textBoxEditMode ? RED() : GRAY() );
    DrawText( $textInput, 48, 72, 20, MAROON() );
    DrawRectangleRec( $btn, CheckCollisionPointRec( $mouse, $btn ) ? SKYBLUE() : LIGHTGRAY() );
    DrawRectangleLinesEx( $btn, 1, GRAY() );
    DrawText( 'COMPUTE INPUT DATA HASHES',                    260, 110, 20, DARKGRAY() );
    DrawText( 'INPUT DATA HASH VALUES:',                      40,  160, 20, DARKGRAY() );
    DrawText( sprintf( 'CRC32 [32 bit]:  %08X', $hashCRC32 ), 40,  200, 20, DARKGRAY() );
    DrawText( "MD5 [128 bit]:   $hashMD5",                    40,  236, 20, DARKGRAY() );
    DrawText( "SHA1 [160 bit]:  $hashSHA1",                   40,  272, 20, DARKGRAY() );
    DrawText( "SHA256 [256 bit]:",                            40,  308, 20, DARKGRAY() );
    DrawText( $hashSHA256,                                    40,  332, 20, DARKGRAY() );
    DrawText( 'BASE64 ENCODING:',                             40,  380, 20, DARKGRAY() );
    DrawText( substr( $base64Text, 0, 90 ),                   40,  404, 20, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
