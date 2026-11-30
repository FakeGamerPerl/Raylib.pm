use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - drop files
# https://github.com/raysan5/raylib/blob/master/examples/core/core_drop_files.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - drop files' );
my @filePaths;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ( IsFileDropped() ) {
        my $droppedFiles = LoadDroppedFiles();
        push @filePaths, @{ $droppedFiles->{paths} // [] };
        UnloadDroppedFiles($droppedFiles);
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ( !@filePaths ) {
        DrawText( 'Drop your files to this window!', 100, 40, 20, DARKGRAY() );
    }
    else {
        DrawText( 'Dropped files:', 100, 40, 20, DARKGRAY() );
        for my $i ( 0 .. $#filePaths ) {
            my $y = 85 + 40 * $i;
            if   ( $i % 2 == 0 ) { DrawRectangle( 0, $y, $screenWidth, 40, Fade( LIGHTGRAY(), 0.5 ) ); }
            else                 { DrawRectangle( 0, $y, $screenWidth, 40, Fade( LIGHTGRAY(), 0.3 ) ); }
            DrawText( $filePaths[$i], 120, 100 + 40 * $i, 10, GRAY() );
        }
        DrawText( 'Drop new files...', 100, 110 + 40 * @filePaths, 20, DARKGRAY() );
    }
    EndDrawing();
}
CloseWindow();
