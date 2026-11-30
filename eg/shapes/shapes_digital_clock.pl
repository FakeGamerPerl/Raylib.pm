use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - digital clock
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_digital_clock.c
use constant CLOCK_ANALOG  => 0;
use constant CLOCK_DIGITAL => 1;
sub deg2rad { $_[0] * 3.14159265358979323846 / 180.0 }

sub update_clock {
    my ($clock) = @_;
    my ( $sec, $min, $hour ) = localtime();
    $clock->{second}{value} = $sec;
    $clock->{minute}{value} = $min;
    $clock->{hour}{value}   = $hour;
    $clock->{hour}{angle}   = ( $hour % 12 ) * 180.0 / 6.0;
    $clock->{hour}{angle} += ( $min % 60 ) * 30 / 60.0;
    $clock->{hour}{angle} -= 90;
    $clock->{minute}{angle} = ( $min % 60 ) * 6.0;
    $clock->{minute}{angle} += ( $sec % 60 ) * 6 / 60.0;
    $clock->{minute}{angle} -= 90;
    $clock->{second}{angle} = ( $sec % 60 ) * 6.0;
    $clock->{second}{angle} -= 90;
}

sub draw_display_segment {
    my ( $center, $length, $thick, $vertical, $color ) = @_;
    my @pts;
    if ( !$vertical ) {
        @pts = (
            { x => $center->{x} - $length / 2.0 - $thick / 2.0, y => $center->{y} },
            { x => $center->{x} - $length / 2.0,                y => $center->{y} + $thick / 2.0 },
            { x => $center->{x} - $length / 2.0,                y => $center->{y} - $thick / 2.0 },
            { x => $center->{x} + $length / 2.0,                y => $center->{y} + $thick / 2.0 },
            { x => $center->{x} + $length / 2.0,                y => $center->{y} - $thick / 2.0 },
            { x => $center->{x} + $length / 2.0 + $thick / 2.0, y => $center->{y} }
        );
    }
    else {
        @pts = (
            { x => $center->{x},                y => $center->{y} - $length / 2.0 - $thick / 2.0 },
            { x => $center->{x} - $thick / 2.0, y => $center->{y} - $length / 2.0 },
            { x => $center->{x} + $thick / 2.0, y => $center->{y} - $length / 2.0 },
            { x => $center->{x} - $thick / 2.0, y => $center->{y} + $length / 2.0 },
            { x => $center->{x} + $thick / 2.0, y => $center->{y} + $length / 2.0 },
            { x => $center->{x},                y => $center->{y} + $length / 2.0 + $thick / 2.0 }
        );
    }

    # Triangle strip: (0,1,2),(2,1,3),(2,3,4),(4,3,5)
    DrawTriangle( $pts[0], $pts[1], $pts[2], $color );
    DrawTriangle( $pts[2], $pts[1], $pts[3], $color );
    DrawTriangle( $pts[2], $pts[3], $pts[4], $color );
    DrawTriangle( $pts[4], $pts[3], $pts[5], $color );
}

sub draw_7s_display {
    my ( $position, $segments, $colorOn, $colorOff ) = @_;
    my $segmentLen    = 60;
    my $segmentThick  = 20;
    my $offsetYAdjust = $segmentThick * 0.3;
    my $c             = sub { $_[0] ? $colorOn : $colorOff };

    # A
    draw_display_segment( { x => $position->{x} + $segmentThick + $segmentLen / 2.0, y => $position->{y} + $segmentThick },
        $segmentLen, $segmentThick, 0, $c->( $segments & 0b00000001 ) );

    # B
    draw_display_segment(
        {   x => $position->{x} + $segmentThick + $segmentLen + $segmentThick / 2.0,
            y => $position->{y} + 2 * $segmentThick + $segmentLen / 2.0 - $offsetYAdjust
        },
        $segmentLen,
        $segmentThick,
        1,
        $c->( $segments & 0b00000010 )
    );

    # C
    draw_display_segment(
        {   x => $position->{x} + $segmentThick + $segmentLen + $segmentThick / 2.0,
            y => $position->{y} + 4 * $segmentThick + $segmentLen + $segmentLen / 2.0 - 3 * $offsetYAdjust
        },
        $segmentLen,
        $segmentThick,
        1,
        $c->( $segments & 0b00000100 )
    );

    # D
    draw_display_segment(
        { x => $position->{x} + $segmentThick + $segmentLen / 2.0, y => $position->{y} + 5 * $segmentThick + 2 * $segmentLen - 4 * $offsetYAdjust },
        $segmentLen, $segmentThick, 0, $c->( $segments & 0b00001000 ) );

    # E
    draw_display_segment(
        { x => $position->{x} + $segmentThick / 2.0, y => $position->{y} + 4 * $segmentThick + $segmentLen + $segmentLen / 2.0 - 3 * $offsetYAdjust },
        $segmentLen, $segmentThick, 1, $c->( $segments & 0b00010000 )
    );

    # F
    draw_display_segment( { x => $position->{x} + $segmentThick / 2.0, y => $position->{y} + 2 * $segmentThick + $segmentLen / 2.0 - $offsetYAdjust },
        $segmentLen, $segmentThick, 1, $c->( $segments & 0b00100000 ) );

    # G
    draw_display_segment(
        { x => $position->{x} + $segmentThick + $segmentLen / 2.0, y => $position->{y} + 3 * $segmentThick + $segmentLen - 2 * $offsetYAdjust },
        $segmentLen, $segmentThick, 0, $c->( $segments & 0b01000000 ) );
}
my %DIGITS = (
    0 => 0b00111111,
    1 => 0b00000110,
    2 => 0b01011011,
    3 => 0b01001111,
    4 => 0b01100110,
    5 => 0b01101101,
    6 => 0b01111101,
    7 => 0b00000111,
    8 => 0b01111111,
    9 => 0b01101111
);

sub draw_display_value {
    my ( $position, $value, $colorOn, $colorOff ) = @_;
    my $seg = $DIGITS{$value};
    draw_7s_display( $position, $seg, $colorOn, $colorOff ) if defined $seg;
}

sub draw_clock_analog {
    my ( $clock, $position ) = @_;
    DrawCircleV( $position, $clock->{second}{length} + 40.0, LIGHTGRAY() );
    DrawCircleV( $position, 12.0,                            GRAY() );
    for my $i ( 0 .. 59 ) {
        my $a     = deg2rad( 6.0 * $i - 90.0 );
        my $inner = $clock->{second}{length} + ( ( $i % 5 ) ? 10 : 6 );
        my $outer = $clock->{second}{length} + 20;
        DrawLineEx(
            { x => $position->{x} + $inner * cos($a), y => $position->{y} + $inner * sin($a) },
            { x => $position->{x} + $outer * cos($a), y => $position->{y} + $outer * sin($a) },
            ( $i % 5 ) ? 1.0 : 3.0,
            DARKGRAY()
        );
    }
    for my $hand (qw(second minute hour)) {
        my $h = $clock->{$hand};
        DrawRectanglePro(
            { x => $position->{x}, y => $position->{y}, width => $h->{length} + 0.0, height => $h->{thickness} + 0.0 },
            { x => 0.0, y => $h->{thickness} / 2.0 },
            $h->{angle}, $h->{color}
        );
    }
}

sub draw_clock_digital {
    my ( $clock, $position ) = @_;
    my $off = Fade( LIGHTGRAY(), 0.3 );
    draw_display_value( { x => $position->{x}, y => $position->{y} }, int( $clock->{hour}{value} / 10 ), RED(), $off );
    draw_display_value( { x => $position->{x} + 120, y => $position->{y} }, int( $clock->{hour}{value} % 10 ), RED(), $off );
    my $dot = ( $clock->{second}{value} % 2 ) ? RED() : $off;
    DrawCircle( int( $position->{x} + 240 ), int( $position->{y} + 70 ),  12, $dot );
    DrawCircle( int( $position->{x} + 240 ), int( $position->{y} + 150 ), 12, $dot );
    draw_display_value( { x => $position->{x} + 260, y => $position->{y} }, int( $clock->{minute}{value} / 10 ), RED(), $off );
    draw_display_value( { x => $position->{x} + 380, y => $position->{y} }, int( $clock->{minute}{value} % 10 ), RED(), $off );
    DrawCircle( int( $position->{x} + 500 ), int( $position->{y} + 70 ),  12, $dot );
    DrawCircle( int( $position->{x} + 500 ), int( $position->{y} + 150 ), 12, $dot );
    draw_display_value( { x => $position->{x} + 520, y => $position->{y} }, int( $clock->{second}{value} / 10 ), RED(), $off );
    draw_display_value( { x => $position->{x} + 640, y => $position->{y} }, int( $clock->{second}{value} % 10 ), RED(), $off );
}
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_MSAA_4X_HINT);
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - digital clock' );
my $clockMode = CLOCK_DIGITAL;
my $clock     = {
    second => { value => 0, angle => 45, length => 140, thickness => 3, color => MAROON() },
    minute => { value => 0, angle => 10, length => 130, thickness => 7, color => DARKGRAY() },
    hour   => { value => 0, angle => 0,  length => 100, thickness => 7, color => BLACK() }
};
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    if ( IsKeyPressed(KEY_SPACE) ) {
        $clockMode = $clockMode == CLOCK_DIGITAL ? CLOCK_ANALOG : CLOCK_DIGITAL;
    }
    update_clock($clock);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    if ( $clockMode == CLOCK_ANALOG ) {
        draw_clock_analog( $clock, { x => 400, y => 240 } );
    }
    else {
        draw_clock_digital( $clock, { x => 30, y => 60 } );
        my $clockTime = sprintf( '%02d:%02d:%02d', $clock->{hour}{value}, $clock->{minute}{value}, $clock->{second}{value} );
        DrawText( $clockTime, int( GetScreenWidth() / 2 - MeasureText( $clockTime, 150 ) / 2 ), 300, 150, BLACK() );
    }
    DrawText( sprintf( 'Press [SPACE] to switch clock mode: %s', $clockMode == CLOCK_DIGITAL ? 'DIGITAL CLOCK' : 'ANALOGUE CLOCK' ),
        10, 10, 20, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
