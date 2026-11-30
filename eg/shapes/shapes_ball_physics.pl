use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - ball physics
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_ball_physics.c
use constant MAX_BALLS => 5000;
sub vec2    { { x => $_[0] + 0.0, y => $_[1] + 0.0 } }
sub v2add   { my ( $a, $b ) = @_; vec2( $a->{x} + $b->{x}, $a->{y} + $b->{y} ) }
sub v2sub   { my ( $a, $b ) = @_; vec2( $a->{x} - $b->{x}, $a->{y} - $b->{y} ) }
sub v2scale { my ( $v, $s ) = @_; vec2( $v->{x} * $s, $v->{y} * $s ) }
sub v2len   { my ($v) = @_; sqrt( $v->{x} * $v->{x} + $v->{y} * $v->{y} ) }
sub hypot2  { my ( $x, $y ) = @_; sqrt( $x * $x + $y * $y ) }
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - ball physics' );
my @balls;
push @balls,
    {
    position     => vec2( $screenWidth / 2.0, $screenHeight / 2.0 ),
    speed        => vec2( 200,                200 ),
    prevPosition => vec2( 0,                  0 ),
    radius       => 40.0,
    friction     => 0.99,
    elasticity   => 0.9,
    color        => BLUE(),
    grabbed      => 0
    };
my $ballCount   = 1;
my $grabbedBall = undef;
my $pressOffset = vec2( 0, 0 );
my $gravity     = 100.0;
my $windowPos   = GetWindowPosition();
$windowPos = vec2( $windowPos->{x}, $windowPos->{y} );
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $delta    = GetFrameTime();
    my $mp       = GetMousePosition();
    my $mousePos = vec2( $mp->{x}, $mp->{y} );
    if ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) ) {
        for ( my $i = $ballCount - 1; $i >= 0; $i-- ) {
            my $ball = $balls[$i];
            $pressOffset = vec2( $mousePos->{x} - $ball->{position}{x}, $mousePos->{y} - $ball->{position}{y} );
            if ( hypot2( $pressOffset->{x}, $pressOffset->{y} ) <= $ball->{radius} ) {
                $ball->{grabbed} = 1;
                $grabbedBall = $ball;
                last;
            }
        }
    }
    if ( IsMouseButtonReleased(MOUSE_BUTTON_LEFT) ) {
        if ( defined $grabbedBall ) {
            $grabbedBall->{grabbed} = 0;
            $grabbedBall = undef;
        }
    }
    if ( IsMouseButtonPressed(MOUSE_BUTTON_RIGHT) || ( IsKeyDown(KEY_LEFT_CONTROL) && IsMouseButtonDown(MOUSE_BUTTON_RIGHT) ) ) {
        if ( $ballCount < MAX_BALLS ) {
            push @balls,
                {
                position     => vec2( $mousePos->{x},              $mousePos->{y} ),
                speed        => vec2( GetRandomValue( -300, 300 ), GetRandomValue( -300, 300 ) ),
                prevPosition => vec2( 0,                           0 ),
                radius       => 20.0 + GetRandomValue( 0, 30 ),
                friction     => 0.99,
                elasticity   => 0.9,
                color        => { r => GetRandomValue( 0, 255 ), g => GetRandomValue( 0, 255 ), b => GetRandomValue( 0, 255 ), a => 255 },
                grabbed      => 0
                };
            $ballCount++;
        }
    }
    my $curWin = GetWindowPosition();
    $curWin = vec2( $curWin->{x}, $curWin->{y} );
    my $winDelta = v2sub( $windowPos, $curWin );
    if ( v2len($winDelta) > 5.0 ) {
        for my $i ( 0 .. $ballCount - 1 ) {
            next if $balls[$i]{grabbed};
            $balls[$i]{speed} = v2add( $balls[$i]{speed}, v2scale( $winDelta, 10.0 ) );
        }
    }
    if ( IsMouseButtonPressed(MOUSE_BUTTON_MIDDLE) ) {
        for my $i ( 0 .. $ballCount - 1 ) {
            next if $balls[$i]{grabbed};
            $balls[$i]{speed} = vec2( GetRandomValue( -2000, 2000 ), GetRandomValue( -2000, 2000 ) );
        }
    }
    $gravity += GetMouseWheelMove() * 5;
    for my $i ( 0 .. $ballCount - 1 ) {
        my $ball = $balls[$i];
        if ( !$ball->{grabbed} ) {
            $ball->{position}{x} += $ball->{speed}{x} * $delta;
            $ball->{position}{y} += $ball->{speed}{y} * $delta;
            if ( ( $ball->{position}{x} + $ball->{radius} ) >= $screenWidth ) {
                $ball->{position}{x} = $screenWidth - $ball->{radius};
                $ball->{speed}{x}    = -$ball->{speed}{x} * $ball->{elasticity};
            }
            elsif ( ( $ball->{position}{x} - $ball->{radius} ) <= 0 ) {
                $ball->{position}{x} = $ball->{radius};
                $ball->{speed}{x}    = -$ball->{speed}{x} * $ball->{elasticity};
            }
            if ( ( $ball->{position}{y} + $ball->{radius} ) >= $screenHeight ) {
                $ball->{position}{y} = $screenHeight - $ball->{radius};
                $ball->{speed}{y}    = -$ball->{speed}{y} * $ball->{elasticity};
            }
            elsif ( ( $ball->{position}{y} - $ball->{radius} ) <= 0 ) {
                $ball->{position}{y} = $ball->{radius};
                $ball->{speed}{y}    = -$ball->{speed}{y} * $ball->{elasticity};
            }
            $ball->{speed}{x} = $ball->{speed}{x} * $ball->{friction};
            $ball->{speed}{y} = $ball->{speed}{y} * $ball->{friction} + $gravity;
        }
        else {
            $ball->{position}     = vec2( $mousePos->{x} - $pressOffset->{x}, $mousePos->{y} - $pressOffset->{y} );
            $ball->{speed}{x}     = ( $ball->{position}{x} - $ball->{prevPosition}{x} ) / $delta if $delta;
            $ball->{speed}{y}     = ( $ball->{position}{y} - $ball->{prevPosition}{y} ) / $delta if $delta;
            $ball->{prevPosition} = vec2( $ball->{position}{x}, $ball->{position}{y} );
        }
    }
    $windowPos = $curWin;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    for my $i ( 0 .. $ballCount - 1 ) {
        DrawCircleV( $balls[$i]{position}, $balls[$i]{radius}, $balls[$i]{color} );
        DrawCircleLinesV( $balls[$i]{position}, $balls[$i]{radius}, BLACK() );
    }
    DrawText( 'grab a ball by pressing with the mouse and throw it by releasing',            10, 10,                     10, DARKGRAY() );
    DrawText( 'right click to create new balls (keep left control pressed to create a lot)', 10, 30,                     10, DARKGRAY() );
    DrawText( 'use mouse wheel to change gravity',                                           10, 50,                     10, DARKGRAY() );
    DrawText( 'middle click to shake',                                                       10, 70,                     10, DARKGRAY() );
    DrawText( sprintf( 'BALL COUNT: %d', $ballCount ),                                       10, GetScreenHeight() - 70, 20, BLACK() );
    DrawText( sprintf( 'GRAVITY: %.2f', $gravity ),                                          10, GetScreenHeight() - 40, 20, BLACK() );
    EndDrawing();
}
CloseWindow();
