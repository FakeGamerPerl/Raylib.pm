use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 2d camera split screen
# https://github.com/raysan5/raylib/blob/master/examples/core/core_2d_camera_split_screen.c
my $PLAYER_SIZE  = 40;
my $screenWidth  = 800;
my $screenHeight = 440;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 2d camera split screen' );
my $player1 = { x      => 200, y => 200, width => $PLAYER_SIZE, height => $PLAYER_SIZE };
my $player2 = { x      => 250, y => 200, width => $PLAYER_SIZE, height => $PLAYER_SIZE };
my $camera1 = { target => { x => $player1->{x}, y => $player1->{y} }, offset => { x => 200, y => 200 }, rotation => 0, zoom => 1 };
my $camera2 = { target => { x => $player2->{x}, y => $player2->{y} }, offset => { x => 200, y => 200 }, rotation => 0, zoom => 1 };
my $rt1     = LoadRenderTexture( int( $screenWidth / 2 ), $screenHeight );
my $rt2     = LoadRenderTexture( int( $screenWidth / 2 ), $screenHeight );
my $split   = { x => 0, y => 0, width => $rt1->{texture}{width}, height => -$rt1->{texture}{height} };
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $player1->{y} += 3 if IsKeyDown(KEY_S);
    $player1->{y} -= 3 if IsKeyDown(KEY_W);
    $player1->{x} += 3 if IsKeyDown(KEY_D);
    $player1->{x} -= 3 if IsKeyDown(KEY_A);
    $player2->{y} -= 3 if IsKeyDown(KEY_UP);
    $player2->{y} += 3 if IsKeyDown(KEY_DOWN);
    $player2->{x} += 3 if IsKeyDown(KEY_RIGHT);
    $player2->{x} -= 3 if IsKeyDown(KEY_LEFT);
    $camera1->{target} = { x => $player1->{x}, y => $player1->{y} };
    $camera2->{target} = { x => $player2->{x}, y => $player2->{y} };

    for my $cfg ( [ $rt1, $camera1, 'PLAYER1: W/S/A/D to move', MAROON() ], [ $rt2, $camera2, 'PLAYER2: UP/DOWN/LEFT/RIGHT to move', DARKBLUE() ] ) {
        my ( $rt, $cam, $label, $color ) = @$cfg;
        BeginTextureMode($rt);
        ClearBackground( RAYWHITE() );
        BeginMode2D($cam);
        for ( my $i = 0; $i < int( $screenWidth / $PLAYER_SIZE ) + 1; $i++ ) {
            DrawLineV( { x => $PLAYER_SIZE * $i, y => 0 }, { x => $PLAYER_SIZE * $i, y => $screenHeight }, LIGHTGRAY() );
        }
        for ( my $i = 0; $i < int( $screenHeight / $PLAYER_SIZE ) + 1; $i++ ) {
            DrawLineV( { x => 0, y => $PLAYER_SIZE * $i }, { x => $screenWidth, y => $PLAYER_SIZE * $i }, LIGHTGRAY() );
        }
        for ( my $i = 0; $i < int( $screenWidth / $PLAYER_SIZE ); $i++ ) {
            for ( my $j = 0; $j < int( $screenHeight / $PLAYER_SIZE ); $j++ ) {
                DrawText( "[$i,$j]", 10 + $PLAYER_SIZE * $i, 15 + $PLAYER_SIZE * $j, 10, LIGHTGRAY() );
            }
        }
        DrawRectangleRec( $player1, RED() );
        DrawRectangleRec( $player2, BLUE() );
        EndMode2D();
        DrawRectangle( 0, 0, int( $screenWidth / 2 ), 30, Fade( RAYWHITE(), 0.6 ) );
        DrawText( $label, 10, 10, 10, $color );
        EndTextureMode();
    }
    BeginDrawing();
    ClearBackground( BLACK() );
    DrawTextureRec( $rt1->{texture}, $split, { x => 0, y => 0 }, WHITE() );
    DrawTextureRec( $rt2->{texture}, $split, { x => $screenWidth / 2.0, y => 0 }, WHITE() );
    DrawRectangle( int( $screenWidth / 2 ) - 2, 0, 4, $screenHeight, LIGHTGRAY() );
    EndDrawing();
}
UnloadRenderTexture($rt1);
UnloadRenderTexture($rt2);
CloseWindow();
