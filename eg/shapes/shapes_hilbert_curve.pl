use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - hilbert curve
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_hilbert_curve.c
# Adapted: raygui controls replaced with keyboard controls.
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
    $order++ if IsKeyPressed(KEY_RIGHT) && $order < 8;
    $order-- if IsKeyPressed(KEY_LEFT)  && $order > 2;
    $thick += 0.5 if IsKeyDown(KEY_UP)   && $thick < 10;
    $thick -= 0.5 if IsKeyDown(KEY_DOWN) && $thick > 1;
    $size  += 10  if IsKeyDown(KEY_W);
    $size  -= 10  if IsKeyDown(KEY_S) && $size > 10;
    $animate = !$animate if IsKeyPressed(KEY_A);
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
    DrawText( sprintf( "Order: %d (LEFT/RIGHT)",    $order ),                  450, 50,  20, DARKGRAY() );
    DrawText( sprintf( "Thickness: %.1f (UP/DOWN)", $thick ),                  450, 80,  20, DARKGRAY() );
    DrawText( sprintf( "Size: %.0f (W/S)",          $size ),                   450, 110, 20, DARKGRAY() );
    DrawText( sprintf( "Animate: %s (A)",           $animate ? 'ON' : 'OFF' ), 450, 140, 20, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
