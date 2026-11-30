use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - easings rectangles
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_easings_rectangles.c
sub EaseCircOut { my ( $t, $b, $c, $d ) = @_; $t = $t / $d - 1; return $c * sqrt( 1 - $t * $t ) + $b; }
sub EaseLinearIn { my ( $t, $b, $c, $d ) = @_; return $c * $t / $d + $b; }
use constant RECS_WIDTH          => 50;
use constant RECS_HEIGHT         => 50;
use constant MAX_RECS_X          => int( 800 / RECS_WIDTH );
use constant MAX_RECS_Y          => int( 450 / RECS_HEIGHT );
use constant PLAY_TIME_IN_FRAMES => 240;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - easings rectangles' );
my @recs;

for my $y ( 0 .. MAX_RECS_Y - 1 ) {
    for my $x ( 0 .. MAX_RECS_X - 1 ) {
        push @recs,
            { x => RECS_WIDTH / 2.0 + RECS_WIDTH * $x, y => RECS_HEIGHT / 2.0 + RECS_HEIGHT * $y, width => RECS_WIDTH, height => RECS_HEIGHT };
    }
}
my $rotation      = 0.0;
my $framesCounter = 0;
my $state         = 0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ( $state == 0 ) {
        $framesCounter++;
        for my $i ( 0 .. $#recs ) {
            $recs[$i]{height} = EaseCircOut( $framesCounter, RECS_HEIGHT, -RECS_HEIGHT, PLAY_TIME_IN_FRAMES );
            $recs[$i]{width}  = EaseCircOut( $framesCounter, RECS_WIDTH,  -RECS_WIDTH,  PLAY_TIME_IN_FRAMES );
            $recs[$i]{height} = 0 if $recs[$i]{height} < 0;
            $recs[$i]{width}  = 0 if $recs[$i]{width} < 0;
            $state            = 1 if $recs[$i]{height} == 0 && $recs[$i]{width} == 0;
        }
        $rotation = EaseLinearIn( $framesCounter, 0.0, 360.0, PLAY_TIME_IN_FRAMES );
    }
    elsif ( $state == 1 && IsKeyPressed(KEY_SPACE) ) {
        $framesCounter = 0;
        for my $r (@recs) { $r->{height} = RECS_HEIGHT; $r->{width} = RECS_WIDTH; }
        $state = 0;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ( $state == 0 ) {
        for my $r (@recs) {
            DrawRectanglePro( $r, { x => $r->{width} / 2, y => $r->{height} / 2 }, $rotation, RED() );
        }
    }
    elsif ( $state == 1 ) {
        DrawText( 'PRESS [SPACE] TO PLAY AGAIN!', 240, 200, 20, GRAY() );
    }
    EndDrawing();
}
CloseWindow();
