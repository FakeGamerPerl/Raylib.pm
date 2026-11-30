use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - bullet hell
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_bullet_hell.c
use constant MAX_BULLETS => 500000;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - bullet hell' );
my @bullet;    # preallocate slots
$bullet[$_] = { position => { x => 0, y => 0 }, acceleration => { x => 0, y => 0 }, color => WHITE(), radius => 0, disabled => 1 }
    for 0 .. MAX_BULLETS - 1;
my $bulletCount         = 0;
my $bulletRadius        = 10;
my $bulletSpeed         = 3;
my $bulletRows          = 6;
my $bulletCols          = 6;
my $bulletSpacing       = 0;
my $bulletColorHue      = 0;
my $bulletDisabledColor = { r => 20, g => 20, b => 20, a => 255 };
my $bulletTextureRadius = $bulletRadius + 5.0;
my $bulletTexture       = LoadRenderTexture( int( $bulletTextureRadius * 2 ), int( $bulletTextureRadius * 2 ) );
BeginTextureMode($bulletTexture);
ClearBackground( BLANK() );
DrawCircleGradient( { x => int($bulletTextureRadius), y => int($bulletTextureRadius) }, $bulletTextureRadius, WHITE(), BLANK() );
EndTextureMode();
my $magicNumber = 0;
my $moveTimer   = 0.0;
my $base        = { position => { x => $screenWidth / 2.0, y => $screenHeight / 2.0 }, radius => 20, rotation => 0 };
my $angle       = 0.0;
my $spread      = 0.0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    $magicNumber = ( $magicNumber + 1 ) % 360;
    $moveTimer += GetFrameTime();
    $angle               = $magicNumber;
    $spread              = sin($moveTimer) * 100 * 3.14159;
    $base->{rotation}    = sin($moveTimer) * 45;
    $base->{position}{x} = ( sin($moveTimer) * $screenWidth / 3 ) + $screenWidth / 2.0;
    $bulletCount         = 0;
    for my $row ( 0 .. $bulletRows - 1 ) {
        $bulletColorHue = ( ( 360 / $bulletRows ) * $row + $magicNumber ) % 360;
        for my $col ( 0 .. $bulletCols - 1 ) {
            my $b = $bullet[$bulletCount];
            $b->{position} = {
                x => $base->{position}{x} + sin( ( 360 / $bulletCols * $col + $angle ) * 3.14159 / 180.0 ) * $spread,
                y => $base->{position}{y} + cos( ( 360 / $bulletCols * $col + $angle ) * 3.14159 / 180.0 ) * $spread
            };
            $b->{acceleration} = {
                x => sin( ( 360 / $bulletCols * $col + $angle + 90 + $base->{rotation} ) * 3.14159 / 180.0 ) * $bulletSpeed,
                y => cos( ( 360 / $bulletCols * $col + $angle + 90 + $base->{rotation} ) * 3.14159 / 180.0 ) * $bulletSpeed
            };
            $b->{color}    = ColorFromHSV( $bulletColorHue, 1.0, 1.0 );
            $b->{radius}   = $bulletRadius + ( sin( $moveTimer * 2 + $row ) * $bulletRadius / 4 );
            $b->{disabled} = 0;
            $bulletCount++;
        }
    }
    for my $i ( $bulletCount .. MAX_BULLETS - 1 ) {
        my $b = $bullet[$i];
        next if $b->{disabled};
        $b->{position}{x} += $b->{acceleration}{x};
        $b->{position}{y} += $b->{acceleration}{y};
        $b->{rotation}    += ( abs( $b->{acceleration}{x} ) + abs( $b->{acceleration}{y} ) ) * 10.0;
        $b->{disabled} = 1
            if $b->{position}{x} < -$b->{radius} * 2            ||
            $b->{position}{x} > $screenWidth + $b->{radius} * 2 ||
            $b->{position}{y} < -$b->{radius} * 2               ||
            $b->{position}{y} > $screenHeight + $b->{radius} * 2;
    }
    if ( IsKeyDown(KEY_UP) ) {
        $bulletRadius = 50 if ++$bulletRadius > 50;
        UnloadRenderTexture($bulletTexture);
        $bulletTextureRadius = $bulletRadius + 5.0;
        $bulletTexture       = LoadRenderTexture( int( $bulletTextureRadius * 2 ), int( $bulletTextureRadius * 2 ) );
        BeginTextureMode($bulletTexture);
        ClearBackground( BLANK() );
        DrawCircleGradient( { x => int($bulletTextureRadius), y => int($bulletTextureRadius) }, $bulletTextureRadius, WHITE(), BLANK() );
        EndTextureMode();
    }
    if ( IsKeyDown(KEY_DOWN) ) {
        $bulletRadius = 2 if --$bulletRadius < 2;
        UnloadRenderTexture($bulletTexture);
        $bulletTextureRadius = $bulletRadius + 5.0;
        $bulletTexture       = LoadRenderTexture( int( $bulletTextureRadius * 2 ), int( $bulletTextureRadius * 2 ) );
        BeginTextureMode($bulletTexture);
        ClearBackground( BLANK() );
        DrawCircleGradient( { x => int($bulletTextureRadius), y => int($bulletTextureRadius) }, $bulletTextureRadius, WHITE(), BLANK() );
        EndTextureMode();
    }
    $bulletRows = 20 if IsKeyDown(KEY_RIGHT) && ++$bulletRows > 20;
    $bulletCols = 20 if IsKeyDown(KEY_RIGHT) && ++$bulletCols > 20;
    $bulletRows = 1  if IsKeyDown(KEY_LEFT)  && --$bulletRows < 1;
    $bulletCols = 1  if IsKeyDown(KEY_LEFT)  && --$bulletCols < 1;
    $bulletSpeed++   if IsKeyPressed(KEY_W);
    $bulletSpeed--   if IsKeyPressed(KEY_S);
    $bulletSpeed = 1 if $bulletSpeed < 1;
    BeginDrawing();
    ClearBackground( BLACK() );

    for my $i ( 0 .. MAX_BULLETS - 1 ) {
        my $b = $bullet[$i];
        if ( $b->{disabled} ) {
            DrawTexture(
                $bulletTexture->{texture},
                int( $b->{position}{x} - $bulletTextureRadius ),
                int( $b->{position}{y} - $bulletTextureRadius ),
                $bulletDisabledColor
            );
        }
        else {
            DrawTexture(
                $bulletTexture->{texture},
                int( $b->{position}{x} - $bulletTextureRadius ),
                int( $b->{position}{y} - $bulletTextureRadius ),
                $b->{color}
            );
        }
    }
    DrawCircleV( $base->{position}, $base->{radius}, YELLOW() );
    DrawLineEx(
        $base->{position},
        {   x => $base->{position}{x} + sin( $base->{rotation} * 3.14159 / 180.0 ) * $base->{radius},
            y => $base->{position}{y} + cos( $base->{rotation} * 3.14159 / 180.0 ) * $base->{radius}
        },
        2,
        DARKBLUE()
    );
    DrawCircleV( $base->{position}, 5, DARKBLUE() );
    DrawText( sprintf( '%i BULLETS', MAX_BULLETS ), 10, 10, 20, MAROON() );
    DrawFPS( $screenWidth - 80, 10 );
    DrawText( "Up/Down: Bullet radius\nLeft/Right: Bullet rows/columns\nW/S: Bullet speed\n", 10, 30, 20, DARKGRAY() );
    EndDrawing();
}
UnloadRenderTexture($bulletTexture);
CloseWindow();
