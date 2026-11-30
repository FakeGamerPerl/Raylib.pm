use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - viewport scaling
# https://github.com/raysan5/raylib/blob/master/examples/core/core_viewport_scaling.c
use constant {
    KEEP_ASPECT_INTEGER => 0,
    KEEP_HEIGHT_INTEGER => 1,
    KEEP_WIDTH_INTEGER  => 2,
    KEEP_ASPECT         => 3,
    KEEP_HEIGHT         => 4,
    KEEP_WIDTH          => 5,
    VIEWPORT_TYPE_COUNT => 6
};
use constant RESOLUTION_COUNT => 4;
my @viewportTypeNames = qw(KEEP_ASPECT_INTEGER KEEP_HEIGHT_INTEGER KEEP_WIDTH_INTEGER KEEP_ASPECT KEEP_HEIGHT KEEP_WIDTH);
my $screenWidth       = 800;
my $screenHeight      = 450;
SetConfigFlags(FLAG_WINDOW_RESIZABLE);
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - viewport scaling' );
my @resolutionList  = ( [ 64, 64 ], [ 256, 240 ], [ 320, 180 ], [ 3840, 2160 ] );
my $resolutionIndex = 0;
my ( $gameWidth, $gameHeight ) = @{ $resolutionList[$resolutionIndex] };
my $viewportType = KEEP_ASPECT_INTEGER;
my $target;
my ( $sourceRec, $destRec );

sub keep_aspect_centered_integer {
    my ( $sw, $sh, $gw, $gh ) = @_;
    my $src = { x => 0, y => $gh, width => $gw, height => -$gh };
    my $rx  = int( $sw / $gw );
    my $ry  = int( $sh / $gh );
    my $r   = $rx < $ry ? $rx : $ry;
    $r = 1 if $r < 1;
    my $dst = { x => int( ( $sw - $gw * $r ) / 2 ), y => int( ( $sh - $gh * $r ) / 2 ), width => int( $gw * $r ), height => int( $gh * $r ) };
    return ( $src, $dst );
}

sub keep_height_centered_integer {
    my ( $sw, $sh, $gw, $gh ) = @_;
    my $r = $sh / $gh;
    $r = 1 if $r < 1;
    my $srcW = int( $sw / $r );
    my $src  = { x => 0, y => 0, width => $srcW, height => -$gh };
    my $dst  = { x => int( ( $sw - $srcW * $r ) / 2 ), y => int( ( $sh - $gh * $r ) / 2 ), width => int( $srcW * $r ), height => int( $gh * $r ) };
    return ( $src, $dst );
}

sub keep_width_centered_integer {
    my ( $sw, $sh, $gw, $gh ) = @_;
    my $r = $sw / $gw;
    $r = 1 if $r < 1;
    my $srcH = int( $sh / $r );
    my $src  = { x => 0, y => 0, width => $gw, height => $srcH };
    $src->{height} *= -1;
    my $dst = { x => int( ( $sw - $gw * $r ) / 2 ), y => int( ( $sh - $srcH * $r ) / 2 ), width => int( $gw * $r ), height => int( $srcH * $r ) };
    return ( $src, $dst );
}

sub keep_aspect_centered {
    my ( $sw, $sh, $gw, $gh ) = @_;
    my $src = { x => 0, y => $gh, width => $gw, height => -$gh };
    my $rx  = $sw / $gw;
    my $ry  = $sh / $gh;
    my $r   = $rx < $ry ? $rx : $ry;
    my $dst = { x => ( $sw - $gw * $r ) / 2, y => ( $sh - $gh * $r ) / 2, width => $gw * $r, height => $gh * $r };
    return ( $src, $dst );
}

sub keep_height_centered {
    my ( $sw, $sh, $gw, $gh ) = @_;
    my $r    = $sh / $gh;
    my $srcW = $sw / $r;
    my $src  = { x => 0, y => 0, width => $srcW, height => -$gh };
    my $dst  = { x => ( $sw - $srcW * $r ) / 2, y => ( $sh - $gh * $r ) / 2, width => $srcW * $r, height => $gh * $r };
    return ( $src, $dst );
}

sub keep_width_centered {
    my ( $sw, $sh, $gw, $gh ) = @_;
    my $r    = $sw / $gw;
    my $srcH = $sh / $r;
    my $src  = { x => 0, y => 0, width => $gw, height => $srcH };
    $src->{height} *= -1;
    my $dst = { x => ( $sw - $gw * $r ) / 2, y => ( $sh - $srcH * $r ) / 2, width => $gw * $r, height => $srcH * $r };
    return ( $src, $dst );
}

sub resize_render_size {
    $screenWidth  = GetScreenWidth();
    $screenHeight = GetScreenHeight();
    ( $sourceRec, $destRec )
        = $viewportType == KEEP_ASPECT_INTEGER ? keep_aspect_centered_integer( $screenWidth, $screenHeight, $gameWidth, $gameHeight ) :
        $viewportType == KEEP_HEIGHT_INTEGER   ? keep_height_centered_integer( $screenWidth, $screenHeight, $gameWidth, $gameHeight ) :
        $viewportType == KEEP_WIDTH_INTEGER    ? keep_width_centered_integer( $screenWidth, $screenHeight, $gameWidth, $gameHeight ) :
        $viewportType == KEEP_ASPECT           ? keep_aspect_centered( $screenWidth, $screenHeight, $gameWidth, $gameHeight ) :
        $viewportType == KEEP_HEIGHT           ? keep_height_centered( $screenWidth, $screenHeight, $gameWidth, $gameHeight ) :
        keep_width_centered( $screenWidth, $screenHeight, $gameWidth, $gameHeight );
    UnloadRenderTexture($target) if $target;
    $target = LoadRenderTexture( int( abs( $sourceRec->{width} ) ), int( abs( $sourceRec->{height} ) ) );
}

sub screen2render_pos {
    my ( $p, $tex, $scaled ) = @_;
    my $rel   = { x => $p->{x} - $scaled->{x}, y => $p->{y} - $scaled->{y} };
    my $ratio = { x => $tex->{width} / $scaled->{width}, y => -$tex->{height} / $scaled->{height} };
    return { x => $rel->{x} * $ratio->{x}, y => $rel->{y} * $ratio->{x} };
}
resize_render_size();
my $decRes  = { x => 200, y => 30, width => 10, height => 10 };
my $incRes  = { x => 215, y => 30, width => 10, height => 10 };
my $decType = { x => 200, y => 45, width => 10, height => 10 };
my $incType = { x => 215, y => 45, width => 10, height => 10 };
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    resize_render_size() if IsWindowResized();
    my $mouse   = GetMousePosition();
    my $pressed = IsMouseButtonPressed(MOUSE_BUTTON_LEFT);
    if ( CheckCollisionPointRec( $mouse, $decRes ) && $pressed ) {
        $resolutionIndex = ( $resolutionIndex + RESOLUTION_COUNT - 1 ) % RESOLUTION_COUNT;
        ( $gameWidth, $gameHeight ) = @{ $resolutionList[$resolutionIndex] };
        resize_render_size();
    }
    if ( CheckCollisionPointRec( $mouse, $incRes ) && $pressed ) {
        $resolutionIndex = ( $resolutionIndex + 1 ) % RESOLUTION_COUNT;
        ( $gameWidth, $gameHeight ) = @{ $resolutionList[$resolutionIndex] };
        resize_render_size();
    }
    if ( CheckCollisionPointRec( $mouse, $decType ) && $pressed ) {
        $viewportType = ( $viewportType + VIEWPORT_TYPE_COUNT- 1 ) % VIEWPORT_TYPE_COUNT;
        resize_render_size();
    }
    if ( CheckCollisionPointRec( $mouse, $incType ) && $pressed ) {
        $viewportType = ( $viewportType + 1 ) % VIEWPORT_TYPE_COUNT;
        resize_render_size();
    }
    my $texMouse = screen2render_pos( $mouse, $sourceRec, $destRec );
    BeginTextureMode($target);
    ClearBackground( WHITE() );
    DrawCircleV( $texMouse, 20, LIME() );
    EndTextureMode();
    BeginDrawing();
    ClearBackground( BLACK() );
    DrawTexturePro( $target->{texture}, $sourceRec, $destRec, { x => 0, y => 0 }, 0, WHITE() );
    my $info = { x => 5, y => 5, width => 330, height => 105 };
    DrawRectangleRec( $info, Fade( LIGHTGRAY(), 0.7 ) );
    DrawRectangleLinesEx( $info, 1, BLUE() );
    DrawText( "Window Resolution: $screenWidth x $screenHeight", 15, 15, 10, BLACK() );
    DrawText( "Game Resolution: $gameWidth x $gameHeight",       15, 30, 10, BLACK() );
    DrawText( "Type: $viewportTypeNames[$viewportType]",         15, 45, 10, BLACK() );
    my $sx = $destRec->{width} / ( $sourceRec->{width} || 1 );
    my $sy = -$destRec->{height} / ( $sourceRec->{height} || -1 );
    DrawText( sprintf( 'Scale ratio: %.2f x %.2f',      $sx,                 $sy ),                   15, 60, 10, BLACK() );
    DrawText( sprintf( 'Source size: %.2f x %.2f',      $sourceRec->{width}, -$sourceRec->{height} ), 15, 75, 10, BLACK() );
    DrawText( sprintf( 'Destination size: %.2f x %.2f', $destRec->{width},   $destRec->{height} ),    15, 90, 10, BLACK() );
    DrawRectangleRec( $decType, SKYBLUE() );
    DrawRectangleRec( $incType, SKYBLUE() );
    DrawRectangleRec( $decRes,  SKYBLUE() );
    DrawRectangleRec( $incRes,  SKYBLUE() );
    DrawText( '<', int( $decType->{x} ) + 3, int( $decType->{y} ) + 1, 10, BLACK() );
    DrawText( '>', int( $incType->{x} ) + 3, int( $incType->{y} ) + 1, 10, BLACK() );
    DrawText( '<', int( $decRes->{x} ) + 3,  int( $decRes->{y} ) + 1,  10, BLACK() );
    DrawText( '>', int( $incRes->{x} ) + 3,  int( $incRes->{y} ) + 1,  10, BLACK() );
    EndDrawing();
}
UnloadRenderTexture($target) if $target;
CloseWindow();
