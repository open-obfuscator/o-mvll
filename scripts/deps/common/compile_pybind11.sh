#!/usr/bin/env bash

#
# This file is distributed under the Apache License v2.0. See LICENSE for details.
#

# This script is used to compile pybind11
set -e

curl -LO https://github.com/pybind/pybind11/archive/refs/tags/v3.1.0.tar.gz
tar xzf v3.1.0.tar.gz
cd pybind11-3.1.0

cmake -S . -B build \
-DPYBIND11_NOPYTHON=ON \
-DBUILD_TESTING=OFF \
-DCMAKE_INSTALL_PREFIX="$PWD/stage/pybind11"
cmake --install build

# ndk_r29_compile.sh unpacks this into /data and reads /data/pybind11,
# so the archive has to carry the pybind11/ prefix.
tar -C stage -czvf ../omvll-deps/pybind11.tar.gz pybind11

cd ..
rm -rf v3.1.0.tar.gz && rm -rf pybind11-3.1.0
