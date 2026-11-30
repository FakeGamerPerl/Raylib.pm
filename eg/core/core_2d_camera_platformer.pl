use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 2d camera platformer
# https://github.com/raysan5/raylib/blob/master/examples/core/core_2d_camera_platformer.c
use constant G               => 400;
use constant PLAYER_JUMP_SPD => 350.0;
use constant PLAYER_HOR_SPD  => 200.0;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 2d camera platformer' );
my $player   = { position => { x => 400, y => 280 }, speed => 0, canJump => 0 };
my @envItems = (
    { rect => { x => 0,   y => 0,   width => 1000, height => 400 }, blocking => 0, color => LIGHTGRAY() },
    { rect => { x => 0,   y => 400, width => 1000, height => 200 }, blocking => 1, color => GRAY() },
    { rect => { x => 300, y => 200, width => 400,  height => 10 },  blocking => 1, color => GRAY() },
    { rect => { x => 250, y => 300, width => 100,  height => 10 },  blocking => 1, color => GRAY() },
    { rect => { x => 650, y => 300, width => 100,  height => 10 },  blocking => 1, color => GRAY() }
);
my $camera = { target => $player->{position}, offset => { x => $screenWidth / 2.0, y => $screenHeight / 2.0 }, rotation => 0, zoom => 1.0 };

sub update_player {
    my ( $player, $env, $delta ) = @_;
    $player->{position}{x} -= PLAYER_HOR_SPD * $delta if IsKeyDown(KEY_LEFT);
    $player->{position}{x} += PLAYER_HOR_SPD * $delta if IsKeyDown(KEY_RIGHT);
    if ( IsKeyDown(KEY_SPACE) && $player->{canJump} ) { $player->{speed} = -PLAYER_JUMP_SPD; $player->{canJump} = 0; }
    my $hitObstacle = 0;
    for my $ei (@$env) {
        my $p = $player->{position};
        if ( $ei->{blocking} &&
            $ei->{rect}{x} <= $p->{x}                      &&
            $ei->{rect}{x} + $ei->{rect}{width} >= $p->{x} &&
            $ei->{rect}{y} >= $p->{y}                      &&
            $ei->{rect}{y} <= $p->{y} + $player->{speed} * $delta ) {
            $hitObstacle     = 1;
            $player->{speed} = 0;
            $p->{y}          = $ei->{rect}{y};
            last;
        }
    }
    if ( !$hitObstacle ) { $player->{position}{y} += $player->{speed} * $delta; $player->{speed} += G * $delta; $player->{canJump} = 0; }
    else                 { $player->{canJump} = 1; }
}
sub v2_sub   { my ( $a, $b ) = @_; { x => $a->{x} - $b->{x}, y => $a->{y} - $b->{y} } }
sub v2_add   { my ( $a, $b ) = @_; { x => $a->{x} + $b->{x}, y => $a->{y} + $b->{y} } }
sub v2_scale { my ( $a, $s ) = @_; { x => $a->{x} * $s, y => $a->{y} * $s } }
sub v2_len   { my ($a) = @_; sqrt( $a->{x} * $a->{x} + $a->{y} * $a->{y} ) }
my @cameraUpdaters = (
    sub { my ( $c, $p, $e, $d, $w, $h ) = @_; $c->{offset} = { x => $w / 2, y => $h / 2 }; $c->{target} = $p->{position}; },
    sub {
        my ( $c, $p, $e, $d, $w, $h ) = @_;
        $c->{target} = $p->{position};
        $c->{offset} = { x => $w / 2, y => $h / 2 };
        my ( $minX, $minY, $maxX, $maxY ) = ( 1000, 1000, -1000, -1000 );
        for my $ei (@$e) {
            $minX = $ei->{rect}{x}                       if $ei->{rect}{x} < $minX;
            $maxX = $ei->{rect}{x} + $ei->{rect}{width}  if $ei->{rect}{x} + $ei->{rect}{width} > $maxX;
            $minY = $ei->{rect}{y}                       if $ei->{rect}{y} < $minY;
            $maxY = $ei->{rect}{y} + $ei->{rect}{height} if $ei->{rect}{y} + $ei->{rect}{height} > $maxY;
        }
        my $max = GetWorldToScreen2D( { x => $maxX, y => $maxY }, $c );
        my $min = GetWorldToScreen2D( { x => $minX, y => $minY }, $c );
        $c->{offset}{x} = $w - ( $max->{x} - $w / 2 ) if $max->{x} < $w;
        $c->{offset}{y} = $h - ( $max->{y} - $h / 2 ) if $max->{y} < $h;
        $c->{offset}{x} = $w / 2 - $min->{x}          if $min->{x} > 0;
        $c->{offset}{y} = $h / 2 - $min->{y}          if $min->{y} > 0;
    },
    sub {
        my ( $c, $p, $e, $d, $w, $h ) = @_;
        state $minSpeed        = 30;
        state $minEffectLength = 10;
        state $fractionSpeed   = 0.8;
        $c->{offset} = { x => $w / 2, y => $h / 2 };
        my $diff = v2_sub( $p->{position}, $c->{target} );
        my $len  = v2_len($diff);
        if ( $len > $minEffectLength ) {
            my $speed = $fractionSpeed * $len;
            $speed = $minSpeed if $speed < $minSpeed;
            $c->{target} = v2_add( $c->{target}, v2_scale( $diff, $speed * $d / $len ) );
        }
    },
    sub {
        my ( $c, $p, $e, $d, $w, $h ) = @_;
        state $evenOutSpeed  = 700;
        state $eveningOut    = 0;
        state $evenOutTarget = 0;
        $c->{offset} = { x => $w / 2, y => $h / 2 };
        $c->{target}{x} = $p->{position}{x};
        if ($eveningOut) {
            if ( $evenOutTarget > $c->{target}{y} ) {
                $c->{target}{y} += $evenOutSpeed * $d;
                if ( $c->{target}{y} > $evenOutTarget ) { $c->{target}{y} = $evenOutTarget; $eveningOut = 0; }
            }
            else {
                $c->{target}{y} -= $evenOutSpeed * $d;
                if ( $c->{target}{y} < $evenOutTarget ) { $c->{target}{y} = $evenOutTarget; $eveningOut = 0; }
            }
        }
        else {
            if ( $p->{canJump} && $p->{speed} == 0 && $p->{position}{y} != $c->{target}{y} ) { $eveningOut = 1; $evenOutTarget = $p->{position}{y}; }
        }
    },
    sub {
        my ( $c, $p, $e, $d, $w, $h ) = @_;
        my $bbox         = { x => 0.2, y => 0.2 };
        my $bboxWorldMin = GetScreenToWorld2D( { x => ( 1 - $bbox->{x} ) * 0.5 * $w, y => ( 1 - $bbox->{y} ) * 0.5 * $h }, $c );
        my $bboxWorldMax = GetScreenToWorld2D( { x => ( 1 + $bbox->{x} ) * 0.5 * $w, y => ( 1 + $bbox->{y} ) * 0.5 * $h }, $c );
        $c->{offset}    = { x => ( 1 - $bbox->{x} ) * 0.5 * $w, y => ( 1 - $bbox->{y} ) * 0.5 * $h };
        $c->{target}{x} = $p->{position}{x}                                               if $p->{position}{x} < $bboxWorldMin->{x};
        $c->{target}{y} = $p->{position}{y}                                               if $p->{position}{y} < $bboxWorldMin->{y};
        $c->{target}{x} = $bboxWorldMin->{x} + ( $p->{position}{x} - $bboxWorldMax->{x} ) if $p->{position}{x} > $bboxWorldMax->{x};
        $c->{target}{y} = $bboxWorldMin->{y} + ( $p->{position}{y} - $bboxWorldMax->{y} ) if $p->{position}{y} > $bboxWorldMax->{y};
    }
);
my @cameraDescriptions = (
    'Follow player center',
    'Follow player center, but clamp to map edges',
    'Follow player center; smoothed',
    'Follow player center horizontally; update player center vertically after landing',
    'Player push camera on getting too close to screen edge'
);
my $cameraOption = 0;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $deltaTime = GetFrameTime();
    update_player( $player, \@envItems, $deltaTime );
    $camera->{zoom} += GetMouseWheelMove() * 0.05;
    $camera->{zoom} = 3.0  if $camera->{zoom} > 3.0;
    $camera->{zoom} = 0.25 if $camera->{zoom} < 0.25;
    if ( IsKeyPressed(KEY_R) ) { $camera->{zoom} = 1.0; $player->{position} = { x => 400, y => 280 }; $player->{speed} = 0; }
    if ( IsKeyPressed(KEY_C) ) { $cameraOption = ( $cameraOption + 1 ) % @cameraUpdaters; }
    $cameraUpdaters[$cameraOption]->( $camera, $player, \@envItems, $deltaTime, $screenWidth, $screenHeight );
    BeginDrawing();
    ClearBackground( LIGHTGRAY() );
    BeginMode2D($camera);
    DrawRectangleRec( $_->{rect},                                                                                        $_->{color} ) for @envItems;
    DrawRectangleRec( { x => $player->{position}{x} - 20, y => $player->{position}{y} - 40, width => 40, height => 40 }, RED() );
    DrawCircleV( $player->{position}, 5, GOLD() );
    EndMode2D();
    DrawText( 'Controls:',                                                    20, 20,  10, BLACK() );
    DrawText( '- Right/Left to move',                                         40, 40,  10, DARKGRAY() );
    DrawText( '- Space to jump',                                              40, 60,  10, DARKGRAY() );
    DrawText( '- Mouse Wheel to Zoom in-out, R to reset, C to change camera', 40, 80,  10, DARKGRAY() );
    DrawText( 'Current camera mode:',                                         20, 120, 10, BLACK() );
    DrawText( $cameraDescriptions[$cameraOption],                             40, 140, 10, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
