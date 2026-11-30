use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - colors palette
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_colors_palette.c
my $MAX_COLORS_COUNT = 21;
my $screenWidth      = 800;
my $screenHeight     = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - colors palette' );
my @colors = (
    DARKGRAY(), MAROON(), ORANGE(),  DARKGREEN(), DARKBLUE(), DARKPURPLE(), DARKBROWN(), GRAY(),
    RED(),      GOLD(),   LIME(),    BLUE(),      VIOLET(),   BROWN(),      LIGHTGRAY(), PINK(),
    YELLOW(),   GREEN(),  SKYBLUE(), PURPLE(),    BEIGE()
);
my @colorNames = qw(
    DARKGRAY MAROON ORANGE DARKGREEN DARKBLUE DARKPURPLE DARKBROWN
    GRAY RED GOLD LIME BLUE VIOLET BROWN
    LIGHTGRAY PINK YELLOW GREEN SKYBLUE PURPLE BEIGE
);
my @colorsRecs;

for my $i ( 0 .. $MAX_COLORS_COUNT - 1 ) {
    push @colorsRecs,
        {
        x      => 20.0 + 100.0 * ( $i % 7 ) + 10.0 * ( $i % 7 ),
        y      => 80.0 + 100.0 * int( $i / 7 ) + 10.0 * int( $i / 7 ),
        width  => 100.0,
        height => 100.0
        };
}
my @colorState = (0) x $MAX_COLORS_COUNT;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $mousePoint = GetMousePosition();
    for my $i ( 0 .. $MAX_COLORS_COUNT - 1 ) {
        $colorState[$i] = CheckCollisionPointRec( $mousePoint, $colorsRecs[$i] ) ? 1 : 0;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'raylib colors palette',         28,                     42,                     20, BLACK() );
    DrawText( 'press SPACE to see all colors', GetScreenWidth() - 180, GetScreenHeight() - 40, 10, GRAY() );
    for my $i ( 0 .. $MAX_COLORS_COUNT - 1 ) {
        DrawRectangleRec( $colorsRecs[$i], Fade( $colors[$i], $colorState[$i] ? 0.6 : 1.0 ) );
        if ( IsKeyDown(KEY_SPACE) || $colorState[$i] ) {
            DrawRectangle(
                int( $colorsRecs[$i]{x} ),
                int( $colorsRecs[$i]{y} + $colorsRecs[$i]{height} - 26 ),
                int( $colorsRecs[$i]{width} ),
                20, BLACK()
            );
            DrawRectangleLinesEx( $colorsRecs[$i], 6, Fade( BLACK(), 0.3 ) );
            DrawText(
                $colorNames[$i],
                int( $colorsRecs[$i]{x} + $colorsRecs[$i]{width} - MeasureText( $colorNames[$i], 10 ) - 12 ),
                int( $colorsRecs[$i]{y} + $colorsRecs[$i]{height} - 20 ),
                10, $colors[$i]
            );
        }
    }
    EndDrawing();
}
CloseWindow();
