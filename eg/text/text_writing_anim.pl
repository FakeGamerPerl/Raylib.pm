use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [text] example - writing anim
# https://github.com/raysan5/raylib/blob/master/examples/text/text_writing_anim.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - writing anim' );
my $message       = "This sample illustrates a text writing\nanimation effect! Check it out! ;)";
my $framesCounter = 0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ( IsKeyDown(KEY_SPACE) ) { $framesCounter += 8 }
    else                        { $framesCounter++ }
    $framesCounter = 0 if IsKeyPressed(KEY_ENTER);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( TextSubtext( $message, 0, int( $framesCounter / 10 ) ), 210, 160, 20, MAROON() );
    DrawText( 'PRESS [ENTER] to RESTART!',                            240, 260, 20, LIGHTGRAY() );
    DrawText( 'HOLD [SPACE] to SPEED UP!',                            239, 300, 20, LIGHTGRAY() );
    EndDrawing();
}
CloseWindow();
