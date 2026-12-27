use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [audio] example - module playing
# https://github.com/raysan5/raylib/blob/master/examples/audio/audio_module_playing.c
my $MAX_CIRCLES  = 64;
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags( FLAG_MSAA_4X_HINT() );
InitWindow( $screenWidth, $screenHeight, 'raylib [audio] example - module playing' );
InitAudioDevice();
my @colors = ( ORANGE(), RED(), GOLD(), LIME(), BLUE(), VIOLET(), BROWN(), LIGHTGRAY(), PINK(), YELLOW(), GREEN(), SKYBLUE(), PURPLE(), BEIGE() );
my @circles;

for my $i ( reverse 0 .. $MAX_CIRCLES - 1 ) {
    my $radius = GetRandomValue( 10, 40 );
    $circles[$i] = {
        position => { x => GetRandomValue( $radius, $screenWidth - $radius ), y => GetRandomValue( $radius, $screenHeight - $radius ) },
        radius   => $radius,
        alpha    => 0.0,
        speed    => GetRandomValue( 1, 100 ) / 2000.0,
        color    => $colors[ GetRandomValue( 0, $#colors ) ]
    };
}
my $music = LoadMusicStream('resources/mini1111.xm');
$music->{looping} = 0;
my $pitch = 1.0;
PlayMusicStream($music);
my $timePlayed = 0.0;
my $pause      = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    UpdateMusicStream($music);
    if ( IsKeyPressed(KEY_SPACE) ) {
        StopMusicStream($music);
        PlayMusicStream($music);
        $pause = 0;
    }
    if ( IsKeyPressed(KEY_P) ) {
        $pause = !$pause;
        if   ($pause) { PauseMusicStream($music) }
        else          { ResumeMusicStream($music) }
    }
    if    ( IsKeyDown(KEY_DOWN) ) { $pitch -= 0.01 }
    elsif ( IsKeyDown(KEY_UP) )   { $pitch += 0.01 }
    SetMusicPitch( $music, $pitch );
    my $length = GetMusicTimeLength($music);
    $timePlayed = $length > 0 ? GetMusicTimePlayed($music) / $length * ( $screenWidth - 40 ) : 0.0;
    unless ($pause) {
        for my $i ( reverse 0 .. $MAX_CIRCLES - 1 ) {
            my $c = $circles[$i];
            $c->{alpha}  += $c->{speed};
            $c->{radius} += $c->{speed} * 10.0;
            if ( $c->{alpha} > 1.0 ) { $c->{speed} *= -1 }
            if ( $c->{alpha} <= 0.0 ) {
                $c->{alpha}       = 0.0;
                $c->{radius}      = GetRandomValue( 10,           40 );
                $c->{position}{x} = GetRandomValue( $c->{radius}, $screenWidth - $c->{radius} );
                $c->{position}{y} = GetRandomValue( $c->{radius}, $screenHeight - $c->{radius} );
                $c->{color}       = $colors[ GetRandomValue( 0, $#colors ) ];
                $c->{speed}       = GetRandomValue( 1, 100 ) / 2000.0;
            }
        }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawCircleV( $_->{position}, $_->{radius}, Fade( $_->{color}, $_->{alpha} ) ) for @circles;
    DrawRectangle( 20, $screenHeight - 32, $screenWidth - 40, 12, LIGHTGRAY() );
    DrawRectangle( 20, $screenHeight - 32, int($timePlayed),  12, MAROON() );
    DrawRectangleLines( 20, $screenHeight - 32, $screenWidth - 40, 12, GRAY() );
    DrawRectangle( 20, 20, 425, 145, WHITE() );
    DrawRectangleLines( 20, 20, 425, 145, GRAY() );
    DrawText( 'PRESS SPACE TO RESTART MUSIC',   40, 40,  20, BLACK() );
    DrawText( 'PRESS P TO PAUSE/RESUME',        40, 70,  20, BLACK() );
    DrawText( 'PRESS UP/DOWN TO CHANGE SPEED',  40, 100, 20, BLACK() );
    DrawText( sprintf( 'SPEED: %.6f', $pitch ), 40, 130, 20, MAROON() );
    EndDrawing();
}
UnloadMusicStream($music);
CloseAudioDevice();
CloseWindow();
