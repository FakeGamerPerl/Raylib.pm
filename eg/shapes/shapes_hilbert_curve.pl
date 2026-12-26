use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - hilbert curve
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_hilbert_curve.c
# GUI controls use the upstream raygui widgets.
sub compute_hilbert_step {
    my ( $order, $index ) = @_;
    my @base = ( { x => 0, y => 0 }, { x => 0, y => 1 }, { x => 1, y => 1 }, { x => 1, y => 0 } );
    my $hi   = $index & 3;
    my $v    = { %{ $base[$hi] } };
    for my $j ( 1 .. $order - 1 ) {
        $index >>= 2;
        $hi = $index & 3;
        my $len = 1 << $j;
        if    ( $hi == 0 ) { ( $v->{x}, $v->{y} ) = ( $v->{y}, $v->{x} ); }
        elsif ( $hi == 1 ) { $v->{y} += $len; }
        elsif ( $hi == 2 ) { $v->{x} += $len; $v->{y} += $len; }
        elsif ( $hi == 3 ) { my $tmp = $len - 1 - $v->{x}; $v->{x} = 2 * $len - 1 - $v->{y}; $v->{y} = $tmp; }
    }
    return $v;
}

sub load_hilbert_path {
    my ( $order, $size ) = @_;
    my $N     = 1 << $order;
    my $len   = $size / $N;
    my $count = $N * $N;
    my @path;
    for my $i ( 0 .. $count - 1 ) {
        my $v = compute_hilbert_step( $order, $i );
        push @path, { x => $v->{x} * $len + $len / 2.0, y => $v->{y} * $len + $len / 2.0 };
    }
    return \@path;
}
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - hilbert curve' );
my $order     = 2;
my $size      = $screenHeight + 0.0;
my $thick     = 2.0;
my $animate   = 1;
my $path      = load_hilbert_path( $order, $size );
my $counter   = 0;
my $prevOrder = $order;
my $prevSize  = int($size);
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    if ( $prevOrder != $order || $prevSize != int($size) ) {
        $path      = load_hilbert_path( $order, $size );
        $counter   = $animate ? 0 : scalar(@$path);
        $prevOrder = $order;
        $prevSize  = int($size);
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    my $drawCount = $animate ? $counter : scalar(@$path);
    $drawCount = scalar(@$path) if $drawCount > scalar(@$path);
    for my $i ( 1 .. $drawCount - 1 ) {
        DrawLineEx( $path->[$i], $path->[ $i - 1 ], $thick, ColorFromHSV( ( $i / @$path ) * 360.0, 1.0, 1.0 ) );
    }
    $counter++ if $animate && $counter < scalar(@$path);
    GuiCheckBox( { x => 450, y => 50, width => 20, height => 20 }, 'ANIMATE GENERATION ON CHANGE', $animate );
    GuiSpinner( { x => 585, y => 100, width => 180, height => 30 }, 'HILBERT CURVE ORDER:  ', $order, 2, 8, 0 );
    GuiSlider( { x => 524, y => 150, width => 240, height => 24 }, 'THICKNESS:  ', undef, $thick, 1.0,  10.0 );
    GuiSlider( { x => 524, y => 190, width => 240, height => 24 }, 'TOTAL SIZE: ', undef, $size,  10.0, $screenHeight * 1.5 );
    EndDrawing();
}
CloseWindow();
