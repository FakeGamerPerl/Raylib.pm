use v5.40;
use Benchmark qw[cmpthese];
use blib;
use Raylib qw[:all];
use Alien::Raylib6;
my $seconds = $ENV{BENCH_SECONDS} // 2;
our $tick = 0;
use lib 'C:/Users/r/AppData/Local/Temp/opencode/raylib-ffi-bench/perl5/lib/perl5/MSWin32-x64-multi-thread';
use lib 'C:/Users/r/AppData/Local/Temp/opencode/raylib-ffi-bench/perl5/lib/perl5';
require Raylib::FFI;
require Alien::raylib5;
my $info = Alien::Raylib6->new->package_info;
die 'raylib package info missing' unless $info;
say "Our Raylib (Affix):  ", $info->libpath;
say "Raylib::FFI:         ", Raylib::FFI->VERSION, " (Alien::raylib5 ", Alien::raylib5->new->version, ")";
say "Affix:               $Affix::VERSION";
say "duration:            $seconds CPU second(s) per case";
say '';
say 'NOTE: Different raylib DLLs/ABIs (6.0 vs 5.5) and different Perl object';
say '      models (hashrefs vs FFI::C/Platypus objects). End-to-end call overhead.';
say '';
say '== scalar in / struct out: GetColor ==';
cmpthese(
    -$seconds,
    {   'our Raylib (Affix)' => sub {
            my $t = ++$tick;
            my $r = Raylib::GetColor( 0x11000000 | ( $t & 0xFF ) );
        },
        'Raylib::FFI' => sub {
            my $t = ++$tick;
            my $r = Raylib::FFI::GetColor( 0x11000000 | ( $t & 0xFF ) );
        }
    }
);
say '';
say '== struct+scalar in / struct out: Fade (FFI preallocates Color) ==';
my $ffi_color = Raylib::FFI::Color->new( r => 255, g => 10, b => 20, a => 255 );
cmpthese(
    -$seconds,
    {   'our Raylib (Affix)' => sub {
            my $t = ++$tick;
            my $r = Raylib::Fade( { r => $t & 0xFF, g => 10, b => 20, a => 255 }, 0.5 );
        },
        'Raylib::FFI (reuse Color obj)' => sub {
            my $t = ++$tick;
            $ffi_color->r( $t & 0xFF );
            my $r = Raylib::FFI::Fade( $ffi_color, 0.5 );
        },
        'Raylib::FFI (alloc Color obj)' => sub {
            my $t = ++$tick;
            my $c = Raylib::FFI::Color->new( r => $t & 0xFF, g => 10, b => 20, a => 255 );
            my $r = Raylib::FFI::Fade( $c, 0.5 );
        }
    }
);
