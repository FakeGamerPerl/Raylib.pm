use v5.40;
use utf8;
use blib;
use Encode qw[encode];
use Raylib qw[:all];

# Based on raylib [text] example - unicode emojis
# https://github.com/raysan5/raylib/blob/master/examples/text/text_unicode_emojis.c
use constant EMOJI_PER_WIDTH  => 8;
use constant EMOJI_PER_HEIGHT => 4;
my @emojiCodepoints = (
    q{🌀}, q{😀}, q{😂}, q{🤣}, q{😃}, q{😆}, q{😉}, q{😋}, q{😎}, q{😍}, q{😘}, q{😗}, q{😙}, q{😚}, q{🙂}, q{🤗}, q{🤩}, q{🤔}, q{🤨}, q{😐}, q{😑}, q{😶}, q{🙄}, q{😏},
    q{😣}, q{😥}, q{😮}, q{🤐}, q{😯}, q{😪}, q{😫}, q{😴}, q{😌}, q{😛}, q{😝}, q{🤤}, q{😒}, q{😕}, q{🙃}, q{🤑}, q{😲}, q{🙁}, q{😖}, q{😞}, q{😟}, q{😤}, q{😢}, q{😭},
    q{😦}, q{😩}, q{🤯}, q{😬}, q{😰}, q{😱}, q{😳}, q{🤪}, q{😵}, q{😡}, q{😠}, q{🤬}, q{😷}, q{🤒}, q{🤕}, q{🤢}, q{🤮}, q{🤧}, q{😇}, q{🤠}, q{🤫}, q{🤭}, q{🧐}, q{🤓},
    q{😈}, q{👿}, q{👹}, q{👺}, q{💀}, q{👻}, q{👽}, q{👾}, q{🤖}, q{💩}, q{😺}, q{😸}, q{😹}, q{😻}, q{😽}, q{🙀}, q{😿}, q{🌾}, q{🌿}, q{🍀}, q{🍃}, q{🍇}, q{🍓}, q{🥝},
    q{🍅}, q{🥥}, q{🥑}, q{🍆}, q{🥔}, q{🥕}, q{🌽}, q{🌶}, q{🥒}, q{🥦}, q{🍄}, q{🥜}, q{🌰}, q{🍞}, q{🥐}, q{🥖}, q{🥨}, q{🥞}, q{🧀}, q{🍖}, q{🍗}, q{🥩}, q{🥓}, q{🍔},
    q{🍟}, q{🍕}, q{🌭}, q{🥪}, q{🌮}, q{🌯}, q{🥙}, q{🥚}, q{🍳}, q{🥘}, q{🍲}, q{🥣}, q{🥗}, q{🍿}, q{🥫}, q{🍱}, q{🍘}, q{🍝}, q{🍠}, q{🍢}, q{🍥}, q{🍡}, q{🥟}, q{🥡},
    q{🍦}, q{🍪}, q{🎂}, q{🍰}, q{🥧}, q{🍫}, q{🍯}, q{🍼}, q{🥛}, q{🍵}, q{🍶}, q{🍾}, q{🍷}, q{🍻}, q{🥂}, q{🥃}, q{🥤}, q{🥢}, q{👁}, q{👅}, q{👄}, q{💋}, q{💘}, q{💓},
    q{💗}, q{💙}, q{💛}, q{🧡}, q{💜}, q{🖤}, q{💝}, q{💟}, q{💌}, q{💤}, q{💢}, q{💣}
);
my @messages = (
    [ q{Falsches Üben von Xylophonmusik quält jeden größeren Zwerg},    q{German} ],
    [ q{Beiß nicht in die Hand, die dich füttert.},                     q{German} ],
    [ q{Außerordentliche Übel erfordern außerordentliche Mittel.},      q{German} ],
    [ q{Կրնամ ապակի ուտել և ինծի անհանգիստ չըներ},                      q{Armenian} ],
    [ q{Երբ որ կացինը եկաւ անտառ, ծառերը ասացին... «Կոտը մերոնցից է:»}, q{Armenian} ],
    [ q{Գառը՝ գարնան, ձիւնը՝ ձմռան},                                    q{Armenian} ],
    [ q{Jeżu klątw, spłódź Finom część gry hańb!},                      q{Polish} ],
    [ q{Dobrymi chęciami jest piekło wybrukowane.},                     q{Polish} ],
    [   q{Îți mulțumesc că ai ales raylib.
Și sper să ai o zi bună!}, q{Romanian}
    ],
    [ q{Эх, чужак, общий съём цен шляп (юфть) вдрызг!}, q{Russian} ],
    [ q{Я люблю raylib!},                               q{Russian} ],
    [   q{Молчи, скрывайся и таи
И чувства и мечты свои –
Пускай в душевной глубине
И всходят и зайдут оне
Как звезды ясные в ночи-
Любуйся ими – и молчи.}, q{Russian}
    ],
    [ q{Voix ambiguë d’un cœur qui au zéphyr préfère les jattes de kiwi},                                    q{French} ],
    [ q{Benjamín pidió una bebida de kiwi y fresa; Noé, sin vergüenza, la más exquisita champaña del menú.}, q{Spanish} ],
    [ q{Ταχίστη αλώπηξ βαφής ψημένη γη, δρασκελίζει υπέρ νωθρού κυνός},                                      q{Greek} ],
    [ q{Η καλύτερη άμυνα είναι η επίθεση.},                                                                  q{Greek} ],
    [ q{Χρόνια και ζαμάνια!},                                                                                q{Greek} ],
    [ q{Πώς τα πας σήμερα;},                                                                                 q{Greek} ],
    [ q{我能吞下玻璃而不伤身体。},                                                                                       q{Chinese} ],
    [ q{你吃了吗？},                                                                                              q{Chinese} ],
    [ q{不作不死。},                                                                                              q{Chinese} ],
    [ q{最近好吗？},                                                                                              q{Chinese} ],
    [ q{塞翁失马，焉知非福。},                                                                                         q{Chinese} ],
    [ q{千军易得, 一将难求},                                                                                         q{Chinese} ],
    [ q{万事开头难。},                                                                                             q{Chinese} ],
    [ q{风无常顺，兵无常胜。},                                                                                         q{Chinese} ],
    [ q{活到老，学到老。},                                                                                           q{Chinese} ],
    [ q{一言既出，驷马难追。},                                                                                         q{Chinese} ],
    [ q{路遥知马力，日久见人心},                                                                                        q{Chinese} ],
    [ q{有理走遍天下，无理寸步难行。},                                                                                     q{Chinese} ],
    [ q{猿も木から落ちる},                                                                                           q{Japanese} ],
    [ q{亀の甲より年の功},                                                                                           q{Japanese} ],
    [ q{うらやまし  思ひ切る時  猫の恋},                                                                                  q{Japanese} ],
    [ q{虎穴に入らずんば虎子を得ず。},                                                                                     q{Japanese} ],
    [ q{二兎を追う者は一兎をも得ず。},                                                                                     q{Japanese} ],
    [ q{馬鹿は死ななきゃ治らない。},                                                                                      q{Japanese} ],
    [ q{枯野路に　影かさなりて　わかれけり},                                                                                  q{Japanese} ],
    [ q{繰り返し麦の畝縫ふ胡蝶哉},                                                                                       q{Japanese} ],
    [   q{아득한 바다 위에 갈매기 두엇 날아 돈다.
너훌너훌 시를 쓴다. 모르는 나라 글자다.
널따란 하늘 복판에 나도 같이 시를 쓴다.}, q{Korean}
    ],
    [ q{제 눈에 안경이다},             q{Korean} ],
    [ q{꿩 먹고 알 먹는다},            q{Korean} ],
    [ q{로마는 하루아침에 이루어진 것이 아니다}, q{Korean} ],
    [ q{고생 끝에 낙이 온다},           q{Korean} ],
    [ q{개천에서 용 난다},             q{Korean} ],
    [ q{안녕하세요?},                q{Korean} ],
    [ q{만나서 반갑습니다},             q{Korean} ],
    [ q{한국말 하실 줄 아세요?},         q{Korean} ]
);
my @emoji    = map { { index => -1, message => -1, color => BLACK() } } 1 .. EMOJI_PER_WIDTH() * EMOJI_PER_HEIGHT();
my $hovered  = -1;
my $selected = -1;

sub randomize_emoji {
    $hovered = $selected = -1;
    my $start = GetRandomValue( 45, 360 );
    for my $i ( 0 .. $#emoji ) {
        $emoji[$i]{index}   = GetRandomValue( 0, 179 );
        $emoji[$i]{color}   = Fade( ColorFromHSV( ( ( $start * ( $i + 1 ) ) % 360 ), 0.6, 0.85 ), 0.8 );
        $emoji[$i]{message} = GetRandomValue( 0, $#messages );
    }
}

sub draw_text_boxed_selectable ( $font, $text, $rec, $fontSize, $spacing, $wordWrap, $tint, $selectStart, $selectLength, $selectTint,
    $selectBackTint ) {
    my @chars     = split //, $text;
    my $length    = scalar @chars;
    my $scale     = $fontSize / $font->{baseSize};
    my $state     = $wordWrap ? 0 : 1;
    my $startLine = -1;
    my $endLine   = -1;
    my $lastk     = -1;
    my ( $offX, $offY ) = ( 0.0, 0.0 );
    my $i = 0;
    my $k = 0;

    while ( $i < $length ) {
        my $cp   = ord( $chars[$i] );
        my $info = GetGlyphInfo( $font, $cp );
        my $src  = GetGlyphAtlasRec( $font, $cp );
        my $gw   = 0.0;
        if ( $cp != 10 ) {
            $gw = $info->{advanceX} == 0 ? $src->{width} * $scale : $info->{advanceX} * $scale;
            $gw += $spacing if $i + 1 < $length;
        }
        if ( $state == 0 ) {
            $endLine = $i if $cp == 32 || $cp == 9 || $cp == 10;
            if ( ( $offX + $gw ) > $rec->{width} ) {
                $endLine = $i if $endLine < 1;
                $endLine -= 1 if $i == $endLine;
                $endLine = $i - 1 if ( $startLine + 1 ) == $endLine;
                $state   = 1;
            }
            elsif ( ( $i + 1 ) == $length ) {
                $endLine = $i;
                $state   = 1;
            }
            elsif ( $cp == 10 ) { $state = 1 }
            if    ( $state == 1 ) {
                $offX = 0;
                $i    = $startLine;
                $gw   = 0;
                my $tmp = $lastk;
                $lastk = $k - 1;
                $k     = $tmp;
            }
        }
        else {
            if ( $cp == 10 ) {
                if ( !$wordWrap ) {
                    $offY += ( $font->{baseSize} + $font->{baseSize} / 2 ) * $scale;
                    $offX = 0;
                }
            }
            else {
                if ( !$wordWrap && ( ( $offX + $gw ) > $rec->{width} ) ) {
                    $offY += ( $font->{baseSize} + $font->{baseSize} / 2 ) * $scale;
                    $offX = 0;
                }
                last if ( $offY + $font->{baseSize} * $scale ) > $rec->{height};
                my $selectedGlyph = 0;
                if ( $selectStart >= 0 && $k >= $selectStart && $k < ( $selectStart + $selectLength ) ) {
                    DrawRectangleRec( { x => $rec->{x} + $offX - 1, y => $rec->{y} + $offY, width => $gw, height => $font->{baseSize} * $scale },
                        $selectBackTint );
                    $selectedGlyph = 1;
                }
                if ( $cp != 32 && $cp != 9 ) {
                    DrawTextCodepoint( $font, $cp, { x => $rec->{x} + $offX, y => $rec->{y} + $offY },
                        $fontSize, $selectedGlyph ? $selectTint : $tint );
                }
            }
            if ( $wordWrap && $i == $endLine ) {
                $offY += ( $font->{baseSize} + $font->{baseSize} / 2 ) * $scale;
                $offX      = 0;
                $startLine = $endLine;
                $endLine   = -1;
                $gw        = 0;
                $selectStart += $lastk - $k;
                $k     = $lastk;
                $state = 0;
            }
        }
        $offX += $gw;
        $i++;
        $k++;
    }
}
my $screenWidth  = 800;
my $screenHeight = 450;
InitWindow( $screenWidth, $screenHeight, 'raylib [text] example - unicode emojis' );

# NOTE: UnloadFont is omitted: Affix copies the Font pointer fields, so unloading is unsafe here.
my $fontDefault = LoadFont('resources/dejavu.fnt');      # Requires "resources/dejavu.png"
my $fontAsian   = LoadFont('resources/noto_cjk.fnt');    # Requires "resources/noto_cjk.png"
my $fontEmoji   = LoadFont('resources/symbola.fnt');     # Requires "resources/symbola.png"
my $hoveredPos  = { x => 0.0, y => 0.0 };
my $selectedPos = { x => 0.0, y => 0.0 };
randomize_emoji();
SetTargetFPS(60);

until ( WindowShouldClose() ) {
    randomize_emoji() if IsKeyPressed(KEY_SPACE);
    if ( IsMouseButtonPressed(MOUSE_BUTTON_LEFT) && $hovered != -1 && $hovered != $selected ) {
        $selected    = $hovered;
        $selectedPos = {%$hoveredPos};
    }
    my $mouse    = GetMousePosition();
    my $position = { x => 28.8, y => 10.0 };
    $hovered = -1;
    BeginDrawing();
    ClearBackground( RAYWHITE() );
    for my $i ( 0 .. $#emoji ) {
        my $txt       = $emojiCodepoints[ $emoji[$i]{index} ];
        my $emojiRect = { x => $position->{x}, y => $position->{y}, width => $fontEmoji->{baseSize}, height => $fontEmoji->{baseSize} };
        if ( !CheckCollisionPointRec( $mouse, $emojiRect ) ) {
            DrawTextEx( $fontEmoji, $txt, $position, $fontEmoji->{baseSize}, 1.0, $selected == $i ? $emoji[$i]{color} : Fade( LIGHTGRAY(), 0.4 ) );
        }
        else {
            DrawTextEx( $fontEmoji, $txt, $position, $fontEmoji->{baseSize}, 1.0, $emoji[$i]{color} );
            $hovered    = $i;
            $hoveredPos = {%$position};
        }
        if ( $i != 0 && $i % EMOJI_PER_WIDTH() == 0 ) {
            $position->{y} += $fontEmoji->{baseSize} + 24.25;
            $position->{x} = 28.8;
        }
        else { $position->{x} += $fontEmoji->{baseSize} + 28.8 }
    }
    if ( $selected != -1 ) {
        my $message = $emoji[$selected]{message};
        my ( $msgText, $lang ) = @{ $messages[$message] };
        my $font = $lang eq 'Chinese' || $lang eq 'Korean' || $lang eq 'Japanese' ? $fontAsian : $fontDefault;
        my ( $hPad, $vPad ) = ( 20, 30 );
        my $sz = MeasureTextEx( $font, $msgText, $font->{baseSize}, 1.0 );
        if ( $sz->{x} > 300 ) { $sz->{y} *= $sz->{x} / 300; $sz->{x} = 300 }
        elsif ( $sz->{x} < 160 ) { $sz->{x} = 160 }
        my $msgRect = { x => $selectedPos->{x} - 38.8, y => $selectedPos->{y}, width => 2 * $hPad + $sz->{x}, height => 2 * $vPad + $sz->{y} };
        $msgRect->{y} -= $msgRect->{height};
        my $a = { x => $selectedPos->{x}, y => $msgRect->{y} + $msgRect->{height} };
        my $b = { x => $a->{x} + 8,  y => $a->{y} + 10 };
        my $c = { x => $a->{x} + 10, y => $a->{y} };
        $msgRect->{x} += 28 if $msgRect->{x} < 10;

        if ( $msgRect->{y} < 10 ) {
            $msgRect->{y} = $selectedPos->{y} + 84;
            $a->{y}       = $msgRect->{y};
            $c->{y}       = $a->{y};
            $b->{y}       = $a->{y} - 10;
            ( $a, $b ) = ( $b, $a );
        }
        $msgRect->{x} -= ( $msgRect->{x} + $msgRect->{width} ) - $screenWidth + 10 if $msgRect->{x} + $msgRect->{width} > $screenWidth;
        DrawRectangleRec( $msgRect, $emoji[$selected]{color} );
        DrawTriangle( $a, $b, $c, $emoji[$selected]{color} );
        my $textRect
            = { x => $msgRect->{x} + $hPad / 2, y => $msgRect->{y} + $vPad / 2, width => $msgRect->{width} - $hPad, height => $msgRect->{height} };
        draw_text_boxed_selectable( $font, $msgText, $textRect, $font->{baseSize}, 1.0, 1, WHITE(), 0, 0, WHITE(), WHITE() );
        my $chars = GetCodepointCount($msgText);
        my $bytes = length encode( 'UTF-8', $msgText );
        my $info  = sprintf( '%s %u characters %i bytes', $lang, $chars, $bytes );
        $sz = MeasureTextEx( GetFontDefault(), $info, 10, 1.0 );
        DrawText(
            $info,
            int( $textRect->{x} + $textRect->{width} - $sz->{x} ),
            int( $msgRect->{y} + $msgRect->{height} - $sz->{y} - 2 ),
            10, RAYWHITE()
        );
    }
    DrawText( 'These emojis have something to tell you, click each to find out!', int( ( $screenWidth - 650 ) / 2 ), $screenHeight - 40, 20, GRAY() );
    DrawText(
        'Each emoji is a unicode character from a font, not a texture... Press [SPACEBAR] to refresh',
        int( ( $screenWidth - 484 ) / 2 ),
        $screenHeight - 16,
        10, GRAY()
    );
    EndDrawing();
}
CloseWindow();
