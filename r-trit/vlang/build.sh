#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
v version
gcc --version | head -1
Rscript --version
v -prod -cc gcc -gc none -shared -o libtritv.so kernels.v
inc=$(Rscript --vanilla -e 'cat(R.home("include"))')
gcc -O3 -std=c11 -fPIC -shared -I"$inc" -o rtrit.so bridge.c -L. -ltritv -lm -Wl,-rpath,'$ORIGIN'
Rscript --vanilla -e 'dll <- dyn.load("rtrit.so"); stopifnot(identical(.Call(getDLLRegisteredRoutines(dll)$.Call$abi),1L))'
