use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - collision area
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_collision_area.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - collision area' );
my $boxA             = { x => 10, y => GetScreenHeight() / 2.0 - 50, width => 200, height => 100 };
my $boxASpeedX       = 4;
my $boxB             = { x => GetScreenWidth() / 2.0 - 30, y => GetScreenHeight() / 2.0 - 30, width => 60, height => 60 };
my $boxCollision     = { x => 0, y => 0, width => 0, height => 0 };
my $screenUpperLimit = 40;
my $pause            = 0;
my $collision        = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $boxA->{x} += $boxASpeedX unless $pause;
    if ( ( $boxA->{x} + $boxA->{width} ) >= GetScreenWidth() || $boxA->{x} <= 0 ) { $boxASpeedX *= -1; }
    $boxB->{x} = GetMouseX() - $boxB->{width} / 2;
    $boxB->{y} = GetMouseY() - $boxB->{height} / 2;
    if    ( ( $boxB->{x} + $boxB->{width} ) >= GetScreenWidth() )   { $boxB->{x} = GetScreenWidth() - $boxB->{width}; }
    elsif ( $boxB->{x} <= 0 )                                       { $boxB->{x} = 0; }
    if    ( ( $boxB->{y} + $boxB->{height} ) >= GetScreenHeight() ) { $boxB->{y} = GetScreenHeight() - $boxB->{height}; }
    elsif ( $boxB->{y} <= $screenUpperLimit )                       { $boxB->{y} = $screenUpperLimit; }
    $collision    = CheckCollisionRecs( $boxA, $boxB );
    $boxCollision = GetCollisionRec( $boxA, $boxB ) if $collision;
    $pause        = !$pause                         if IsKeyPressed(KEY_SPACE);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawRectangle( 0, 0, $screenWidth, $screenUpperLimit, $collision ? RED() : BLACK() );
    DrawRectangleRec( $boxA, GOLD() );
    DrawRectangleRec( $boxB, BLUE() );

    if ($collision) {
        DrawRectangleRec( $boxCollision, LIME() );
        DrawText( 'COLLISION!', int( GetScreenWidth() / 2 - MeasureText( 'COLLISION!', 20 ) / 2 ), int( $screenUpperLimit / 2 - 10 ), 20, BLACK() );
        DrawText(
            sprintf( 'Collision Area: %d', int( $boxCollision->{width} * $boxCollision->{height} ) ),
            int( GetScreenWidth() / 2 - 100 ),
            $screenUpperLimit + 10,
            20, BLACK()
        );
    }
    DrawText( 'Press SPACE to PAUSE/RESUME', 20, $screenHeight - 35, 20, LIGHTGRAY() );
    DrawFPS( 10, 10 );
    EndDrawing();
}
CloseWindow();
