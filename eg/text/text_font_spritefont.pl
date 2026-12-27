use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - font spritefont
# https://github.com/raysan5/raylib/blob/master/examples/text/text_font_spritefont.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - font spritefont' );
my $msg1          = 'THIS IS a custom SPRITE FONT...';
my $msg2          = '...and this is ANOTHER CUSTOM font...';
my $msg3          = '...and a THIRD one! GREAT! :D';
my $font1         = LoadFont('resources/custom_mecha.png');
my $font2         = LoadFont('resources/custom_alagard.png');
my $font3         = LoadFont('resources/custom_jupiter_crash.png');
my $fontPosition1 = {
    x => $screenWidth / 2.0 - MeasureTextEx( $font1, $msg1, $font1->{baseSize}, -3 )->{x} / 2,
    y => $screenHeight / 2.0 - $font1->{baseSize} / 2.0 - 80.0
};
my $fontPosition2 = {
    x => $screenWidth / 2.0 - MeasureTextEx( $font2, $msg2, $font2->{baseSize}, -2.0 )->{x} / 2.0,
    y => $screenHeight / 2.0 - $font2->{baseSize} / 2.0 - 10.0
};
my $fontPosition3 = {
    x => $screenWidth / 2.0 - MeasureTextEx( $font3, $msg3, $font3->{baseSize}, 2.0 )->{x} / 2.0,
    y => $screenHeight / 2.0 - $font3->{baseSize} / 2.0 + 50.0
};
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawTextEx( $font1, $msg1, $fontPosition1, $font1->{baseSize}, -3, WHITE() );
    DrawTextEx( $font2, $msg2, $fontPosition2, $font2->{baseSize}, -2, WHITE() );
    DrawTextEx( $font3, $msg3, $fontPosition3, $font3->{baseSize},  2, WHITE() );
    EndDrawing();
}

# NOTE: UnloadFont is omitted: Affix copies the Font pointer fields, so unloading is unsafe here.
CloseWindow();
