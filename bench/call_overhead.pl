use v5.40;
use Benchmark qw[cmpthese];
use Config    qw[%Config];
use blib;
use Raylib qw[:all];
use Alien::Raylib6;
use FFI::Platypus 2.00;
use FFI::Platypus::Record;
my $seconds = $ENV{BENCH_SECONDS} // 1;

# Vary inputs so constant folding cannot eliminate the Perl baselines.
our $tick = 0;
{

    package Bench::Vector2;
    use FFI::Platypus::Record;
    record_layout_1( float => 'x', float => 'y' );
}
{

    package Bench::Color;
    use FFI::Platypus::Record;
    record_layout_1( uint8 => 'r', uint8 => 'g', uint8 => 'b', uint8 => 'a' );
}
my $info = Alien::Raylib6->new->package_info;
die 'raylib package info missing' unless $info;
$ENV{PATH} = join( $Config{path_sep}, @{ $info->bindirs // [] }, $ENV{PATH} // '' );
my $ffi = FFI::Platypus->new( api => 2 );
$ffi->lib( $info->libpath );
$ffi->type( 'record(Bench::Vector2)' => 'Vector2_t' );
$ffi->type( 'record(Bench::Color)'   => 'Color_t' );
$ffi->attach( [ Vector2Add    => 'plat_vector_add' ]    => [ 'Vector2_t', 'Vector2_t' ] => 'Vector2_t' );
$ffi->attach( [ Vector2Length => 'plat_vector_length' ] => ['Vector2_t']                => 'float' );
$ffi->attach( [ GetColor      => 'plat_get_color' ]     => ['unsigned int']             => 'Color_t' );
say "raylib:        ", $info->libpath;
say "Affix:         $Affix::VERSION";
say "FFI::Platypus: $FFI::Platypus::VERSION";
say "duration:      $seconds CPU second(s) per case";
say '';
say '== struct in/out: Vector2Add ==';
cmpthese(
    -$seconds,
    {   'perl hash' => sub {
            my $t = ++$tick;
            my %a = ( x => $t & 0xFF, y => 2 );
            my %b = ( x => 3, y => 4 );
            my %r = ( x => $a{x} + $b{x}, y => $a{y} + $b{y} );
        },
        'Affix' => sub {
            my $t = ++$tick;
            my $r = Vector2Add( { x => $t & 0xFF, y => 2 }, { x => 3, y => 4 } );
        },
        'FFI::Platypus' => sub {
            my $t = ++$tick;
            my $r = plat_vector_add( Bench::Vector2->new( x => $t & 0xFF, y => 2 ), Bench::Vector2->new( x => 3, y => 4 ) );
        }
    }
);
say '';
say '== scalar return: Vector2Length ==';
cmpthese(
    -$seconds,
    {   'perl sqrt' => sub {
            my $t = ++$tick;
            my $r = sqrt( ( $t & 0xFF )**2 + 4**2 );
        },
        'Affix' => sub {
            my $t = ++$tick;
            my $r = Vector2Length( { x => $t & 0xFF, y => 4 } );
        },
        'FFI::Platypus' => sub {
            my $t = ++$tick;
            my $r = plat_vector_length( Bench::Vector2->new( x => $t & 0xFF, y => 4 ) );
        }
    }
);
say '';
say '== struct return: GetColor ==';
cmpthese(
    -$seconds,
    {   'perl hash' => sub {
            my $t = ++$tick;
            my $r = { r => $t & 0xFF, g => 0x22, b => 0x33, a => 0x44 };
        },
        'Affix' => sub {
            my $t = ++$tick;
            my $r = GetColor( 0x11000000 | $t );
        },
        'FFI::Platypus' => sub {
            my $t = ++$tick;
            my $r = plat_get_color( 0x11000000 | $t );
        }
    }
);
