use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - smooth pixelperfect
# https://github.com/raysan5/raylib/blob/master/examples/core/core_smooth_pixelperfect.c
use POSIX qw(floor);
my $screenWidth         = 800;
my $screenHeight        = 450;
my $virtualScreenWidth  = 160;
my $virtualScreenHeight = 90;
my $virtualRatio        = $screenWidth / $virtualScreenWidth;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - smooth pixelperfect' );
my $worldSpaceCamera  = { offset => { x => 0, y => 0 }, target => { x => 0, y => 0 }, rotation => 0, zoom => 1.0 };
my $screenSpaceCamera = { offset => { x => 0, y => 0 }, target => { x => 0, y => 0 }, rotation => 0, zoom => 1.0 };
my $target            = LoadRenderTexture( $virtualScreenWidth, $virtualScreenHeight );
my $rec01             = { x => 70, y => 35, width => 20, height => 20 };
my $rec02             = { x => 90, y => 55, width => 30, height => 10 };
my $rec03             = { x => 80, y => 65, width => 15, height => 25 };
my $sourceRec         = { x => 0,  y => 0,  width => $target->{texture}{width}, height => -$target->{texture}{height} };
my $destRec           = {
    x      => ( $screenWidth - $screenWidth / 1.25 ) / 2,
    y      => ( $screenHeight - $screenHeight / 1.25 ) / 2,
    width  => $screenWidth / 1.25,
    height => $screenHeight / 1.25
};
my $origin   = { x => 0, y => 0 };
my $rotation = 0;
my $smoothOn = 1;
my $overscan = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $rotation += 60.0 * GetFrameTime();
    my $cameraX = sin( GetTime() ) * 50.0 - 10.0;
    my $cameraY = cos( GetTime() ) * 30.0;
    $screenSpaceCamera->{target} = { x => $cameraX, y => $cameraY };
    $worldSpaceCamera->{target}{x} = int( $screenSpaceCamera->{target}{x} );
    $screenSpaceCamera->{target}{x} -= $worldSpaceCamera->{target}{x};
    $screenSpaceCamera->{target}{x} *= $virtualRatio;
    $worldSpaceCamera->{target}{y} = int( $screenSpaceCamera->{target}{y} );
    $screenSpaceCamera->{target}{y} -= $worldSpaceCamera->{target}{y};
    $screenSpaceCamera->{target}{y} *= $virtualRatio;
    $smoothOn = !$smoothOn if IsKeyPressed(KEY_S);
    $overscan = !$overscan if IsKeyPressed(KEY_O);
    $destRec
        = $overscan ?
        { x => -$virtualRatio, y => -$virtualRatio, width => $screenWidth + $virtualRatio * 2, height => $screenHeight + $virtualRatio * 2 } :
        {
        x      => ( $screenWidth - $screenWidth / 1.25 ) / 2,
        y      => ( $screenHeight - $screenHeight / 1.25 ) / 2,
        width  => $screenWidth / 1.25,
        height => $screenHeight / 1.25
        };
    BeginTextureMode($target);
    ClearBackground( RAYWHITE() );
    BeginMode2D($worldSpaceCamera);
    DrawRectanglePro( $rec01, $origin, $rotation,        BLACK() );
    DrawRectanglePro( $rec02, $origin, -$rotation,       RED() );
    DrawRectanglePro( $rec03, $origin, $rotation + 45.0, BLUE() );
    EndMode2D();
    EndTextureMode();
    BeginDrawing();
    ClearBackground( LIGHTGRAY() );

    if ($smoothOn) {
        BeginMode2D($screenSpaceCamera);
        DrawTexturePro( $target->{texture}, $sourceRec, $destRec, $origin, 0.0, WHITE() );
        EndMode2D();
    }
    else {
        DrawTexturePro( $target->{texture}, $sourceRec, $destRec, $origin, 0.0, WHITE() );
    }
    DrawText( sprintf( 'Screen resolution: %ix%i', $screenWidth, $screenHeight ),              10, 10,                 20, DARKBLUE() );
    DrawText( sprintf( 'World resolution: %ix%i', $virtualScreenWidth, $virtualScreenHeight ), 10, 40,                 20, DARKGREEN() );
    DrawText( 'Smooth: ' . ( $smoothOn ? 'ON' : 'OFF' ),                                       10, $screenHeight - 60, 20, RED() );
    DrawText( 'Overscan: ' . ( $overscan ? 'ON' : 'OFF' ),                                     10, $screenHeight - 30, 20, RED() );
    DrawFPS( GetScreenWidth() - 95, 10 );
    EndDrawing();
}
UnloadRenderTexture($target);
CloseWindow();
