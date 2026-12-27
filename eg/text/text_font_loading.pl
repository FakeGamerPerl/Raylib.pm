use v5.40;
use utf8;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - font loading
# https://github.com/raysan5/raylib/blob/master/examples/text/text_font_loading.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - font loading' );

# Define characters to draw (raylib supports UTF-8 encoding)
my $msg = q{!"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHI
JKLMNOPQRSTUVWXYZ[\]^_`abcdefghijklm
nopqrstuvwxyz{|}~¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒ
ÓÔÕÖ×ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîïðñòóôõö
÷øùúûüýþÿ};

# NOTE: Textures/Fonts MUST be loaded after Window initialization (OpenGL context is required)
my $fontBm  = LoadFont('resources/pixantiqua.fnt');                       # Requires "resources/pixantiqua.png"
my $fontTtf = LoadFontEx( 'resources/pixantiqua.ttf', 32, undef, 250 );
SetTextLineSpacing(16);
my $useTtf = 0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $useTtf = IsKeyDown(KEY_SPACE) ? 1 : 0;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Hold SPACE to use TTF generated font', 20, 20, 20, LIGHTGRAY() );
    if ( !$useTtf ) {
        DrawTextEx( $fontBm, $msg, { x => 20.0, y => 100.0 }, $fontBm->{baseSize}, 2, MAROON() );
        DrawText( 'Using BMFont (Angelcode) imported', 20, GetScreenHeight() - 30, 20, GRAY() );
    }
    else {
        DrawTextEx( $fontTtf, $msg, { x => 20.0, y => 100.0 }, $fontTtf->{baseSize}, 2, LIME() );
        DrawText( 'Using TTF font generated', 20, GetScreenHeight() - 30, 20, GRAY() );
    }
    EndDrawing();
}

# NOTE: UnloadFont is omitted: Affix copies the Font pointer fields, so unloading is unsafe here.
CloseWindow();
