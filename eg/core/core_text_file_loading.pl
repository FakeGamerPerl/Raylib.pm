use v5.40;
use blib;
use Affix  qw[:all];
use Raylib qw[:all];

# Based on raylib [core] example - text file loading
# https://github.com/raysan5/raylib/blob/master/examples/core/core_text_file_loading.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - text file loading' );
my $cam      = { offset => { x => 0, y => 0 }, target => { x => 0, y => 0 }, rotation => 0, zoom => 1 };
my $fileName = 'resources/text_file.txt';
my $text     = LoadFileText($fileName) // "No file found: $fileName\nCreate resources/text_file.txt to test.";

# simple line split/wrap
my @lines     = split /\n/, $text, -1;
my $fontSize  = 20;
my $textTop   = 25 + $fontSize;
my $wrapWidth = $screenWidth - 20;
my @wrapped;
for my $line (@lines) {
    my $cur = '';
    for my $word ( split /(\s+)/, $line ) {
        my $try = $cur . $word;
        if ( MeasureText( $try, $fontSize ) > $wrapWidth && length($cur) ) {
            push @wrapped, $cur;
            $cur = $word;
            $cur =~ s/^\s+//;
        }
        else {
            $cur = $try;
        }
    }
    push @wrapped, $cur;
}
my $textHeight = @wrapped * ( $fontSize + 10 ) + $textTop;
my $scrollBar  = { x => $screenWidth - 5, y => 0, width => 5, height => $screenHeight * 100.0 / ( ( $textHeight - $screenHeight ) || 1 ) };
$scrollBar->{height} = 20 if $scrollBar->{height} < 20;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $scroll = GetMouseWheelMove();
    $cam->{target}{y} -= $scroll * $fontSize * 1.5;
    $cam->{target}{y} = 0 if $cam->{target}{y} < 0;
    my $max = $textHeight - $screenHeight + $textTop;
    $max              = 0    if $max < 0;
    $cam->{target}{y} = $max if $cam->{target}{y} > $max;
    my $den = ( $textHeight - $screenHeight ) || 1;
    $scrollBar->{y} = $textTop + ( $screenHeight - $scrollBar->{height} - $textTop ) * ( ( $cam->{target}{y} - $textTop ) / $den );
    $scrollBar->{y} = $textTop if $scrollBar->{y} < $textTop;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode2D($cam);

    for my $i ( 0 .. $#wrapped ) {
        my $t = $textTop + $i * ( $fontSize + 10 );
        DrawText( $wrapped[$i] // '', 10, $t, $fontSize, RED() );
    }
    EndMode2D();
    DrawRectangle( 0, 0, $screenWidth, $textTop - 10, BEIGE() );
    DrawText( "File: $fileName", 10, 10, $fontSize, MAROON() );
    DrawRectangleRec( $scrollBar, MAROON() );
    EndDrawing();
}
CloseWindow();
