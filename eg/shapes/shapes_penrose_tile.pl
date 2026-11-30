use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - penrose tile
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_penrose_tile.c
use constant DEG2RAD => 3.14159265358979323846 / 180.0;
my @turtleStack;
sub push_turtle { push @turtleStack, { %{ $_[0] } }; }
sub pop_turtle  { return @turtleStack ? pop @turtleStack : { origin => { x => 0, y => 0 }, angle => 0 }; }

sub build_production_step {
    my ($ls) = @_;
    my $new = '';
    for my $ch ( split //, $ls->{production} ) {
        if    ( $ch eq 'W' ) { $new .= $ls->{ruleW}; }
        elsif ( $ch eq 'X' ) { $new .= $ls->{ruleX}; }
        elsif ( $ch eq 'Y' ) { $new .= $ls->{ruleY}; }
        elsif ( $ch eq 'Z' ) { $new .= $ls->{ruleZ}; }
        else                 { $new .= $ch if $ch ne 'F'; }
    }
    $ls->{drawLength} *= 0.5;
    $ls->{production} = $new;
}

sub draw_penrose {
    my ($ls)         = @_;
    my $screenCenter = { x => GetScreenWidth() / 2.0, y => GetScreenHeight() / 2.0 };
    my $turtle       = { origin => { x => 0, y => 0 }, angle => -90.0 };
    my $repeats      = 1;
    my $steps        = $ls->{steps} + 12;
    $steps = length( $ls->{production} ) if $steps > length( $ls->{production} );
    $ls->{steps} = $steps;
    my @chars = split //, $ls->{production};

    for my $i ( 0 .. $steps - 1 ) {
        my $step = $chars[$i];
        if ( $step eq 'F' ) {
            for ( 1 .. $repeats ) {
                my $start = { %{ $turtle->{origin} } };
                my $rad   = DEG2RAD * $turtle->{angle};
                $turtle->{origin}{x} += $ls->{drawLength} * cos($rad);
                $turtle->{origin}{y} += $ls->{drawLength} * sin($rad);
                DrawLineEx(
                    { x => $start->{x} + $screenCenter->{x},          y => $start->{y} + $screenCenter->{y} },
                    { x => $turtle->{origin}{x} + $screenCenter->{x}, y => $turtle->{origin}{y} + $screenCenter->{y} },
                    2, Fade( BLACK(), 0.2 )
                );
            }
            $repeats = 1;
        }
        elsif ( $step eq '+' )                 { $turtle->{angle} += $ls->{theta} for 1 .. $repeats; $repeats = 1; }
        elsif ( $step eq '-' )                 { $turtle->{angle} -= $ls->{theta} for 1 .. $repeats; $repeats = 1; }
        elsif ( $step eq '[' )                 { push_turtle($turtle); }
        elsif ( $step eq ']' )                 { $turtle  = pop_turtle(); }
        elsif ( $step ge '0' && $step le '9' ) { $repeats = ord($step) - ord('0'); }
    }
    @turtleStack = ();
}
my $screenWidth  = 800;
my $screenHeight = 450;
SetConfigFlags(FLAG_MSAA_4X_HINT);
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - penrose tile' );
my $drawLength     = 460.0;
my $minGenerations = 0;
my $maxGenerations = 4;
my $generations    = 1;

sub make_ls {
    my ($dl) = @_;
    return {
        steps      => 0,
        production => '[X]++[X]++[X]++[X]++[X]',
        ruleW      => 'YF++ZF4-XF[-YF4-WF]++',
        ruleX      => '+YF--ZF[3-WF--XF]+',
        ruleY      => '-WF++XF[+++YF++ZF]-',
        ruleZ      => '--YF++++WF[+ZF++++XF]--XF',
        drawLength => $dl,
        theta      => 36.0
    };
}
my $ls = make_ls( $drawLength * ( $generations / $maxGenerations ) );
build_production_step($ls) for 1 .. $generations;
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    my $rebuild = 0;
    if    ( IsKeyPressed(KEY_UP) && $generations < $maxGenerations )   { $generations++; $rebuild = 1; }
    elsif ( IsKeyPressed(KEY_DOWN) && $generations > $minGenerations ) { $generations--; $rebuild = 1 if $generations > 0; }
    if    ($rebuild) {
        $ls = make_ls( $drawLength * ( $generations / $maxGenerations ) );
        build_production_step($ls) for 1 .. $generations;
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    draw_penrose($ls) if $generations > 0;
    DrawText( 'penrose l-system',                         10, 10, 20, DARKGRAY() );
    DrawText( 'press up or down to change generations',   10, 30, 20, DARKGRAY() );
    DrawText( sprintf( 'generations: %d', $generations ), 10, 50, 20, DARKGRAY() );
    EndDrawing();
}
CloseWindow();
