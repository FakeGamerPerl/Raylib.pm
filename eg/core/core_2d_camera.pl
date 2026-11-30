use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - 2d camera
# https://github.com/raysan5/raylib/blob/master/examples/core/core_2d_camera.c
my $MAX_BUILDINGS = 100;
my $screenWidth   = 800;
my $screenHeight  = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - 2d camera' );
my $player = { x => 400, y => 280, width => 40, height => 40 };
my @buildings;
my $spacing = 0;

for my $i ( 0 .. $MAX_BUILDINGS - 1 ) {
    my $h = GetRandomValue( 100, 800 );
    push @buildings,
        {
        rect  => { x => -6000 + $spacing, y => $screenHeight - 130 - $h, width => GetRandomValue( 50, 200 ), height => $h },
        color => { r => GetRandomValue( 200, 240 ), g => GetRandomValue( 200, 240 ), b => GetRandomValue( 200, 250 ), a => 255 }
        };
    $spacing += $buildings[-1]{rect}{width};
}
my $camera = {
    target   => { x => $player->{x} + 20, y => $player->{y} + 20 },
    offset   => { x => $screenWidth / 2,  y => $screenHeight / 2 },
    rotation => 0.0,
    zoom     => 1.0
};
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $player->{x} -= 2 if IsKeyDown(KEY_LEFT);
    $player->{x} += 2 if IsKeyDown(KEY_RIGHT);
    $camera->{target} = { x => $player->{x} + 20, y => $player->{y} + 20 };
    $camera->{rotation} -= 1 if IsKeyDown(KEY_A);
    $camera->{rotation} += 1 if IsKeyDown(KEY_S);
    $camera->{rotation} =  40 if $camera->{rotation} > 40;
    $camera->{rotation} = -40 if $camera->{rotation} < -40;
    $camera->{zoom} += GetMouseWheelMove() * 0.05;
    $camera->{zoom}     = 3.0 if $camera->{zoom} > 3.0;
    $camera->{zoom}     = 0.1 if $camera->{zoom} < 0.1;
    $camera->{zoom}     = 1.0 if IsKeyPressed(KEY_R);
    $camera->{rotation} = 0.0 if IsKeyPressed(KEY_R);
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    BeginMode2D($camera);
    DrawRectangle( -6000, 320, 13000, 8000, DARKGRAY() );
    DrawRectangleRec( $_->{rect}, $_->{color} ) for @buildings;
    DrawRectangleRec( $player,    RED() );
    DrawLine( int( $camera->{target}{x} ), -$screenHeight * 10,         int( $camera->{target}{x} ), $screenHeight * 10,          GREEN() );
    DrawLine( -$screenWidth * 10,          int( $camera->{target}{y} ), $screenWidth * 10,           int( $camera->{target}{y} ), GREEN() );
    EndMode2D();
    DrawText( 'SCREEN AREA', 640, 10, 20, RED() );
    DrawRectangle( 0,                0,                 $screenWidth, 5,                  RED() );
    DrawRectangle( 0,                5,                 5,            $screenHeight - 10, RED() );
    DrawRectangle( $screenWidth - 5, 5,                 5,            $screenHeight - 10, RED() );
    DrawRectangle( 0,                $screenHeight - 5, $screenWidth, 5,                  RED() );
    DrawRectangle( 10,               10,                250,          113,                Fade( SKYBLUE(), 0.5 ) );
    DrawRectangleLines( 10, 10, 250, 113, BLUE() );
    DrawText( 'Free 2d camera controls:',       20, 20,  10, BLACK() );
    DrawText( '- Right/Left to move Offset',    40, 40,  10, DARKGRAY() );
    DrawText( '- Mouse Wheel to Zoom in-out',   40, 60,  10, DARKGRAY() );
    DrawText( '- A / S to Rotate',              40, 80,  10, DARKGRAY() );
    DrawText( '- R to reset Zoom and Rotation', 40, 100, 10, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
