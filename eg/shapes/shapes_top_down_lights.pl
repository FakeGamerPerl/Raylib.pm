use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [shapes] example - top down lights
# https://github.com/raysan5/raylib/blob/master/examples/shapes/shapes_top_down_lights.c
# Uses rlgl custom blend factors exposed by Raylib.pm (:rlgl).
use constant MAX_BOXES   => 20;
use constant MAX_SHADOWS => MAX_BOXES() * 3;
use constant MAX_LIGHTS  => 16;
sub v2      { { x => $_[0] + 0.0, y => $_[1] + 0.0 } }
sub v2sub   { my ( $a, $b ) = @_; v2 ( $a->{x} - $b->{x}, $a->{y} - $b->{y} ) }
sub v2add   { my ( $a, $b ) = @_; v2 ( $a->{x} + $b->{x}, $a->{y} + $b->{y} ) }
sub v2scale { my ( $v, $s ) = @_; v2 ( $v->{x} * $s,      $v->{y} * $s ) }

sub v2norm {
    my ($v) = @_;
    my $l = sqrt( $v->{x} * $v->{x} + $v->{y} * $v->{y} );
    return v2 ( 0, 0 ) if $l == 0;
    v2 ( $v->{x} / $l, $v->{y} / $l );
}

sub draw_quad {
    my ( $v, $color ) = @_;

    # raylib's filled-draw functions require counter-clockwise vertices
    # in screen coordinates; shadow quads are built in that order.
    DrawTriangle( $v->[0], $v->[1], $v->[2], $color );
    DrawTriangle( $v->[0], $v->[2], $v->[3], $color );
}
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [shapes] example - top down lights' );

# Boxes
my @boxes = (
    { x => 150.0,  y => 80.0,  width => 40.0, height => 40.0 },
    { x => 1200.0, y => 700.0, width => 40.0, height => 40.0 },
    { x => 200.0,  y => 600.0, width => 40.0, height => 40.0 },
    { x => 1000.0, y => 50.0,  width => 40.0, height => 40.0 },
    { x => 500.0,  y => 350.0, width => 40.0, height => 40.0 },
);
for my $i ( 5 .. MAX_BOXES() - 1 ) {
    push @boxes,
        {
        x      => GetRandomValue( 0,  GetScreenWidth() ) + 0.0,
        y      => GetRandomValue( 0,  GetScreenHeight() ) + 0.0,
        width  => GetRandomValue( 10, 100 ) + 0.0,
        height => GetRandomValue( 10, 100 ) + 0.0,
        };
}
my $boxCount = MAX_BOXES();

# Lights
my @lights;
for ( 0 .. MAX_LIGHTS() - 1 ) {
    push @lights,
        {
        active      => 0,
        dirty       => 0,
        valid       => 0,
        position    => v2 ( 0, 0 ),
        mask        => undef,
        outerRadius => 0.0,
        bounds      => { x => 0.0, y => 0.0, width => 0.0, height => 0.0 },
        shadows     => [],
        shadowCount => 0,
        };
}

sub move_light {
    my ( $slot, $x, $y ) = @_;
    my $l = $lights[$slot];
    $l->{dirty}     = 1;
    $l->{position}  = v2 ( $x, $y );
    $l->{bounds}{x} = $x - $l->{outerRadius};
    $l->{bounds}{y} = $y - $l->{outerRadius};
}

sub compute_shadow_volume_for_edge {
    my ( $slot, $sp, $ep ) = @_;
    my $l = $lights[$slot];
    return if $l->{shadowCount} >= MAX_SHADOWS();
    my $extension    = $l->{outerRadius} * 2.0;
    my $spProjection = v2add( $sp, v2scale( v2norm( v2sub( $sp, $l->{position} ) ), $extension ) );
    my $epProjection = v2add( $ep, v2scale( v2norm( v2sub( $ep, $l->{position} ) ), $extension ) );
    $l->{shadows}[ $l->{shadowCount} ] = [ $sp, $ep, $epProjection, $spProjection ];
    $l->{shadowCount}++;
}

sub draw_light_mask {
    my ($slot) = @_;
    my $l = $lights[$slot];
    BeginTextureMode( $l->{mask} );
    ClearBackground( WHITE() );

    # Force blend mode to only set alpha of destination
    rlSetBlendFactors( RL_SRC_ALPHA(), RL_SRC_ALPHA(), RL_MIN() );
    rlSetBlendMode( BLEND_CUSTOM() );
    if ( $l->{valid} ) {
        DrawCircleGradient( $l->{position}, $l->{outerRadius}, ColorAlpha( WHITE(), 0 ), WHITE() );
    }
    rlDrawRenderBatchActive();

    # Cut out shadows by forcing alpha to maximum
    rlSetBlendMode( BLEND_ALPHA() );
    rlSetBlendFactors( RL_SRC_ALPHA(), RL_SRC_ALPHA(), RL_MAX() );
    rlSetBlendMode( BLEND_CUSTOM() );
    for my $i ( 0 .. $l->{shadowCount} - 1 ) {
        draw_quad( $l->{shadows}[$i], WHITE() );
    }
    rlDrawRenderBatchActive();
    rlSetBlendMode( BLEND_ALPHA() );
    EndTextureMode();
}

sub setup_light {
    my ( $slot, $x, $y, $radius ) = @_;
    my $l = $lights[$slot];
    $l->{active}         = 1;
    $l->{valid}          = 0;
    $l->{mask}           = LoadRenderTexture( GetScreenWidth(), GetScreenHeight() );
    $l->{outerRadius}    = $radius + 0.0;
    $l->{bounds}{width}  = $radius * 2.0;
    $l->{bounds}{height} = $radius * 2.0;
    $l->{shadows}        = [];
    $l->{shadowCount}    = 0;
    move_light( $slot, $x, $y );
    draw_light_mask($slot);
}

sub update_light {
    my ($slot) = @_;
    my $l = $lights[$slot];
    return 0 if !$l->{active} || !$l->{dirty};
    $l->{dirty}       = 0;
    $l->{shadowCount} = 0;
    $l->{shadows}     = [];
    $l->{valid}       = 0;
    for my $i ( 0 .. $boxCount - 1 ) {
        my $b = $boxes[$i];
        return 0 if CheckCollisionPointRec( $l->{position}, $b );
        next unless CheckCollisionRecs( $l->{bounds}, $b );

        # Top
        my $sp = v2 ( $b->{x},               $b->{y} );
        my $ep = v2 ( $b->{x} + $b->{width}, $b->{y} );
        compute_shadow_volume_for_edge( $slot, $sp, $ep ) if $l->{position}{y} > $ep->{y};

        # Right
        $sp = $ep;
        $ep = v2 ( $ep->{x}, $ep->{y} + $b->{height} );
        compute_shadow_volume_for_edge( $slot, $sp, $ep ) if $l->{position}{x} < $ep->{x};

        # Bottom
        $sp = $ep;
        $ep = v2 ( $ep->{x} - $b->{width}, $ep->{y} );
        compute_shadow_volume_for_edge( $slot, $sp, $ep ) if $l->{position}{y} < $ep->{y};

        # Left
        $sp = $ep;
        $ep = v2 ( $ep->{x}, $ep->{y} - $b->{height} );
        compute_shadow_volume_for_edge( $slot, $sp, $ep ) if $l->{position}{x} > $ep->{x};

        # Box itself
        $l->{shadows}[ $l->{shadowCount} ] = [
            v2 ( $b->{x},               $b->{y} ),
            v2 ( $b->{x},               $b->{y} + $b->{height} ),
            v2 ( $b->{x} + $b->{width}, $b->{y} + $b->{height} ),
            v2 ( $b->{x} + $b->{width}, $b->{y} ),
        ];
        $l->{shadowCount}++;
    }
    $l->{valid} = 1;
    draw_light_mask($slot);
    return 1;
}

# Background
my $img           = GenImageChecked( 64, 64, 32, 32, DARKBROWN(), DARKGRAY() );
my $texBackground = LoadTextureFromImage($img);
UnloadImage($img);
my $lightMask = LoadRenderTexture( GetScreenWidth(), GetScreenHeight() );
setup_light( 0, 600, 400, 300 );
my $nextLight = 1;
my $showLines = 0;
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    my $mp = GetMousePosition();
    move_light( 0, $mp->{x} + 0.0, $mp->{y} + 0.0 ) if IsMouseButtonDown( MOUSE_BUTTON_LEFT() );
    if ( IsMouseButtonPressed( MOUSE_BUTTON_RIGHT() ) && $nextLight < MAX_LIGHTS() ) {
        setup_light( $nextLight, $mp->{x} + 0.0, $mp->{y} + 0.0, 200 );
        $nextLight++;
    }
    $showLines = !$showLines if IsKeyPressed( KEY_F1() );
    my $dirtyLights = 0;
    for my $i ( 0 .. MAX_LIGHTS() - 1 ) { $dirtyLights = 1 if update_light($i); }

    # Rebuild combined mask when anything changed or lights are active (safe).
    my $anyActive = 0;
    for my $i ( 0 .. MAX_LIGHTS() - 1 ) { $anyActive = 1 if $lights[$i]{active}; }
    if ( $dirtyLights || $anyActive ) {
        BeginTextureMode($lightMask);
        ClearBackground( BLACK() );
        rlSetBlendFactors( RL_SRC_ALPHA(), RL_SRC_ALPHA(), RL_MIN() );
        rlSetBlendMode( BLEND_CUSTOM() );
        for my $i ( 0 .. MAX_LIGHTS() - 1 ) {
            if ( $lights[$i]{active} ) {
                DrawTextureRec(
                    $lights[$i]{mask}{texture},
                    { x => 0, y => 0, width => GetScreenWidth() + 0.0, height => -( GetScreenHeight() + 0.0 ) },
                    { x => 0, y => 0 }, WHITE()
                );
            }
        }
        rlDrawRenderBatchActive();
        rlSetBlendMode( BLEND_ALPHA() );
        EndTextureMode();
    }
    BeginDrawing();
    ClearBackground( BLACK() );
    DrawTextureRec(
        $texBackground,
        { x => 0, y => 0, width => GetScreenWidth() + 0.0, height => GetScreenHeight() + 0.0 },
        { x => 0, y => 0 }, WHITE()
    );
    DrawTextureRec(
        $lightMask->{texture},
        { x => 0, y => 0, width => GetScreenWidth() + 0.0, height => -( GetScreenHeight() + 0.0 ) },
        { x => 0, y => 0 },
        ColorAlpha( WHITE(), $showLines ? 0.75 : 1.0 )
    );
    for my $i ( 0 .. MAX_LIGHTS() - 1 ) {
        if ( $lights[$i]{active} ) {
            DrawCircle( int( $lights[$i]{position}{x} ), int( $lights[$i]{position}{y} ), 10, ( $i == 0 ) ? YELLOW() : WHITE() );
        }
    }
    if ($showLines) {
        for my $s ( 0 .. $lights[0]{shadowCount} - 1 ) {
            draw_quad( $lights[0]{shadows}[$s], DARKPURPLE() );
        }
        for my $b ( 0 .. $boxCount - 1 ) {
            if ( CheckCollisionRecs( $boxes[$b], $lights[0]{bounds} ) ) { DrawRectangleRec( $boxes[$b], PURPLE() ); }
            DrawRectangleLines( int( $boxes[$b]{x} ), int( $boxes[$b]{y} ), int( $boxes[$b]{width} ), int( $boxes[$b]{height} ), DARKBLUE() );
        }
        DrawText( '(F1) Hide Shadow Volumes', 10, 50, 10, GREEN() );
    }
    else {
        DrawText( '(F1) Show Shadow Volumes', 10, 50, 10, GREEN() );
    }
    DrawFPS( $screenWidth - 80, 10 );
    DrawText( 'Drag to move light #1',        10, 10, 10, DARKGREEN() );
    DrawText( 'Right click to add new light', 10, 30, 10, DARKGREEN() );
    EndDrawing();
}
UnloadTexture($texBackground);
UnloadRenderTexture($lightMask);
for my $i ( 0 .. MAX_LIGHTS() - 1 ) {
    UnloadRenderTexture( $lights[$i]{mask} ) if $lights[$i]{active} && $lights[$i]{mask};
}
CloseWindow();
