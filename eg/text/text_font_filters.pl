use v5.40;
use blib;
use Affix  qw[:all];
use Raylib qw[:all];

# Based on raylib [text] example - font filters
# https://github.com/raysan5/raylib/blob/master/examples/text/text_font_filters.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - font filters' );
my $msg = 'Loaded Font';

# Affix needs a real Texture* for GenTextureMipmaps(); copy the updated mip count back.
sub generate_mipmaps ($font) {
    my $mem = Affix::malloc( Affix::sizeof( Texture() ) );
    my $tex = Affix::cast( $mem, Texture() );
    %$tex = %{ $font->{texture} };
    GenTextureMipmaps($tex);
    my $updated = Affix::snapshot($tex);
    $font->{texture}{mipmaps} = $updated->{mipmaps};
}
my $font = LoadFontEx( 'resources/KAISG.ttf', 96, undef, 0 );
generate_mipmaps($font);
my $fontSize     = $font->{baseSize} + 0.0;
my $fontPosition = { x => 40.0, y => $screenHeight / 2.0 - 80.0 };
my $textSize     = { x => 0.0,  y => 0.0 };
SetTextureFilter( $font->{texture}, TEXTURE_FILTER_POINT );
my $currentFontFilter = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $fontSize += GetMouseWheelMove() * 4.0;
    if ( IsKeyPressed(KEY_ONE) ) {
        SetTextureFilter( $font->{texture}, TEXTURE_FILTER_POINT );
        $currentFontFilter = 0;
    }
    elsif ( IsKeyPressed(KEY_TWO) ) {
        SetTextureFilter( $font->{texture}, TEXTURE_FILTER_BILINEAR );
        $currentFontFilter = 1;
    }
    elsif ( IsKeyPressed(KEY_THREE) ) {
        SetTextureFilter( $font->{texture}, TEXTURE_FILTER_TRILINEAR );
        $currentFontFilter = 2;
    }
    $textSize = MeasureTextEx( $font, $msg, $fontSize, 0 );
    $fontPosition->{x} -= 10 if IsKeyDown(KEY_LEFT);
    $fontPosition->{x} += 10 if IsKeyDown(KEY_RIGHT);
    if ( IsFileDropped() ) {
        my $droppedFiles = LoadDroppedFiles();
        my $path         = $droppedFiles->{paths}[0];
        if ( defined $path && IsFileExtension( $path, '.ttf' ) ) {
            $font = LoadFontEx( "$path", int($fontSize), undef, 0 );
        }
        UnloadDroppedFiles($droppedFiles);
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Use mouse wheel to change font size',     20, 20, 10, GRAY() );
    DrawText( 'Use KEY_RIGHT and KEY_LEFT to move text', 20, 40, 10, GRAY() );
    DrawText( 'Use 1, 2, 3 to change texture filter',    20, 60, 10, GRAY() );
    DrawText( 'Drop a new TTF font for dynamic loading', 20, 80, 10, DARKGRAY() );
    DrawTextEx( $font, $msg, $fontPosition, $fontSize, 0, BLACK() );
    DrawRectangle( 0, $screenHeight - 80, $screenWidth, 80, LIGHTGRAY() );
    DrawText( sprintf( 'Font size: %02.02f', $fontSize ),                                 20,  $screenHeight - 50, 10, DARKGRAY() );
    DrawText( sprintf( 'Text size: [%02.02f, %02.02f]', $textSize->{x}, $textSize->{y} ), 20,  $screenHeight - 30, 10, DARKGRAY() );
    DrawText( 'CURRENT TEXTURE FILTER:',                                                  250, 400,                20, GRAY() );
    DrawText( 'POINT',                                                                    570, 400, 20, BLACK() ) if $currentFontFilter == 0;
    DrawText( 'BILINEAR',                                                                 570, 400, 20, BLACK() ) if $currentFontFilter == 1;
    DrawText( 'TRILINEAR',                                                                570, 400, 20, BLACK() ) if $currentFontFilter == 2;
    EndDrawing();
}

# NOTE: UnloadFont is omitted: Affix copies the Font pointer fields, so unloading is unsafe here.
CloseWindow();
