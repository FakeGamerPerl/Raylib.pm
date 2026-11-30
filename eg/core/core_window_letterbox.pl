use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - window letterbox
# https://github.com/raysan5/raylib/blob/master/examples/core/core_window_letterbox.c
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags( FLAG_WINDOW_RESIZABLE | FLAG_VSYNC_HINT );
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - window letterbox' );
SetWindowMinSize( 320, 240 );
my $gameScreenWidth  = 640;
my $gameScreenHeight = 480;
my $target           = LoadRenderTexture( $gameScreenWidth, $gameScreenHeight );
SetTextureFilter( $target->{texture}, TEXTURE_FILTER_BILINEAR );
my @colors = map { { r => GetRandomValue( 100, 250 ), g => GetRandomValue( 50, 150 ), b => GetRandomValue( 10, 100 ), a => 255 } } 0 .. 9;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $scale = ( GetScreenWidth() / $gameScreenWidth < GetScreenHeight() / $gameScreenHeight ) ? GetScreenWidth() / $gameScreenWidth :
        GetScreenHeight() / $gameScreenHeight;
    if ( IsKeyPressed(KEY_SPACE) ) {
        @colors = map { { r => GetRandomValue( 100, 250 ), g => GetRandomValue( 50, 150 ), b => GetRandomValue( 10, 100 ), a => 255 } } 0 .. 9;
    }
    my $mouse = GetMousePosition();
    my $vm    = {
        x => ( $mouse->{x} - ( GetScreenWidth() - ( $gameScreenWidth * $scale ) ) * 0.5 ) / $scale,
        y => ( $mouse->{y} - ( GetScreenHeight() - ( $gameScreenHeight * $scale ) ) * 0.5 ) / $scale
    };
    $vm->{x} = 0                 if $vm->{x} < 0;
    $vm->{x} = $gameScreenWidth  if $vm->{x} > $gameScreenWidth;
    $vm->{y} = 0                 if $vm->{y} < 0;
    $vm->{y} = $gameScreenHeight if $vm->{y} > $gameScreenHeight;
    BeginTextureMode($target);
    ClearBackground( RAYWHITE() );
    for my $i ( 0 .. 9 ) { DrawRectangle( 0, int( $gameScreenHeight / 10 ) * $i, $gameScreenWidth, int( $gameScreenHeight / 10 ), $colors[$i] ); }
    DrawText( "If executed inside a window,\nyou can resize the window,\nand see the screen scaling!", 10, 25, 20, WHITE() );
    DrawText( sprintf( 'Default Mouse: [%i , %i]', int( $mouse->{x} ), int( $mouse->{y} ) ), 350, 25, 20, GREEN() );
    DrawText( sprintf( 'Virtual Mouse: [%i , %i]', int( $vm->{x} ),    int( $vm->{y} ) ),    350, 55, 20, YELLOW() );
    EndTextureMode();
    BeginDrawing();
    ClearBackground( BLACK() );
    DrawTexturePro(
        $target->{texture},
        { x => 0, y => 0, width => $target->{texture}{width}, height => -$target->{texture}{height} },
        {   x      => ( GetScreenWidth() - ( $gameScreenWidth * $scale ) ) * 0.5,
            y      => ( GetScreenHeight() - ( $gameScreenHeight * $scale ) ) * 0.5,
            width  => $gameScreenWidth * $scale,
            height => $gameScreenHeight * $scale
        },
        { x => 0, y => 0 },
        0.0,
        WHITE()
    );
    EndDrawing();
}
UnloadRenderTexture($target);
CloseWindow();
