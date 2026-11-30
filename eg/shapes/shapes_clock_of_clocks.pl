use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - clock of clocks
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_clock_of_clocks.c
sub clampf { my ( $v, $lo, $hi ) = @_; return $v < $lo ? $lo : $v > $hi ? $hi : $v; }
sub lerpf  { my ( $a, $b,  $t )  = @_; return $a + ( $b - $a ) * $t; }
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_MSAA_4X_HINT);
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - clock of clocks' );
my $bgColor          = ColorLerp( DARKBLUE(), BLACK(),    0.75 );
my $handsColor       = ColorLerp( YELLOW(),   RAYWHITE(), 0.25 );
my $clockFaceSize    = 24.0;
my $clockFaceSpacing = 8.0;
my $sectionSpacing   = 16.0;
my $TL               = { x => 0.0,   y => 90.0 };
my $TR               = { x => 90.0,  y => 180.0 };
my $BR               = { x => 180.0, y => 270.0 };
my $BL               = { x => 0.0,   y => 270.0 };
my $HH               = { x => 0.0,   y => 180.0 };
my $VV               = { x => 90.0,  y => 270.0 };
my $ZZ               = { x => 135.0, y => 135.0 };
my @digitAngles      = (
    [ $TL, $HH, $HH, $TR, $VV, $TL, $TR, $VV, $VV, $VV, $VV, $VV, $VV, $VV, $VV, $VV, $VV, $BL, $BR, $VV, $BL, $HH, $HH, $BR ],    # 0
    [ $TL, $HH, $TR, $ZZ, $BL, $TR, $VV, $ZZ, $ZZ, $VV, $VV, $ZZ, $ZZ, $VV, $VV, $ZZ, $TL, $BR, $BL, $TR, $BL, $HH, $HH, $BR ],    # 1
    [ $TL, $HH, $HH, $TR, $BL, $HH, $TR, $VV, $TL, $HH, $BR, $VV, $VV, $TL, $HH, $BR, $VV, $BL, $HH, $TR, $BL, $HH, $HH, $BR ],    # 2
    [ $TL, $HH, $HH, $TR, $BL, $HH, $TR, $VV, $TL, $HH, $BR, $VV, $BL, $HH, $TR, $VV, $TL, $HH, $BR, $VV, $BL, $HH, $HH, $BR ],    # 3
    [ $TL, $TR, $TL, $TR, $VV, $VV, $VV, $VV, $VV, $BL, $BR, $VV, $BL, $HH, $TR, $VV, $ZZ, $ZZ, $VV, $VV, $ZZ, $ZZ, $BL, $BR ],    # 4
    [ $TL, $HH, $HH, $TR, $VV, $TL, $HH, $BR, $VV, $BL, $HH, $TR, $BL, $HH, $TR, $VV, $TL, $HH, $BR, $VV, $BL, $HH, $HH, $BR ],    # 5
    [ $TL, $HH, $HH, $TR, $VV, $TL, $HH, $BR, $VV, $BL, $HH, $TR, $VV, $TL, $TR, $VV, $VV, $BL, $BR, $VV, $BL, $HH, $HH, $BR ],    # 6
    [ $TL, $HH, $HH, $TR, $BL, $HH, $TR, $VV, $ZZ, $ZZ, $VV, $VV, $ZZ, $ZZ, $VV, $VV, $ZZ, $ZZ, $VV, $VV, $ZZ, $ZZ, $BL, $BR ],    # 7
    [ $TL, $HH, $HH, $TR, $VV, $TL, $TR, $VV, $VV, $BL, $BR, $VV, $VV, $TL, $TR, $VV, $VV, $BL, $BR, $VV, $BL, $HH, $HH, $BR ],    # 8
    [ $TL, $HH, $HH, $TR, $VV, $TL, $TR, $VV, $VV, $BL, $BR, $VV, $BL, $HH, $TR, $VV, $TL, $HH, $BR, $VV, $BL, $HH, $HH, $BR ],    # 9
);
my $handsMoveDuration = 0.5;
my $prevSeconds       = -1;
my @currentAngles     = map {
    [ map { { x => 0.0, y => 0.0 } } 0 .. 23 ]
} 0 .. 5;
my @srcAngles = map {
    [ map { { x => 0.0, y => 0.0 } } 0 .. 23 ]
} 0 .. 5;
my @dstAngles = map {
    [ map { { x => 0.0, y => 0.0 } } 0 .. 23 ]
} 0 .. 5;
my $handsMoveTimer = 0.0;
my $hourMode       = 24;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my ( $sec, $min, $hour ) = localtime();
    if ( $sec != $prevSeconds ) {
        $prevSeconds = $sec;
        my $clockDigits = sprintf( '%02d%02d%02d', $hour % $hourMode, $min, $sec );
        for my $digit ( 0 .. 5 ) {
            my $d = substr( $clockDigits, $digit, 1 );
            for my $cell ( 0 .. 23 ) {
                $srcAngles[$digit][$cell] = { %{ $currentAngles[$digit][$cell] } };
                my $target = $digitAngles[$d][$cell];
                $dstAngles[$digit][$cell] = { x => $target->{x}, y => $target->{y} };
                if ( $digit == 0 && $hourMode == 12 && substr( $clockDigits, 0, 1 ) eq '0' ) {
                    $dstAngles[$digit][$cell] = { x => $ZZ->{x}, y => $ZZ->{y} };
                }
                $srcAngles[$digit][$cell]{x} -= 360.0 if $srcAngles[$digit][$cell]{x} > $dstAngles[$digit][$cell]{x};
                $srcAngles[$digit][$cell]{y} -= 360.0 if $srcAngles[$digit][$cell]{y} > $dstAngles[$digit][$cell]{y};
            }
        }
        $handsMoveTimer = -GetFrameTime();
    }
    if ( $handsMoveTimer < $handsMoveDuration ) {
        $handsMoveTimer = clampf( $handsMoveTimer + GetFrameTime(), 0, $handsMoveDuration );
        my $t = $handsMoveTimer / $handsMoveDuration;
        $t = $t * $t * ( 3.0 - 2.0 * $t );
        for my $digit ( 0 .. 5 ) {
            for my $cell ( 0 .. 23 ) {
                $currentAngles[$digit][$cell]{x} = lerpf( $srcAngles[$digit][$cell]{x}, $dstAngles[$digit][$cell]{x}, $t );
                $currentAngles[$digit][$cell]{y} = lerpf( $srcAngles[$digit][$cell]{y}, $dstAngles[$digit][$cell]{y}, $t );
            }
        }
    }
    $hourMode = 36 - $hourMode if IsKeyPressed(KEY_SPACE);
    BeginDrawing();
    ClearBackground($bgColor);
    DrawText( sprintf( '%d-h mode, space to change', $hourMode ), 10, 30, 20, RAYWHITE() );
    my $xOffset = 4.0;
    for my $digit ( 0 .. 5 ) {
        for my $row ( 0 .. 5 ) {
            for my $col ( 0 .. 3 ) {
                my $centre = {
                    x => $xOffset + $col * ( $clockFaceSize + $clockFaceSpacing ) + $clockFaceSize * 0.5,
                    y => 100 + $row * ( $clockFaceSize + $clockFaceSpacing ) + $clockFaceSize * 0.5
                };
                DrawRing( $centre, $clockFaceSize * 0.5 - 2.0, $clockFaceSize * 0.5, 0, 360, 24, DARKGRAY() );
                DrawRectanglePro(
                    { x => $centre->{x}, y => $centre->{y}, width => $clockFaceSize * 0.5 + 4.0, height => 4.0 },
                    { x => 2.0, y => 2.0 },
                    $currentAngles[$digit][ $row * 4 + $col ]{x}, $handsColor
                );
                DrawRectanglePro(
                    { x => $centre->{x}, y => $centre->{y}, width => $clockFaceSize * 0.5 + 2.0, height => 4.0 },
                    { x => 2.0, y => 2.0 },
                    $currentAngles[$digit][ $row * 4 + $col ]{y}, $handsColor
                );
            }
        }
        $xOffset += ( $clockFaceSize + $clockFaceSpacing ) * 4;
        if ( $digit % 2 == 1 ) {
            DrawRing( { x => $xOffset + 4.0, y => 160.0 }, 6.0, 8.0, 0.0, 360.0, 24, $handsColor );
            DrawRing( { x => $xOffset + 4.0, y => 225.0 }, 6.0, 8.0, 0.0, 360.0, 24, $handsColor );
            $xOffset += $sectionSpacing;
        }
    }
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
