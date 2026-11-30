use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - scissor test
# https://github.com/raysan5/raylib/blob/master/examples/core/core_scissor_test.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - scissor test' );
my $scissorArea = { x => 0, y => 0, width => 300, height => 300 };
my $scissorMode = 1;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $scissorMode      = !$scissorMode if IsKeyPressed(KEY_S);
    $scissorArea->{x} = GetMouseX() - $scissorArea->{width} / 2;
    $scissorArea->{y} = GetMouseY() - $scissorArea->{height} / 2;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ($scissorMode) {
        BeginScissorMode( int( $scissorArea->{x} ), int( $scissorArea->{y} ), int( $scissorArea->{width} ), int( $scissorArea->{height} ) );
    }
    DrawRectangle( 0, 0, GetScreenWidth(), GetScreenHeight(), RED() );
    DrawText( 'Move the mouse around to reveal this text!', 190, 200, 20, LIGHTGRAY() );
    EndScissorMode() if $scissorMode;
    DrawRectangleLinesEx( $scissorArea, 1, BLACK() );
    DrawText( 'Press S to toggle scissor test', 10, 10, 20, BLACK() );
    EndDrawing();
}
CloseWindow();
