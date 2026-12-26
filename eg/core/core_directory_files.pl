use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - directory files
# https://github.com/raysan5/raylib/blob/master/examples/core/core_directory_files.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - directory files' );
my $directory      = GetWorkingDirectory();
my $files          = LoadDirectoryFilesEx( $directory, 'DIRS*;.png;.c', 0 );
my $btnBackPressed = 0;
my $scrollIndex    = 0;
my $active         = -1;
my $focused        = -1;
SetTargetFPS(60);

sub reload_files {
    UnloadDirectoryFiles($files) if $files;
    $files       = LoadDirectoryFilesEx( $directory, 'DIRS*;.png;.c', 0 );
    $scrollIndex = 0;
    $active      = -1;
    $focused     = -1;
}
until ( WindowShouldClose() ) {
    if ($btnBackPressed) {
        $directory = GetPrevDirectoryPath($directory);
        reload_files();
    }
    if ( $active >= 0 && $active < $files->{count} && DirectoryExists( $files->{paths}[$active] ) ) {
        $directory = $files->{paths}[$active];
        reload_files();
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    $btnBackPressed = GuiButton( { x => 40.0, y => 10.0, width => 48, height => 28 }, '<' );
    GuiSetStyle( DEFAULT(), TEXT_SIZE(), GuiGetFont()->{baseSize} * 2 );
    GuiLabel( { x => 40 + 48 + 10, y => 10, width => 700, height => 28 }, $directory );
    GuiSetStyle( DEFAULT(), TEXT_SIZE(), GuiGetFont()->{baseSize} );
    my @paths = map { $files->{paths}[$_] } 0 .. $files->{count} - 1;
    GuiSetStyle( LISTVIEW(), TEXT_ALIGNMENT(), TEXT_ALIGN_LEFT() );
    GuiSetStyle( LISTVIEW(), TEXT_PADDING(),   40 );
    GuiListViewEx( { x => 0, y => 50, width => GetScreenWidth() * 1.0, height => GetScreenHeight() * 1.0 - 50 },
        \@paths, $files->{count}, \$scrollIndex, \$active, \$focused );
    EndDrawing();
}
UnloadDirectoryFiles($files);
CloseWindow();
