---
title: Install
description: Download O++ or build it from source.
---

## Download

[Releases](https://github.com/lutvzn/oplusplus/releases) have the `opp` command and the C library for Linux on x86-64. They need:

- glibc 2.34 or newer, as in Ubuntu 22.04 and Debian 12
- a processor with AVX2 and FMA. Versions after 0.3 only need SSE4.2 and POPCNT, which nearly all since 2011 have

```sh
tar xf opp-0.3-linux-x86_64.tar.gz
opp-0.3-linux-x86_64/opp script.lua
```

## Build from source

You need [Blood](https://blood-lang.org/) 0.0.23 and `clang`.

```sh
git clone https://github.com/lutvzn/oplusplus.git
cd oplusplus
mkdir -p out
blood build cli --export-rt -o out/opp
./out/opp -e 'print("Hello, world!")'
```

`--export-rt` is what lets the command load [modules written in C](/docs/guides/c-modules/).

This makes a command for processors with AVX2. For older ones, set `BLOOD_CPU=x86-64-v2` when you build.

For the fastest command, use `bench/pgo.sh` instead. It works on older processors too. It builds O++, runs the benchmarks to see which parts matter most, and builds it again with that knowledge. It also needs `llvm-profdata`.

The library for C and other languages is a separate build:

```sh
blood build cabi --emit cdylib --emit-header out/opp.h -o out/libopp.so
```

## Other systems

Machine code is made for x86-64 processors: on Linux, and in the newest source also on [Windows and Intel Macs](/docs/dev/platforms/). On other processors, O++ interprets everything.
