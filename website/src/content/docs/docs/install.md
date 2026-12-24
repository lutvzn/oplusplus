---
title: Install
description: Download O++ or build it from source.
---

## Download

[Releases](https://github.com/lutvzn/opp/releases) have the `opp` command and the C library for Linux on x86-64. They need:

- glibc 2.34 or newer, as in Ubuntu 22.04 and Debian 12
- a processor with AVX2 and FMA

```sh
tar xf opp-0.2-linux-x86_64.tar.gz
opp-0.2-linux-x86_64/opp script.lua
```

## Build from source

You need [Blood](https://blood-lang.org/) 0.0.21 and `clang`.

```sh
git clone https://github.com/lutvzn/opp.git
cd opp
mkdir -p out
blood build cli --export-rt -o out/opp
./out/opp -e 'print("Hello, world!")'
```

`--export-rt` is what lets the command load [modules written in C](/docs/guides/c-modules/).

For the fastest command, use `bench/pgo.sh` instead. It builds O++, runs the benchmarks to see which parts matter most, and builds it again with that knowledge. It also needs `llvm-profdata`.

The library for C and other languages is a separate build:

```sh
blood build cabi --emit cdylib --emit-header out/opp.h -o out/libopp.so
```

## Other systems

Machine code is made on x86-64 Linux only. Elsewhere, O++ interprets everything.
