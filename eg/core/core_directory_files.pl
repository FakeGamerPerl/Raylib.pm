use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - directory files
# https://github.com/raysan5/raylib/blob/master/examples/core/core_directory_files.c
# NOTE: original uses raygui; this port uses plain raylib drawing/input.
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - directory files' );
my $directory   = GetWorkingDirectory();
my $files       = LoadDirectoryFilesEx( $directory, 'DIRS*;.png;.c', 0 );
my $scrollIndex = 0;
my $active      = -1;
my $focused     = -1;
SetTargetFPS(60);

sub reload_files {
    UnloadDirectoryFiles($files) if $files;
    $files       = LoadDirectoryFilesEx( $directory, 'DIRS*;.png;.c', 0 );
    $scrollIndex = 0;
    $active      = -1;
    $focused     = -1;
}
until ( WindowShouldClose() ) {
    my $mouse       = GetMousePosition();
    my $back        = { x => 40, y => 10, width => 48, height => 28 };
    my $backPressed = CheckCollisionPointRec( $mouse, $back ) && IsMouseButtonReleased(MOUSE_BUTTON_LEFT);
    if ($backPressed) {
        $directory = GetPrevDirectoryPath($directory);
        reload_files();
    }

    # simple list
    my $listX   = 20;
    my $listY   = 50;
    my $itemH   = 28;
    my $visible = int( ( $screenHeight - $listY - 10 ) / $itemH );
    $scrollIndex -= int( GetMouseWheelMove() );
    my $maxScroll = @{ $files->{paths} } - $visible;
    $maxScroll   = 0          if $maxScroll < 0;
    $scrollIndex = 0          if $scrollIndex < 0;
    $scrollIndex = $maxScroll if $scrollIndex > $maxScroll;

    for my $i ( 0 .. $visible - 1 ) {
        my $idx = $scrollIndex + $i;
        last if $idx >= @{ $files->{paths} };
        my $rect = { x => $listX, y => $listY + $i * $itemH, width => $screenWidth - 40, height => $itemH - 2 };
        if ( CheckCollisionPointRec( $mouse, $rect ) ) {
            $focused = $idx;
            if ( IsMouseButtonReleased(MOUSE_BUTTON_LEFT) ) { $active = $idx; }
        }
        DrawRectangleRec( $rect, $idx == $active ? Fade( SKYBLUE(), 0.5 ) : $idx == $focused ? Fade( LIGHTGRAY(), 0.5 ) : RAYWHITE() );
        DrawRectangleLinesEx( $rect, 1, LIGHTGRAY() );
        DrawText( $files->{paths}[$idx], $listX + 10, $listY + $i * $itemH + 5, 20, DARKGRAY() );
    }
    if ( $active >= 0 && $active < @{ $files->{paths} } && DirectoryExists( $files->{paths}[$active] ) ) {
        $directory = $files->{paths}[$active];
        reload_files();
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangleRec( $back, LIGHTGRAY() );
    DrawRectangleLinesEx( $back, 1, GRAY() );
    DrawText( '<',        57,  13, 20, DARKGRAY() );
    DrawText( $directory, 110, 12, 20, DARKGRAY() );

    # redraw list
    for my $i ( 0 .. $visible - 1 ) {
        my $idx = $scrollIndex + $i;
        last if $idx >= @{ $files->{paths} };
        my $rect = { x => $listX, y => $listY + $i * $itemH, width => $screenWidth - 40, height => $itemH - 2 };
        DrawRectangleRec( $rect, $idx == $active ? Fade( SKYBLUE(), 0.5 ) : $idx == $focused ? Fade( LIGHTGRAY(), 0.5 ) : RAYWHITE() );
        DrawRectangleLinesEx( $rect, 1, LIGHTGRAY() );
        DrawText( $files->{paths}[$idx], $listX + 10, $listY + $i * $itemH + 5, 20, DARKGRAY() );
    }
    EndDrawing();
}
UnloadDirectoryFiles($files);
CloseWindow();
