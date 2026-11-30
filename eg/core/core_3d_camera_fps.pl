use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 3d camera fps
# https://github.com/raysan5/raylib/blob/master/examples/core/core_3d_camera_fps.c
use constant MAX_COLUMNS     => 20;
use constant GRAVITY         => 32.0;
use constant MAX_SPEED       => 20.0;
use constant CROUCH_SPEED    => 5.0;
use constant JUMP_FORCE      => 12.0;
use constant MAX_ACCEL       => 150.0;
use constant FRICTION        => 0.86;
use constant AIR_DRAG        => 0.98;
use constant CONTROL         => 15.0;
use constant CROUCH_HEIGHT   => 0.0;
use constant STAND_HEIGHT    => 1.0;
use constant BOTTOM_HEIGHT   => 0.5;
use constant NORMALIZE_INPUT => 0;
sub v2_len   { my ($v) = @_; sqrt( $v->{x} * $v->{x} + $v->{y} * $v->{y} ) }
sub v2_scale { my ( $v, $s ) = @_; { x => $v->{x} * $s, y => $v->{y} * $s } }
sub v3_add   { my ( $a, $b ) = @_; { x => $a->{x} + $b->{x}, y => $a->{y} + $b->{y}, z => $a->{z} + $b->{z} } }
sub v3_sub   { my ( $a, $b ) = @_; { x => $a->{x} - $b->{x}, y => $a->{y} - $b->{y}, z => $a->{z} - $b->{z} } }
sub v3_scale { my ( $a, $s ) = @_; { x => $a->{x} * $s, y => $a->{y} * $s, z => $a->{z} * $s } }
sub v3_len   { my ($v) = @_; sqrt( $v->{x} * $v->{x} + $v->{y} * $v->{y} + $v->{z} * $v->{z} ) }
sub v3_norm  { my ($v) = @_; my $l = v3_len($v); return { x => 0, y => 0, z => 0 } if $l == 0; v3_scale( $v, 1 / $l ) }
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 3d camera fps' );
my $camera = {
    position   => { x => 0, y => 0, z => 0 },
    target     => { x => 0, y => 0, z => 0 },
    up         => { x => 0, y => 1, z => 0 },
    fovy       => 60.0,
    projection => CAMERA_PERSPECTIVE
};
my $player = { position => { x => 0, y => 1, z => 0 }, velocity => { x => 0, y => 0, z => 0 }, dir => { x => 0, y => 0, z => 0 }, isGrounded => 1 };
my @heights;
my @positions;
my @colors;

for ( 0 .. MAX_COLUMNS - 1 ) {
    push @heights, GetRandomValue( 1, 12 );
    push @positions, { x => GetRandomValue( -15, 15 ), y => 0, z => GetRandomValue( -15, 15 ) };
    push @colors, { r => GetRandomValue( 20, 255 ), g => GetRandomValue( 10, 55 ), b => 30, a => 255 };
}
my $sensitivity  = { x => 0.001, y => 0.001 };
my $lookRotation = { x => 0,     y => 0 };
my $headTimer    = 0.0;
my $walkLerp     = 0.0;
my $headLerp     = STAND_HEIGHT;
my $lean         = { x => 0, y => 0 };
DisableCursor();
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $dt         = GetFrameTime();
    my $mouseDelta = GetMouseDelta();
    $lookRotation->{x} -= $mouseDelta->{x} * $sensitivity->{x};
    $lookRotation->{y} += $mouseDelta->{y} * $sensitivity->{y};
    my $sideway   = ( ( IsKeyDown(KEY_D) ? 1 : 0 ) - ( IsKeyDown(KEY_A) ? 1 : 0 ) );
    my $forward   = ( ( IsKeyDown(KEY_W) ? 1 : 0 ) - ( IsKeyDown(KEY_S) ? 1 : 0 ) );
    my $crouching = IsKeyDown(KEY_LEFT_CONTROL);
    $player->{isGrounded} = 1 if IsKeyPressed(KEY_SPACE) && $player->{isGrounded};

    # UpdateBody
    {
        my $input = { x => $sideway, y => -$forward };
        if ( NORMALIZE_INPUT && v2_len($input) > 0 ) { $input = v2_scale( $input, 1 / v2_len($input) ); }
        my $speed = $crouching ? CROUCH_SPEED : MAX_SPEED;
        $input = v2_scale( $input, $speed * $dt );
        my $rot = $lookRotation->{x};
        $player->{dir} = { x => cos($rot), y => 0, z => sin($rot) };
        my $right   = { x => -sin($rot), y => 0, z => cos($rot) };
        my $desired = {
            x => $player->{dir}{x} * $input->{y} + $right->{x} * $input->{x},
            y => 0,
            z => $player->{dir}{z} * $input->{y} + $right->{z} * $input->{x}
        };
        my $vel       = $player->{velocity};
        my $hvel      = { x => $vel->{x}, y => 0, z => $vel->{z} };
        my $hmax      = { x => $desired->{x} / ( $dt || 1 ), y => 0, z => $desired->{z} / ( $dt || 1 ) };
        my $max_speed = v3_len($hmax);
        my $accel     = ( $max_speed > 0 ) ? ( MAX_ACCEL * ( ( $crouching ? CROUCH_SPEED : MAX_SPEED ) / MAX_SPEED ) ) : 0;
        my $hspeed    = v3_len($hvel);

        if ( $accel > 0 ) {
            $hspeed += $accel * $dt;
            $hspeed = $max_speed if $hspeed > $max_speed;
            my $ndir = v3_norm($hmax);
            $hvel = v3_scale( $ndir, $hspeed );
        }
        my $drag = $player->{isGrounded} ? FRICTION : AIR_DRAG;
        $hvel                  = v3_scale( $hvel, $drag );
        $player->{velocity}{x} = $hvel->{x};
        $player->{velocity}{z} = $hvel->{z};
        $player->{velocity}{y} -= GRAVITY * $dt;
        if ( $player->{isGrounded} && IsKeyPressed(KEY_SPACE) ) {
            $player->{velocity}{y} = JUMP_FORCE;
            $player->{isGrounded} = 0;
        }
        $player->{position}{x} += $player->{velocity}{x} * $dt;
        $player->{position}{y} += $player->{velocity}{y} * $dt;
        $player->{position}{z} += $player->{velocity}{z} * $dt;
        if ( $player->{position}{y} <= 1.0 ) {
            $player->{position}{y} = 1.0;
            $player->{velocity}{y} = 0;
            $player->{isGrounded}  = 1;
        }
    }

    # UpdateCameraFPS-like
    {
        $headLerp = $crouching ? CROUCH_HEIGHT : STAND_HEIGHT;
        $camera->{position}
            = { x => $player->{position}{x}, y => $player->{position}{y} + ( $headLerp + BOTTOM_HEIGHT ), z => $player->{position}{z} };
        $camera->{up}        = { x => 0, y => 1, z => 0 };
        $camera->{target}{x} = $camera->{position}{x} + cos( $lookRotation->{x} ) * cos( $lookRotation->{y} );
        $camera->{target}{y} = $camera->{position}{y} + sin( $lookRotation->{y} );
        $camera->{target}{z} = $camera->{position}{z} + sin( $lookRotation->{x} ) * cos( $lookRotation->{y} );
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode3D($camera);
    DrawPlane( { x => 0, y => 0, z => 0 }, { x => 32, y => 32 }, LIGHTGRAY() );
    DrawCube( { x => -16, y => 2.5, z => 0 },  1,  5, 32, BLUE() );
    DrawCube( { x =>  16, y => 2.5, z => 0 },  1,  5, 32, LIME() );
    DrawCube( { x =>  0,  y => 2.5, z => 16 }, 32, 5, 1,  GOLD() );

    for my $i ( 0 .. MAX_COLUMNS - 1 ) {
        DrawCube( { x => $positions[$i]{x}, y => $heights[$i] / 2.0, z => $positions[$i]{z} }, 2, $heights[$i], 2, $colors[$i] );
        DrawCubeWires( { x => $positions[$i]{x}, y => $heights[$i] / 2.0, z => $positions[$i]{z} }, 2, $heights[$i], 2, MAROON() );
    }
    EndMode3D();
    DrawRectangle( 5, 5, 330, 75, Fade( SKYBLUE(), 0.5 ) );
    DrawRectangleLines( 5, 5, 330, 75, BLUE() );
    DrawText( 'Controls:',                         15, 15, 10, BLACK() );
    DrawText( '- Move: W, A, S, D',                15, 30, 10, BLACK() );
    DrawText( '- Jump: Space / Crouch: Left Ctrl', 15, 45, 10, BLACK() );
    DrawText( '- Look: Mouse',                     15, 60, 10, BLACK() );
    EndDrawing();
}
CloseWindow();
