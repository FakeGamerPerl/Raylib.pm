use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - rectangle advanced
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_rectangle_advanced.c
# Adapted: custom rlgl DrawRectangleRoundedGradientH replaced with DrawRectangleGradientEx
# for the simple cases shown (rounded gradient not directly available in raylib 6.0 API).
sub draw_rounded_gradient_h {
    my ( $rec, $roundLeft, $roundRight, $segments, $left, $right ) = @_;

    # raylib 6.0 has no DrawRectangleRoundedGradientH; approximate by drawing a rounded rect
    # with average color and overlaying gradient rect. This keeps example runnable.
    my $avg = {
        r => int( ( $left->{r} + $right->{r} ) / 2 ),
        g => int( ( $left->{g} + $right->{g} ) / 2 ),
        b => int( ( $left->{b} + $right->{b} ) / 2 ),
        a => int( ( $left->{a} + $right->{a} ) / 2 )
    };
    my $round = ( $roundLeft + $roundRight ) / 2.0;
    DrawRectangleRounded( $rec, $round, $segments, $avg );

    # gradient overlay using DrawRectangleGradientEx with same left/right on both rows
    my $inset = $rec->{height} * 0.15;
    my $inner = { x => $rec->{x} + $inset, y => $rec->{y} + $inset, width => $rec->{width} - 2 * $inset, height => $rec->{height} - 2 * $inset };
    DrawRectangleGradientEx( $inner, $left, $left, $right, $right ) if $inner->{width} > 0 && $inner->{height} > 0;
}
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - rectangle advanced' );
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $width  = GetScreenWidth() / 2.0;
    my $height = GetScreenHeight() / 6.0;
    my $rec    = { x => GetScreenWidth() / 2.0 - $width / 2, y => GetScreenHeight() / 2.0 - 5 * ( $height / 2 ), width => $width, height => $height };
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Adapted: DrawRectangleRoundedGradientH emulated', 10, 10, 20, GRAY() );
    draw_rounded_gradient_h( $rec, 0.8, 0.8, 36, BLUE(), RED() );
    $rec->{y} += $rec->{height} + 1;
    draw_rounded_gradient_h( $rec, 0.5, 1.0, 36, RED(), PINK() );
    $rec->{y} += $rec->{height} + 1;
    draw_rounded_gradient_h( $rec, 1.0, 0.5, 36, RED(), BLUE() );
    $rec->{y} += $rec->{height} + 1;
    draw_rounded_gradient_h( $rec, 0.0, 1.0, 36, BLUE(), BLACK() );
    $rec->{y} += $rec->{height} + 1;
    draw_rounded_gradient_h( $rec, 1.0, 0.0, 36, BLUE(), PINK() );
    EndDrawing();
}
CloseWindow();
