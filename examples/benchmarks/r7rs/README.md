# R7RS benchmarks : Scheme and Scheme+ with the type annotation

Twelve programs, each one written twice: in Scheme (`NAME.scm`) and in Scheme+ with the type annotation (`NAME+.scm`). The algorithm is the
same. In Scheme+ it is written as usual: infix, square brackets, `<+` and `:=`, the loops `for`, `while` and `do ... while` of Scheme+.

    ./run-r7rs.sh [-r rounds] [-n] [name ...]

The table gives the times in ms, the ratio Scheme / Scheme+ (greater than 1: Scheme+ is faster) and the geometric mean of the ratios. Each
program checks its result.

**Both versions are compiled without the optimizations of Cyclone (option `-O0`).** With them, `fft+` gives a wrong result in Cyclone 0.36.0. The
code converted by Scheme+ is right: the optimizer of Cyclone moves a `vector-ref` after a `vector-set!` when the same vector is reached through two different expressions. In plain Scheme, with `m` a vector of vectors,

    (let ((x (vector-ref (vector-ref m i) j))) (vector-set! (vector-ref m i) j 100) (+ x x))

uses the new value 100 instead of the old one. With `-O0` the twenty-four programs give the right result; they are 1.2 to 2.7 times slower.

## Origin

`fib`, `tak`, `nqueens`, `primes`, `quicksort`, `puzzle`, `mbrot`, `pnpoly`, `ray` and `deriv` come from the R7RS benchmarks of
[Larceny](https://github.com/larcenists/larceny) (`test/Benchmarking/R7RS`), distributed there by permission of the copyright holders, and used too by
[r7rs-benchmarks](https://github.com/ecraven/r7rs-benchmarks). They are based on the benchmarks collected by Richard Gabriel, and on those of Gambit; they were
collected or written by Marc Feeley and Will Clinger, converted by Abdulaziz Ghuloum and Will Clinger. `primes` was written by Eric Mohr,
`quicksort` probably comes from the thesis of Lars Hansen, `puzzle` is by Forest Baskett, `ray` is translated from the book *ANSI Common Lisp* of Paul Graham.

The changes are written at the beginning of each file: the sizes are in the program and are not those of the original benchmarks, so the times cannot be
compared with the published ones; `ray` adds the colors instead of writing a file; `quicksort` sorts a vector filled by another generator.

`fft` and `gauss` are written for Scheme+ by Damien Mattei.
