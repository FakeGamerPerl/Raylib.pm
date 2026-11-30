use v5.40;
use Module::Build;
Module::Build->new(
    module_name        => 'Raylib',
    dist_name          => 'Raylib',
    dist_abstract      => 'Perl wrapper for raylib 6.x via Affix',
    license            => 'artistic_2',
    requires           => { 'perl' => 'v5.40.0', 'Affix' => 'v1.4.3', 'Alien::Raylib6' => 'v0.0.1' },
    configure_requires => { 'Module::Build' => '0' },
    test_requires      => { 'Test2::V0' => '0' },
    recommends         => { 'Acme::Parataxis' => '0' },
    meta_merge         => {
        'meta-spec' => { version => 2 },
        resources   => { license => ['http://www.perlfoundation.org/artistic_license_2_0'] }
    }
)->create_build_script;
