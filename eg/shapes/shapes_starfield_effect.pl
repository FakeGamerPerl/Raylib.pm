use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - starfield effect
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_starfield_effect.c
sub clampf { my ( $v, $lo, $hi ) = @_; $v < $lo ? $lo : $v > $hi ? $hi : $v }
sub lerpf  { my ( $a, $b,  $t )  = @_; $a + ( $b - $a ) * $t }
use constant STAR_COUNT => 420;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - starfield effect' );
my $bgColor   = ColorLerp( DARKBLUE(), BLACK(), 0.69 );
my $speed     = 10.0 / 9.0;
my $drawLines = 1;
my @stars;

for ( 1 .. STAR_COUNT ) {
    push @stars,
        {
        x => GetRandomValue( -$screenWidth / 2,  $screenWidth / 2 ) + 0.0,
        y => GetRandomValue( -$screenHeight / 2, $screenHeight / 2 ) + 0.0,
        z => 1.0
        };
}
my @screenPos = map { { x => 0, y => 0 } } 1 .. STAR_COUNT;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $wheel = GetMouseWheelMove();
    if ( int($wheel) != 0 ) { $speed += 2.0 * $wheel / 9.0; }
    $speed     = 0.1         if $speed < 0.0;
    $speed     = 2.0         if $speed > 2.0;
    $drawLines = !$drawLines if IsKeyPressed(KEY_SPACE);
    my $dt = GetFrameTime();
    for my $i ( 0 .. STAR_COUNT - 1 ) {
        $stars[$i]{z} -= $dt * $speed;
        $screenPos[$i] = { x => $screenWidth * 0.5 + $stars[$i]{x} / $stars[$i]{z}, y => $screenHeight * 0.5 + $stars[$i]{y} / $stars[$i]{z} };
        if ( $stars[$i]{z} < 0.0 ||
            $screenPos[$i]{x} < 0            ||
            $screenPos[$i]{y} < 0            ||
            $screenPos[$i]{x} > $screenWidth ||
            $screenPos[$i]{y} > $screenHeight ) {
            $stars[$i] = {
                x => GetRandomValue( -$screenWidth / 2,  $screenWidth / 2 ) + 0.0,
                y => GetRandomValue( -$screenHeight / 2, $screenHeight / 2 ) + 0.0,
                z => 1.0
            };
        }
    }
    BeginDrawing();
    ClearBackground($bgColor);
    for my $i ( 0 .. STAR_COUNT - 1 ) {
        if ($drawLines) {
            my $t = clampf( $stars[$i]{z} + 1.0 / 32.0, 0.0, 1.0 );
            if ( ( $t - $stars[$i]{z} ) > 1e-3 ) {
                my $startPos = { x => $screenWidth * 0.5 + $stars[$i]{x} / $t, y => $screenHeight * 0.5 + $stars[$i]{y} / $t };
                DrawLineV( $startPos, $screenPos[$i], RAYWHITE() );
            }
        }
        else {
            my $radius = lerpf( $stars[$i]{z}, 1.0, 5.0 );
            DrawCircleV( $screenPos[$i], $radius, RAYWHITE() );
        }
    }
    DrawText( sprintf( '[MOUSE WHEEL] Current Speed: %.0f', 9.0 * $speed / 2.0 ),               10, 40, 20, RAYWHITE() );
    DrawText( sprintf( '[SPACE] Current draw mode: %s',     $drawLines ? 'Lines' : 'Circles' ), 10, 70, 20, RAYWHITE() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
