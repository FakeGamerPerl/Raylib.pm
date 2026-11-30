use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - custom logging
# https://github.com/raysan5/raylib/blob/master/examples/core/core_custom_logging.c
# NOTE: raylib TraceLog is varargs and SetTraceLogCallback is exposed as opaque pointer
# in this binding; Perl custom callback is not installed here. We set log level and use
# Perl warn/printf for app logs.
SetTraceLogLevel(LOG_WARNING);
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - custom logging' );
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( 'Custom logging callback is not bindable from Perl (varargs/opaque).', 20, 20, 20, DARKGRAY() );
    DrawText( 'Using Perl warn/printf for application logs instead.',                20, 50, 20, DARKGRAY() );
    DrawText( 'Press SPACE to emit a Perl log message',                              20, 90, 20, MAROON() );
    if ( IsKeyPressed(KEY_SPACE) ) {
        my $t = scalar localtime();
        warn "[APP] SPACE pressed at $t\n";
    }
    EndDrawing();
}
CloseWindow();
