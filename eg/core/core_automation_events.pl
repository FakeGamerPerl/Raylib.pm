use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - automation events
# https://github.com/raysan5/raylib/blob/master/examples/core/core_automation_events.c
use constant GRAVITY                  => 400;
use constant PLAYER_JUMP_SPD          => 350.0;
use constant PLAYER_HOR_SPD           => 200.0;
use constant MAX_ENVIRONMENT_ELEMENTS => 5;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, "raylib [core] example - automation events" );
my $player      = { position => { x => 400, y => 280 }, speed => 0, canJump => 0 };
my @envElements = (
    { rect => { x => 0,   y => 0,   width => 1000, height => 400 }, blocking => 0, color => LIGHTGRAY() },
    { rect => { x => 0,   y => 400, width => 1000, height => 200 }, blocking => 1, color => GRAY() },
    { rect => { x => 300, y => 200, width => 400,  height => 10 },  blocking => 1, color => GRAY() },
    { rect => { x => 250, y => 300, width => 100,  height => 10 },  blocking => 1, color => GRAY() },
    { rect => { x => 650, y => 300, width => 100,  height => 10 },  blocking => 1, color => GRAY() }
);
my $camera = {
    target   => { x => $player->{position}{x}, y => $player->{position}{y} },
    offset   => { x => $screenWidth / 2.0,     y => $screenHeight / 2.0 },
    rotation => 0.0,
    zoom     => 1.0
};
my $aelist = LoadAutomationEventList(undef);
SetAutomationEventList($aelist);
my $eventRecording   = 0;
my $eventPlaying     = 0;
my $frameCounter     = 0;
my $playFrameCounter = 0;
my $currentPlayFrame = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $deltaTime = 0.015;

    # Dropped files logic
    if ( IsFileDropped() ) {
        my $droppedFiles = LoadDroppedFiles();
        if ( $droppedFiles->{count} > 0 ) {
            my $path = $droppedFiles->{paths}[0] // '';
            if ( IsFileExtension( $path, '.txt;.rae' ) ) {
                UnloadAutomationEventList($aelist);
                $aelist = LoadAutomationEventList($path);
                SetAutomationEventList($aelist);
                $eventRecording     = 0;
                $eventPlaying       = 1;
                $playFrameCounter   = 0;
                $currentPlayFrame   = 0;
                $player->{position} = { x => 400, y => 280 };
                $player->{speed}    = 0;
                $player->{canJump}  = 0;
                $camera->{target}   = { x => $player->{position}{x}, y => $player->{position}{y} };
                $camera->{offset}   = { x => GetScreenWidth() / 2.0, y => GetScreenHeight() / 2.0 };
                $camera->{rotation} = 0.0;
                $camera->{zoom}     = 1.0;
            }
        }
        UnloadDroppedFiles($droppedFiles);
    }

    # Update player
    $player->{position}{x} -= PLAYER_HOR_SPD() * $deltaTime if IsKeyDown( KEY_LEFT() );
    $player->{position}{x} += PLAYER_HOR_SPD() * $deltaTime if IsKeyDown( KEY_RIGHT() );
    if ( IsKeyDown( KEY_SPACE() ) && $player->{canJump} ) {
        $player->{speed}   = -PLAYER_JUMP_SPD();
        $player->{canJump} = 0;
    }
    my $hitObstacle = 0;
    for my $element (@envElements) {
        my $p = $player->{position};
        if ( $element->{blocking} &&
            $element->{rect}{x} <= $p->{x}                           &&
            $element->{rect}{x} + $element->{rect}{width} >= $p->{x} &&
            $element->{rect}{y} >= $p->{y}                           &&
            $element->{rect}{y} <= $p->{y} + $player->{speed} * $deltaTime ) {
            $hitObstacle     = 1;
            $player->{speed} = 0.0;
            $p->{y}          = $element->{rect}{y};
        }
    }
    if ( !$hitObstacle ) {
        $player->{position}{y} += $player->{speed} * $deltaTime;
        $player->{speed} += GRAVITY() * $deltaTime;
        $player->{canJump} = 0;
    }
    else {
        $player->{canJump} = 1;
    }
    if ( IsKeyPressed( KEY_R() ) ) {
        $player->{position} = { x => 400, y => 280 };
        $player->{speed}    = 0;
        $player->{canJump}  = 0;
        $camera->{target}   = { x => $player->{position}{x}, y => $player->{position}{y} };
        $camera->{offset}   = { x => GetScreenWidth() / 2.0, y => GetScreenHeight() / 2.0 };
        $camera->{rotation} = 0.0;
        $camera->{zoom}     = 1.0;
    }

    # Events playing
    if ($eventPlaying) {
        my $events = $aelist->{events} // [];
        while ( $currentPlayFrame < ( $aelist->{count} || 0 ) && $playFrameCounter == ( $events->[$currentPlayFrame]{frame} // -1 ) ) {
            PlayAutomationEvent( $events->[$currentPlayFrame] );
            $currentPlayFrame++;
            if ( $currentPlayFrame == ( $aelist->{count} || 0 ) ) {
                $eventPlaying     = 0;
                $currentPlayFrame = 0;
                $playFrameCounter = 0;
                print "INFO: FINISH PLAYING!\n";
                last;
            }
        }
        $playFrameCounter++;
    }

    # Update camera
    $camera->{target} = { x => $player->{position}{x}, y => $player->{position}{y} };
    $camera->{offset} = { x => GetScreenWidth() / 2.0, y => GetScreenHeight() / 2.0 };
    my ( $minX, $minY, $maxX, $maxY ) = ( 1000, 1000, -1000, -1000 );
    $camera->{zoom} += GetMouseWheelMove() * 0.05;
    $camera->{zoom} = 3.0  if $camera->{zoom} > 3.0;
    $camera->{zoom} = 0.25 if $camera->{zoom} < 0.25;
    for my $element (@envElements) {
        my $r = $element->{rect};
        $minX = $r->{x}                if $r->{x} < $minX;
        $maxX = $r->{x} + $r->{width}  if $r->{x} + $r->{width} > $maxX;
        $minY = $r->{y}                if $r->{y} < $minY;
        $maxY = $r->{y} + $r->{height} if $r->{y} + $r->{height} > $maxY;
    }
    my $max = GetWorldToScreen2D( { x => $maxX, y => $maxY }, $camera );
    my $min = GetWorldToScreen2D( { x => $minX, y => $minY }, $camera );
    $camera->{offset}{x} = $screenWidth - ( $max->{x} - $screenWidth / 2 )   if $max->{x} < $screenWidth;
    $camera->{offset}{y} = $screenHeight - ( $max->{y} - $screenHeight / 2 ) if $max->{y} < $screenHeight;
    $camera->{offset}{x} = $screenWidth / 2 - $min->{x}                      if $min->{x} > 0;
    $camera->{offset}{y} = $screenHeight / 2 - $min->{y}                     if $min->{y} > 0;

    # Events management
    if ( IsKeyPressed( KEY_S() ) ) {
        if ( !$eventPlaying ) {
            if ($eventRecording) {
                StopAutomationEventRecording();
                $eventRecording = 0;

                # Raylib may have updated the internal event buffer/count during recording.
                Raylib::_refresh_automation_event_list($aelist) if defined &Raylib::_refresh_automation_event_list;
                ExportAutomationEventList( $aelist, "automation.rae" );
                print "INFO: RECORDED FRAMES: " . int( $aelist->{count} || 0 ) . "\n";
            }
            else {
                SetAutomationEventBaseFrame(180);
                StartAutomationEventRecording();
                $eventRecording = 1;
            }
        }
    }
    elsif ( IsKeyPressed( KEY_A() ) ) {
        if ( !$eventRecording && ( ( $aelist->{count} || 0 ) > 0 ) ) {
            $eventPlaying       = 1;
            $playFrameCounter   = 0;
            $currentPlayFrame   = 0;
            $player->{position} = { x => 400, y => 280 };
            $player->{speed}    = 0;
            $player->{canJump}  = 0;
            $camera->{target}   = { x => $player->{position}{x}, y => $player->{position}{y} };
            $camera->{offset}   = { x => GetScreenWidth() / 2.0, y => GetScreenHeight() / 2.0 };
            $camera->{rotation} = 0.0;
            $camera->{zoom}     = 1.0;
        }
    }
    if ($eventRecording) {
        Raylib::_refresh_automation_event_list($aelist) if defined &Raylib::_refresh_automation_event_list;
    }
    if   ( $eventRecording || $eventPlaying ) { $frameCounter++ }
    else                                      { $frameCounter = 0; }

    # Draw
    BeginDrawing();
    ClearBackground( LIGHTGRAY() );
    BeginMode2D($camera);
    for my $element (@envElements) {
        DrawRectangleRec( $element->{rect}, $element->{color} );
    }
    DrawRectangleRec( { x => $player->{position}{x} - 20, y => $player->{position}{y} - 40, width => 40, height => 40 }, RED() );
    EndMode2D();
    DrawRectangle( 10, 10, 290, 145, Fade( SKYBLUE(), 0.5 ) );
    DrawRectangleLines( 10, 10, 290, 145, Fade( BLUE(), 0.8 ) );
    DrawText( "Controls:",                              20, 20,  10, BLACK() );
    DrawText( "- RIGHT | LEFT: Player movement",        30, 40,  10, DARKGRAY() );
    DrawText( "- SPACE: Player jump",                   30, 60,  10, DARKGRAY() );
    DrawText( "- R: Reset game state",                  30, 80,  10, DARKGRAY() );
    DrawText( "- S: START/STOP RECORDING INPUT EVENTS", 30, 110, 10, BLACK() );
    DrawText( "- A: REPLAY LAST RECORDED INPUT EVENTS", 30, 130, 10, BLACK() );

    if ($eventRecording) {
        DrawRectangle( 10, 160, 290, 30, Fade( RED(), 0.3 ) );
        DrawRectangleLines( 10, 160, 290, 30, Fade( MAROON(), 0.8 ) );
        DrawCircle( 30, 175, 10, MAROON() );
        if ( ( ( int( $frameCounter / 15 ) % 2 ) ) == 1 ) {
            DrawText( "RECORDING EVENTS... [" . int( $aelist->{count} || 0 ) . "]", 50, 170, 10, MAROON() );
        }
    }
    elsif ($eventPlaying) {
        DrawRectangle( 10, 160, 290, 30, Fade( LIME(), 0.3 ) );
        DrawRectangleLines( 10, 160, 290, 30, Fade( DARKGREEN(), 0.8 ) );
        DrawTriangle( { x => 20, y => 155 + 10 }, { x => 20, y => 155 + 30 }, { x => 40, y => 155 + 20 }, DARKGREEN() );
        if ( ( ( int( $frameCounter / 15 ) % 2 ) ) == 1 ) {
            DrawText( "PLAYING RECORDED EVENTS... [" . int($currentPlayFrame) . "]", 50, 170, 10, DARKGREEN() );
        }
    }
    EndDrawing();
}
CloseWindow();
