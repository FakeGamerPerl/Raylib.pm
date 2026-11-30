use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - logo raylib anim
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_logo_raylib_anim.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - logo raylib anim' );
my $logoPositionX      = int( $screenWidth / 2 - 128 );
my $logoPositionY      = int( $screenHeight / 2 - 128 );
my $framesCounter      = 0;
my $lettersCount       = 0;
my $topSideRecWidth    = 16;
my $leftSideRecHeight  = 16;
my $bottomSideRecWidth = 16;
my $rightSideRecHeight = 16;
my $state              = 0;
my $alpha              = 1.0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    if ( $state == 0 ) {
        $framesCounter++;
        if ( $framesCounter == 120 ) { $state = 1; $framesCounter = 0; }
    }
    elsif ( $state == 1 ) {
        $topSideRecWidth   += 4;
        $leftSideRecHeight += 4;
        $state = 2 if $topSideRecWidth == 256;
    }
    elsif ( $state == 2 ) {
        $bottomSideRecWidth += 4;
        $rightSideRecHeight += 4;
        $state = 3 if $bottomSideRecWidth == 256;
    }
    elsif ( $state == 3 ) {
        $framesCounter++;
        if ( int( $framesCounter / 12 ) ) { $lettersCount++; $framesCounter = 0; }
        if ( $lettersCount >= 10 ) {
            $alpha -= 0.02;
            if ( $alpha <= 0.0 ) { $alpha = 0.0; $state = 4; }
        }
    }
    elsif ( $state == 4 ) {
        if ( IsKeyPressed(KEY_R) ) {
            $framesCounter      = 0;
            $lettersCount       = 0;
            $topSideRecWidth    = 16;
            $leftSideRecHeight  = 16;
            $bottomSideRecWidth = 16;
            $rightSideRecHeight = 16;
            $alpha              = 1.0;
            $state              = 0;
        }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ( $state == 0 ) {
        DrawRectangle( $logoPositionX, $logoPositionY, 16, 16, BLACK() ) if int( $framesCounter / 15 ) % 2;
    }
    elsif ( $state == 1 ) {
        DrawRectangle( $logoPositionX, $logoPositionY, $topSideRecWidth, 16,                 BLACK() );
        DrawRectangle( $logoPositionX, $logoPositionY, 16,               $leftSideRecHeight, BLACK() );
    }
    elsif ( $state == 2 ) {
        DrawRectangle( $logoPositionX,       $logoPositionY,       $topSideRecWidth,    16,                  BLACK() );
        DrawRectangle( $logoPositionX,       $logoPositionY,       16,                  $leftSideRecHeight,  BLACK() );
        DrawRectangle( $logoPositionX + 240, $logoPositionY,       16,                  $rightSideRecHeight, BLACK() );
        DrawRectangle( $logoPositionX,       $logoPositionY + 240, $bottomSideRecWidth, 16,                  BLACK() );
    }
    elsif ( $state == 3 ) {
        DrawRectangle( $logoPositionX,       $logoPositionY,       $topSideRecWidth,    16,                       Fade( BLACK(), $alpha ) );
        DrawRectangle( $logoPositionX,       $logoPositionY + 16,  16,                  $leftSideRecHeight - 32,  Fade( BLACK(), $alpha ) );
        DrawRectangle( $logoPositionX + 240, $logoPositionY + 16,  16,                  $rightSideRecHeight - 32, Fade( BLACK(), $alpha ) );
        DrawRectangle( $logoPositionX,       $logoPositionY + 240, $bottomSideRecWidth, 16,                       Fade( BLACK(), $alpha ) );
        DrawRectangle( int( GetScreenWidth() / 2 - 112 ), int( GetScreenHeight() / 2 - 112 ), 224, 224,           Fade( RAYWHITE(), $alpha ) );
        DrawText(
            substr( 'raylib', 0, $lettersCount ),
            int( GetScreenWidth() / 2 - 44 ),
            int( GetScreenHeight() / 2 + 48 ),
            50, Fade( BLACK(), $alpha )
        );
    }
    elsif ( $state == 4 ) {
        DrawText( '[R] REPLAY', 340, 200, 20, GRAY() );
    }
    EndDrawing();
}
CloseWindow();
