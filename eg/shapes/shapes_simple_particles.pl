use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - simple particles
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_simple_particles.c
use constant MAX_PARTICLES => 3000;
use constant DEG2RAD       => 3.14159265358979323846 / 180.0;
my @names        = ( 'WATER', 'SMOKE', 'FIRE' );
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - simple particles' );
my @buf          = map { { alive => 0 } } 1 .. MAX_PARTICLES;
my $head         = 0;
my $tail         = 0;
my $emissionRate = -2;
my $currentType  = 0;                                                       # 0 water 1 smoke 2 fire
my $emitter      = { x => $screenWidth / 2.0, y => $screenHeight / 2.0 };

sub add_particle {
    my $next = ( $head + 1 ) % MAX_PARTICLES;
    return undef if $next == $tail;
    my $p = $buf[$head];
    $head = $next;
    return $p;
}

sub emit_particle {
    my $p = add_particle();
    return unless $p;
    my $speed = int( rand(10) ) / 5.0;
    my $dir   = int( rand(360) ) * DEG2RAD;
    %$p = (
        type     => $currentType,
        position => { x => $emitter->{x},      y => $emitter->{y} },
        velocity => { x => $speed * cos($dir), y => $speed * sin($dir) },
        radius   => 5.0,
        color    => BLUE(),
        lifeTime => 0.0,
        alive    => 1
    );
    if    ( $currentType == 1 ) { $p->{radius} = 7.0; $p->{color} = { r => 130, g => 130, b => 130, a => 255 }; }
    elsif ( $currentType == 2 ) {
        $p->{radius}      = 10.0;
        $p->{color}       = { r => 255, g => 255, b => 0, a => 255 };
        $p->{velocity}{x} = $speed / 10.0 * cos($dir);
        $p->{velocity}{y} = $speed / 10.0 * sin($dir);
    }
}
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    if ( $emissionRate < 0 ) { emit_particle() if int( rand( -$emissionRate ) ) == 0; }
    else                     { emit_particle() for 0 .. $emissionRate; }
    my $i = $tail;
    while ( $i != $head ) {
        my $p = $buf[$i];
        $p->{lifeTime} += 1.0 / 60.0;
        if ( $p->{type} == 0 ) {
            $p->{position}{x} += $p->{velocity}{x};
            $p->{velocity}{y} += 0.2;
            $p->{position}{y} += $p->{velocity}{y};
        }
        elsif ( $p->{type} == 1 ) {
            $p->{position}{x} += $p->{velocity}{x};
            $p->{velocity}{y} -= 0.05;
            $p->{position}{y} += $p->{velocity}{y};
            $p->{radius}      += 0.5;
            $p->{color}{a}    -= 4;
            $p->{color}{a} = 0 if $p->{color}{a} < 0;
            $p->{alive}    = 0 if $p->{color}{a} < 4;
        }
        elsif ( $p->{type} == 2 ) {
            $p->{position}{x} += $p->{velocity}{x} + cos( $p->{lifeTime} * 215.0 );
            $p->{velocity}{y} -= 0.05;
            $p->{position}{y} += $p->{velocity}{y};
            $p->{radius}      -= 0.15;
            $p->{color}{g}    -= 3;
            $p->{color}{g} = 0 if $p->{color}{g} < 0;
            $p->{alive}    = 0 if $p->{radius} <= 0.02;
        }
        my $r = $p->{radius};
        if ( $p->{position}{x} < -$r || $p->{position}{x} > $screenWidth + $r || $p->{position}{y} < -$r || $p->{position}{y} > $screenHeight + $r ) {
            $p->{alive} = 0;
        }
        $i = ( $i + 1 ) % MAX_PARTICLES;
    }
    while ( $tail != $head && !$buf[$tail]{alive} ) { $tail = ( $tail + 1 ) % MAX_PARTICLES; }
    $emissionRate++ if IsKeyPressed(KEY_UP);
    $emissionRate-- if IsKeyPressed(KEY_DOWN);
    $currentType = ( $currentType == 2 ) ? 0 : $currentType + 1 if IsKeyPressed(KEY_RIGHT);
    $currentType = ( $currentType == 0 ) ? 2 : $currentType - 1 if IsKeyPressed(KEY_LEFT);
    $emitter     = GetMousePosition() if IsMouseButtonDown(MOUSE_BUTTON_LEFT);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    my $j = $tail;

    while ( $j != $head ) {
        my $p = $buf[$j];
        DrawCircleV( $p->{position}, $p->{radius}, $p->{color} ) if $p->{alive};
        $j = ( $j + 1 ) % MAX_PARTICLES;
    }
    DrawRectangle( 5, 5, 315, 75, Fade( SKYBLUE(), 0.5 ) );
    DrawRectangleLines( 5, 5, 315, 75, BLUE() );
    DrawText( 'CONTROLS:',                                             15, 15, 10, BLACK() );
    DrawText( 'UP/DOWN: Change Particle Emission Rate',                15, 35, 10, BLACK() );
    DrawText( 'LEFT/RIGHT: Change Particle Type (Water, Smoke, Fire)', 15, 55, 10, BLACK() );
    if ( $emissionRate < 0 ) {
        DrawText( sprintf( 'Particles every %d frames | Type: %s', -$emissionRate, $names[$currentType] ), 15, 95, 10, DARKGRAY() );
    }
    else { DrawText( sprintf( '%d Particles per frame | Type: %s', $emissionRate + 1, $names[$currentType] ), 15, 95, 10, DARKGRAY() ); }
    DrawFPS( $screenWidth - 80, 10 );
    EndDrawing();
}
CloseWindow();
