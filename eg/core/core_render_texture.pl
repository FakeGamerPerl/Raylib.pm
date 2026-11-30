use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - render texture
# https://github.com/raysan5/raylib/blob/master/examples/core/core_render_texture.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - render texture' );
my $renderTextureWidth  = 300;
my $renderTextureHeight = 300;
my $target              = LoadRenderTexture( $renderTextureWidth, $renderTextureHeight );
my $ballPosition        = { x => $renderTextureWidth / 2.0, y => $renderTextureHeight / 2.0 };
my $ballSpeed           = { x => 5.0, y => 4.0 };
my $ballRadius          = 20;
my $rotation            = 0.0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $ballPosition->{x} += $ballSpeed->{x};
    $ballPosition->{y} += $ballSpeed->{y};
    $ballSpeed->{x}    *= -1 if $ballPosition->{x} >= ( $renderTextureWidth - $ballRadius )  || $ballPosition->{x} <= $ballRadius;
    $ballSpeed->{y}    *= -1 if $ballPosition->{y} >= ( $renderTextureHeight - $ballRadius ) || $ballPosition->{y} <= $ballRadius;
    $rotation          += 0.5;
    BeginTextureMode($target);
    ClearBackground( SKYBLUE() );
    DrawRectangle( 0, 0, 20, 20, RED() );
    DrawCircleV( $ballPosition, $ballRadius, MAROON() );
    EndTextureMode();
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawTexturePro(
        $target->{texture},
        { x => 0,                  y => 0,                   width => $target->{texture}{width}, height => -$target->{texture}{height} },
        { x => $screenWidth / 2.0, y => $screenHeight / 2.0, width => $target->{texture}{width}, height => $target->{texture}{height} },
        { x => $target->{texture}{width} / 2.0, y => $target->{texture}{height} / 2.0 },
        $rotation,
        WHITE()
    );
    DrawText( 'DRAWING BOUNCING BALL INSIDE RENDER TEXTURE!', 10, $screenHeight - 40, 20, BLACK() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
UnloadRenderTexture($target);
CloseWindow();
