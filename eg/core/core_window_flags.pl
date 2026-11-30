use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - window flags
# https://github.com/raysan5/raylib/blob/master/examples/core/core_window_flags.c
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - window flags' );
my $ballPosition  = { x => GetScreenWidth() / 2.0, y => GetScreenHeight() / 2.0 };
my $ballSpeed     = { x => 5.0, y => 4.0 };
my $ballRadius    = 20;
my $framesCounter = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    ToggleFullscreen() if IsKeyPressed(KEY_F);
    if ( IsKeyPressed(KEY_R) ) {
        IsWindowState(FLAG_WINDOW_RESIZABLE) ? ClearWindowState(FLAG_WINDOW_RESIZABLE) : SetWindowState(FLAG_WINDOW_RESIZABLE);
    }
    if ( IsKeyPressed(KEY_D) ) {
        IsWindowState(FLAG_WINDOW_UNDECORATED) ? ClearWindowState(FLAG_WINDOW_UNDECORATED) : SetWindowState(FLAG_WINDOW_UNDECORATED);
    }
    if ( IsKeyPressed(KEY_H) ) {
        if ( !IsWindowState(FLAG_WINDOW_HIDDEN) ) { SetWindowState(FLAG_WINDOW_HIDDEN); $framesCounter = 0; }
    }
    if ( IsWindowState(FLAG_WINDOW_HIDDEN) ) { $framesCounter++; ClearWindowState(FLAG_WINDOW_HIDDEN) if $framesCounter >= 240; }
    if ( IsKeyPressed(KEY_N) ) {
        if ( !IsWindowState(FLAG_WINDOW_MINIMIZED) ) { MinimizeWindow(); $framesCounter = 0; }
    }
    if ( IsWindowState(FLAG_WINDOW_MINIMIZED) ) {
        $framesCounter++;
        if ( $framesCounter >= 240 ) { RestoreWindow(); $framesCounter = 0; }
    }
    if ( IsKeyPressed(KEY_M) ) { IsWindowState(FLAG_WINDOW_MAXIMIZED) ? RestoreWindow() : MaximizeWindow(); }
    if ( IsKeyPressed(KEY_U) ) {
        IsWindowState(FLAG_WINDOW_UNFOCUSED) ? ClearWindowState(FLAG_WINDOW_UNFOCUSED) : SetWindowState(FLAG_WINDOW_UNFOCUSED);
    }
    if ( IsKeyPressed(KEY_T) ) { IsWindowState(FLAG_WINDOW_TOPMOST) ? ClearWindowState(FLAG_WINDOW_TOPMOST) : SetWindowState(FLAG_WINDOW_TOPMOST); }
    if ( IsKeyPressed(KEY_A) ) {
        IsWindowState(FLAG_WINDOW_ALWAYS_RUN) ? ClearWindowState(FLAG_WINDOW_ALWAYS_RUN) : SetWindowState(FLAG_WINDOW_ALWAYS_RUN);
    }
    if ( IsKeyPressed(KEY_V) ) { IsWindowState(FLAG_VSYNC_HINT) ? ClearWindowState(FLAG_VSYNC_HINT) : SetWindowState(FLAG_VSYNC_HINT); }
    ToggleBorderlessWindowed() if IsKeyPressed(KEY_B);
    $ballPosition->{x} += $ballSpeed->{x};
    $ballPosition->{y} += $ballSpeed->{y};
    $ballSpeed->{x}    *= -1 if $ballPosition->{x} >= ( GetScreenWidth() - $ballRadius )  || $ballPosition->{x} <= $ballRadius;
    $ballSpeed->{y}    *= -1 if $ballPosition->{y} >= ( GetScreenHeight() - $ballRadius ) || $ballPosition->{y} <= $ballRadius;
    BeginDrawing();
    IsWindowState(FLAG_WINDOW_TRANSPARENT) ? ClearBackground( BLANK() ) : ClearBackground( RAYWHITE() );
    DrawCircleV( $ballPosition, $ballRadius, MAROON() );
    DrawRectangleLinesEx( { x => 0, y => 0, width => GetScreenWidth(), height => GetScreenHeight() }, 4, RAYWHITE() );
    DrawCircleV( GetMousePosition(), 10, DARKBLUE() );
    DrawFPS( 10, 10 );
    DrawText( sprintf( 'Screen Size: [%i, %i]', GetScreenWidth(), GetScreenHeight() ), 10, 40, 10, GREEN() );
    my $y = 80;

    for my $pair (
        [ FLAG_FULLSCREEN_MODE,          '[F] FLAG_FULLSCREEN_MODE' ],
        [ FLAG_WINDOW_RESIZABLE,         '[R] FLAG_WINDOW_RESIZABLE' ],
        [ FLAG_WINDOW_UNDECORATED,       '[D] FLAG_WINDOW_UNDECORATED' ],
        [ FLAG_WINDOW_HIDDEN,            '[H] FLAG_WINDOW_HIDDEN' ],
        [ FLAG_WINDOW_MINIMIZED,         '[N] FLAG_WINDOW_MINIMIZED' ],
        [ FLAG_WINDOW_MAXIMIZED,         '[M] FLAG_WINDOW_MAXIMIZED' ],
        [ FLAG_WINDOW_UNFOCUSED,         '[U] FLAG_WINDOW_UNFOCUSED' ],
        [ FLAG_WINDOW_TOPMOST,           '[T] FLAG_WINDOW_TOPMOST' ],
        [ FLAG_WINDOW_ALWAYS_RUN,        '[A] FLAG_WINDOW_ALWAYS_RUN' ],
        [ FLAG_VSYNC_HINT,               '[V] FLAG_VSYNC_HINT' ],
        [ FLAG_BORDERLESS_WINDOWED_MODE, '[B] FLAG_BORDERLESS_WINDOWED_MODE' ]
    ) {
        my ( $flag, $label ) = @$pair;
        my $on = IsWindowState($flag);
        DrawText( "$label: " . ( $on ? 'on' : 'off' ), 10, $y, 10, $on ? LIME() : MAROON() );
        $y += 20;
    }
    EndDrawing();
}
CloseWindow();
