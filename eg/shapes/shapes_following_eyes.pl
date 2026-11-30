use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - following eyes
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_following_eyes.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - following eyes' );
my $scleraLeftPosition  = { x => GetScreenWidth() / 2.0 - 100.0, y => GetScreenHeight() / 2.0 };
my $scleraRightPosition = { x => GetScreenWidth() / 2.0 + 100.0, y => GetScreenHeight() / 2.0 };
my $scleraRadius        = 80;
my $irisLeftPosition    = { x => GetScreenWidth() / 2.0 - 100.0, y => GetScreenHeight() / 2.0 };
my $irisRightPosition   = { x => GetScreenWidth() / 2.0 + 100.0, y => GetScreenHeight() / 2.0 };
my $irisRadius          = 24;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $irisLeftPosition  = GetMousePosition();
    $irisRightPosition = GetMousePosition();
    if ( !CheckCollisionPointCircle( $irisLeftPosition, $scleraLeftPosition, $scleraRadius - $irisRadius ) ) {
        my $dx    = $irisLeftPosition->{x} - $scleraLeftPosition->{x};
        my $dy    = $irisLeftPosition->{y} - $scleraLeftPosition->{y};
        my $angle = atan2( $dy, $dx );
        my $dxx   = ( $scleraRadius - $irisRadius ) * cos($angle);
        my $dyy   = ( $scleraRadius - $irisRadius ) * sin($angle);
        $irisLeftPosition = { x => $scleraLeftPosition->{x} + $dxx, y => $scleraLeftPosition->{y} + $dyy };
    }
    if ( !CheckCollisionPointCircle( $irisRightPosition, $scleraRightPosition, $scleraRadius - $irisRadius ) ) {
        my $dx    = $irisRightPosition->{x} - $scleraRightPosition->{x};
        my $dy    = $irisRightPosition->{y} - $scleraRightPosition->{y};
        my $angle = atan2( $dy, $dx );
        my $dxx   = ( $scleraRadius - $irisRadius ) * cos($angle);
        my $dyy   = ( $scleraRadius - $irisRadius ) * sin($angle);
        $irisRightPosition = { x => $scleraRightPosition->{x} + $dxx, y => $scleraRightPosition->{y} + $dyy };
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawCircleV( $scleraLeftPosition,  $scleraRadius, LIGHTGRAY() );
    DrawCircleV( $irisLeftPosition,    $irisRadius,   BROWN() );
    DrawCircleV( $irisLeftPosition,    10,            BLACK() );
    DrawCircleV( $scleraRightPosition, $scleraRadius, LIGHTGRAY() );
    DrawCircleV( $irisRightPosition,   $irisRadius,   DARKGREEN() );
    DrawCircleV( $irisRightPosition,   10,            BLACK() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
