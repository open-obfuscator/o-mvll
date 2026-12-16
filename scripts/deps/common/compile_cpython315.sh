#!/usr/bin/env bash

#
# This file is distributed under the Apache License v2.0. See LICENSE for details.
#

# This script is used to compile cpython

set -e

curl -LO https://www.python.org/ftp/python/3.15.3/Python-3.15.3.tgz
tar xzvf Python-3.15.3.tgz
cd Python-3.15.3

# CFLAGS=-fPIC: libpython is linked into libOMVLL.so.
./configure \
  --disable-ipv6         \
  --disable-test-modules \
  --prefix=$(pwd)/Python-slim \
  CFLAGS=-fPIC
make -j$(nproc) install

# Slim: the stdlib is mounted separately at build time (OMVLL_PYTHONPATH).
rm -rf Python-slim/lib/python3.15

# ndk_r29_compile.sh unpacks this into /data and reads /data/Python-slim,
# so the archive has to carry the Python-slim/ prefix.
tar czvf ../omvll-deps/Python-slim.tar.gz Python-slim

cd ..
rm -rf Python-3.15.3 && rm -rf Python-3.15.3.tgz
