# Call-overhead benchmark: Affix vs FFI::Platypus

Recorded run: 2026-11-29. Command:

```sh
BENCH_SECONDS=2 perl bench/call_overhead.pl
```

Both bindings call **the same raylib 6.0 DLL** provided by
`Alien::Raylib6`. Each case includes the Perl-side argument
construction (`HashRef` for Affix, `record` object for FFI::Platypus), so these
are end-to-end binding-call numbers, not raw C function latency.

## Environment

| Item | Version |
| --- | --- |
| Perl | 5.42.3 (`MSWin32-x64-multi-thread`) |
| OS | Windows 11 Pro N (10.0.26200.0) |
| raylib | 6.0 (x64 shared prebuilt via xrepo) |
| Affix | v1.4.3 |
| FFI::Platypus | 2.12 (API 2) |

## Results

Rates are calls/second; higher is better. The percentage is relative to the
FFI::Platypus row in each section.

### `Vector2Add` — two structs in, one struct out

| Binding | calls/s | vs Platypus |
| --- | ---: | ---: |
| FFI::Platypus | 344,887 | — |
| Affix | 1,802,513 | **4.23× faster** |
| Perl hash baseline | 2,198,613 | 6.37× faster |

### `Vector2Length` — struct in, scalar out

| Binding | calls/s | vs Platypus |
| --- | ---: | ---: |
| FFI::Platypus | 652,197 | — |
| Affix | 3,020,797 | **3.63× faster** |
| Perl `sqrt` baseline | 10,281,136 | 15.76× faster |

### `GetColor` — scalar in, struct out

| Binding | calls/s | vs Platypus |
| --- | ---: | ---: |
| FFI::Platypus | 2,610,500 | — |
| Affix | 5,260,590 | **2.02× faster** |
| Perl hash baseline | 3,252,225 | 1.25× faster |

## Interpretation

Affix is roughly **2–4× faster** than a hand-written FFI::Platypus binding for
the same raylib functions, with the largest gap on struct-heavy calls. The
`GetColor` case is the narrowest because FFI::Platypus passes a 4-byte record
back efficiently; Affix still wins because it avoids Platypus' per-call record
object construction.

Not included: CPAN's `Graphics::Raylib::XS`. It is an XS binding to raylib
2.1-dev (2019), so comparing it here would mix ABI generations and tell you
more about compiler-generated XS glue than about FFI dispatch. See
`README.md` for why that namespace was avoided.

