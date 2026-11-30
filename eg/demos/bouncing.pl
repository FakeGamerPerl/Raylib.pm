use v5.40;
use blib;
use Raylib     qw[:all];
use File::Temp qw[tempdir];

# Acme::Parataxis is optional: it lets the asset preloader run as a cooperative fiber. Without it, the same work
# happens synchronously.
my $have_fibers = eval { require Acme::Parataxis; 1 };
Acme::Parataxis->import(qw[:all]) if $have_fibers;
#
my $dir = tempdir( CLEANUP => 1 );
for my $name (qw[level.map player.png theme.ogg]) {
    open my $fh, '>:raw', "$dir/$name" or die $!;
    print {$fh} "data for $name";
    close $fh;
}
my $preload = sub {
    return { map { $_ => -s "$dir/$_" } qw[level.map player.png theme.ogg] };
};
my $assets;
if ($have_fibers) {
    my $loader = fiber( sub { $preload->() } );
    $assets = async( sub { await($loader) } );
}
else {
    $assets = $preload->();
}
#
SetConfigFlags(FLAG_WINDOW_RESIZABLE);
InitWindow( 800, 450, $0 );
SetTargetFPS(60);
#
my ( $x, $y, $dx, $dy ) = ( 100, 100, 4, 3 );
until ( WindowShouldClose() ) {
    my $max_x = GetScreenWidth() - 40;
    my $max_y = GetScreenHeight() - 40;
    #
    $x += $dx;
    $y += $dy;
    #
    if    ( $x >= $max_x ) { $x = $max_x; $dx = -abs($dx); }
    elsif ( $x <= 0 )      { $x = 0;      $dx = abs($dx); }
    if    ( $y >= $max_y ) { $y = $max_y; $dy = -abs($dy); }
    elsif ( $y <= 0 )      { $y = 0;      $dy = abs($dy); }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangle( $x, $y, 40, 40, BLUE() );
    DrawCircle( 400, 225, 40, Fade( RED(), 0.5 ) );
    DrawText( sprintf( 'Assets: %d | FPS: %d', scalar( keys %$assets ), GetFPS() ), 10, 10, 20, DARKGRAY() );
    EndDrawing();
}
#
CloseWindow();
