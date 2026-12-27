use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - sprite fonts
# https://github.com/raysan5/raylib/blob/master/examples/text/text_sprite_fonts.c
use constant MAX_FONTS => 8;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - sprite fonts' );
my @fontPaths = (
    'resources/sprite_fonts/alagard.png',    'resources/sprite_fonts/pixelplay.png',
    'resources/sprite_fonts/mecha.png',      'resources/sprite_fonts/setback.png',
    'resources/sprite_fonts/romulus.png',    'resources/sprite_fonts/pixantiqua.png',
    'resources/sprite_fonts/alpha_beta.png', 'resources/sprite_fonts/jupiter_crash.png'
);
my @fonts    = map { LoadFont($_) } @fontPaths;
my @messages = (
    'ALAGARD FONT designed by Hewett Tsoi',
    'PIXELPLAY FONT designed by Aleksander Shevchuk',
    'MECHA FONT designed by Captain Falcon',
    'SETBACK FONT designed by Brian Kent (AEnigma)',
    'ROMULUS FONT designed by Hewett Tsoi',
    'PIXANTIQUA FONT designed by Gerhard Grossmann',
    'ALPHA_BETA FONT designed by Brian Kent (AEnigma)',
    'JUPITER_CRASH FONT designed by Brian Kent (AEnigma)'
);
my @spacings = ( 2, 4, 8, 4, 3, 4, 4, 1 );
my @colors   = ( MAROON(), ORANGE(), DARKGREEN(), DARKBLUE(), DARKPURPLE(), LIME(), GOLD(), RED() );
my @positions;

for my $i ( 0 .. MAX_FONTS() - 1 ) {
    push @positions,
        {
        x => $screenWidth / 2.0 - MeasureTextEx( $fonts[$i], $messages[$i], $fonts[$i]{baseSize} * 2.0, $spacings[$i] )->{x} / 2.0,
        y => 60.0 + $fonts[$i]{baseSize} + 45.0 * $i
        };
}
$positions[3]{y} += 8;
$positions[4]{y} += 2;
$positions[7]{y} -= 8;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'free sprite fonts included with raylib', 220, 20, 20, DARKGRAY() );
    DrawLine( 220, 50, 600, 50, DARKGRAY() );
    for my $i ( 0 .. MAX_FONTS() - 1 ) {
        DrawTextEx( $fonts[$i], $messages[$i], $positions[$i], $fonts[$i]{baseSize} * 2.0, $spacings[$i], $colors[$i] );
    }
    EndDrawing();
}

# NOTE: UnloadFont is omitted: Affix copies the Font pointer fields, so unloading is unsafe here.
CloseWindow();
