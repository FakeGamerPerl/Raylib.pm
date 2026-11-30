use v5.40;
use blib;
use Raylib qw[:all];

# Based on raylib [core] example - undo redo
# https://github.com/raysan5/raylib/blob/master/examples/core/core_undo_redo.c
use constant MAX_UNDO_STATES  => 26;
use constant GRID_CELL_SIZE   => 24;
use constant MAX_GRID_CELLS_X => 30;
use constant MAX_GRID_CELLS_Y => 13;
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [core] example - undo redo' );
my $currentUndoIndex = 0;
my $firstUndoIndex   = 0;
my $lastUndoIndex    = 0;
my $undoFrameCounter = 0;
my $undoInfoPos      = { x    => 110, y => 400 };
my $player           = { cell => { x => 10, y => 10 }, color => { r => 230, g => 41, b => 55, a => 255 } };    # RED
my @states           = map { { cell => { %{ $player->{cell} } }, color => { %{ $player->{color} } } } } 0 .. MAX_UNDO_STATES - 1;
my $gridPosition     = { x => 40, y => 60 };

sub states_equal {
    my ( $a, $b ) = @_;
    return $a->{cell}{x} == $b->{cell}{x} &&
        $a->{cell}{y} == $b->{cell}{y}    &&
        $a->{color}{r} == $b->{color}{r}  &&
        $a->{color}{g} == $b->{color}{g}  &&
        $a->{color}{b} == $b->{color}{b}  &&
        $a->{color}{a} == $b->{color}{a};
}

sub copy_state {
    my ( $dst, $src ) = @_;
    $dst->{cell}{x} = $src->{cell}{x};
    $dst->{cell}{y} = $src->{cell}{y};
    $dst->{color}   = { %{ $src->{color} } };
}

sub draw_undo_buffer {
    my ( $pos, $first, $last, $current, $slot ) = @_;
    DrawRectangle( int( $pos->{x} + 8 + $slot * $current ), int( $pos->{y} - 10 ), 8, 8, RED() );
    DrawRectangleLines( int( $pos->{x} + 2 + $slot * $first ), int( $pos->{y} + 27 ), 8, 8, BLACK() );
    DrawRectangle( int( $pos->{x} + 14 + $slot * $last ), int( $pos->{y} + 27 ), 8, 8, BLACK() );
    for my $i ( 0 .. MAX_UNDO_STATES - 1 ) {
        DrawRectangle( int( $pos->{x} + $slot * $i ), int( $pos->{y} ), $slot, $slot, LIGHTGRAY() );
        DrawRectangleLines( int( $pos->{x} + $slot * $i ), int( $pos->{y} ), $slot, $slot, GRAY() );
    }
    my $draw_range = sub {
        my ( $from, $to, $fill, $line ) = @_;
        for my $i ( $from .. $to ) {
            DrawRectangle( int( $pos->{x} + $slot * $i ), int( $pos->{y} ), $slot, $slot, $fill );
            DrawRectangleLines( int( $pos->{x} + $slot * $i ), int( $pos->{y} ), $slot, $slot, $line );
        }
    };
    if   ( $first <= $last ) { $draw_range->( $first, $last,               SKYBLUE(), BLUE() ); }
    else                     { $draw_range->( $first, MAX_UNDO_STATES - 1, SKYBLUE(), BLUE() ); $draw_range->( 0, $last, SKYBLUE(), BLUE() ); }
    if    ( $first < $current ) { $draw_range->( $first, $current - 1,        GREEN(), LIME() ); }
    elsif ( $current < $first ) { $draw_range->( $first, MAX_UNDO_STATES - 1, GREEN(), LIME() ); $draw_range->( 0, $current - 1, GREEN(), LIME() ); }
    DrawRectangle( int( $pos->{x} + $slot * $current ), int( $pos->{y} ), $slot, $slot, GOLD() );
    DrawRectangleLines( int( $pos->{x} + $slot * $current ), int( $pos->{y} ), $slot, $slot, ORANGE() );
}
SetTargetFPS(60);
until ( WindowShouldClose() ) {
    $player->{cell}{x}++ if IsKeyPressed(KEY_RIGHT);
    $player->{cell}{x}-- if IsKeyPressed(KEY_LEFT);
    $player->{cell}{y}-- if IsKeyPressed(KEY_UP);
    $player->{cell}{y}++ if IsKeyPressed(KEY_DOWN);
    $player->{cell}{x} = 0                    if $player->{cell}{x} < 0;
    $player->{cell}{x} = MAX_GRID_CELLS_X - 1 if $player->{cell}{x} >= MAX_GRID_CELLS_X;
    $player->{cell}{y} = 0                    if $player->{cell}{y} < 0;
    $player->{cell}{y} = MAX_GRID_CELLS_Y - 1 if $player->{cell}{y} >= MAX_GRID_CELLS_Y;

    if ( IsKeyPressed(KEY_SPACE) ) {
        $player->{color} = { r => GetRandomValue( 20, 255 ), g => GetRandomValue( 20, 220 ), b => GetRandomValue( 20, 240 ), a => 255 };
    }
    $undoFrameCounter++;
    if ( $undoFrameCounter >= 2 ) {
        if ( !states_equal( $states[$currentUndoIndex], $player ) ) {
            $currentUndoIndex++;
            $currentUndoIndex = 0 if $currentUndoIndex >= MAX_UNDO_STATES;
            if ( $currentUndoIndex == $firstUndoIndex ) { $firstUndoIndex++; $firstUndoIndex = 0 if $firstUndoIndex >= MAX_UNDO_STATES; }
            copy_state( $states[$currentUndoIndex], $player );
            $lastUndoIndex = $currentUndoIndex;
        }
        $undoFrameCounter = 0;
    }
    if ( IsKeyDown(KEY_LEFT_CONTROL) && IsKeyPressed(KEY_Z) ) {
        if ( $currentUndoIndex != $firstUndoIndex ) {
            $currentUndoIndex--;
            $currentUndoIndex = MAX_UNDO_STATES - 1 if $currentUndoIndex < 0;
            copy_state( $player, $states[$currentUndoIndex] ) unless states_equal( $states[$currentUndoIndex], $player );
        }
    }
    if ( IsKeyDown(KEY_LEFT_CONTROL) && IsKeyPressed(KEY_Y) ) {
        if ( $currentUndoIndex != $lastUndoIndex ) {
            my $next = $currentUndoIndex + 1;
            $next = 0 if $next >= MAX_UNDO_STATES;
            if ( $next != $firstUndoIndex ) {
                $currentUndoIndex = $next;
                copy_state( $player, $states[$currentUndoIndex] ) unless states_equal( $states[$currentUndoIndex], $player );
            }
        }
    }
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    DrawText( '[ARROWS] MOVE PLAYER - [SPACE] CHANGE PLAYER COLOR', 40, 20, 20, DARKGRAY() );
    my $draw_cell = sub {
        my ($s) = @_;
        DrawRectangle(
            int( $gridPosition->{x} + $s->{cell}{x} * GRID_CELL_SIZE ),
            int( $gridPosition->{y} + $s->{cell}{y} * GRID_CELL_SIZE ),
            GRID_CELL_SIZE, GRID_CELL_SIZE, LIGHTGRAY()
        );
    };
    if ( $lastUndoIndex > $firstUndoIndex ) {
        for my $i ( $firstUndoIndex .. $currentUndoIndex - 1 ) { $draw_cell->( $states[$i] ); }
    }
    elsif ( $firstUndoIndex > $lastUndoIndex ) {
        if ( $currentUndoIndex < MAX_UNDO_STATES && $currentUndoIndex > $lastUndoIndex ) {
            for my $i ( $firstUndoIndex .. $currentUndoIndex - 1 ) { $draw_cell->( $states[$i] ); }
        }
        else {
            for my $i ( $firstUndoIndex .. MAX_UNDO_STATES - 1 ) { $draw_cell->( $states[$i] ); }
            for my $i ( 0 .. $currentUndoIndex - 1 )             { $draw_cell->( $states[$i] ); }
        }
    }
    for my $y ( 0 .. MAX_GRID_CELLS_Y ) {
        DrawLine(
            int( $gridPosition->{x} ),
            int( $gridPosition->{y} + $y * GRID_CELL_SIZE ),
            int( $gridPosition->{x} + MAX_GRID_CELLS_X * GRID_CELL_SIZE ),
            int( $gridPosition->{y} + $y * GRID_CELL_SIZE ), GRAY()
        );
    }
    for my $x ( 0 .. MAX_GRID_CELLS_X ) {
        DrawLine(
            int( $gridPosition->{x} + $x * GRID_CELL_SIZE ),
            int( $gridPosition->{y} ),
            int( $gridPosition->{x} + $x * GRID_CELL_SIZE ),
            int( $gridPosition->{y} + MAX_GRID_CELLS_Y * GRID_CELL_SIZE ), GRAY()
        );
    }
    DrawRectangle(
        int( $gridPosition->{x} + $player->{cell}{x} * GRID_CELL_SIZE ),
        int( $gridPosition->{y} + $player->{cell}{y} * GRID_CELL_SIZE ),
        GRID_CELL_SIZE + 1,
        GRID_CELL_SIZE + 1,
        $player->{color}
    );
    DrawText( 'UNDO STATES:', int( $undoInfoPos->{x} - 85 ), int( $undoInfoPos->{y} + 9 ), 10, DARKGRAY() );
    draw_undo_buffer( $undoInfoPos, $firstUndoIndex, $lastUndoIndex, $currentUndoIndex, 24 );
    EndDrawing();
}
CloseWindow();
