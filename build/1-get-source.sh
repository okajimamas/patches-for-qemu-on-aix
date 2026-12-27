#!/usr/bin/ksh
# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (c) 2026 okajimamas
# Get QEMU 11.2.0 and the parts it needs, and apply the patches.
REPO=$(cd "$(dirname "$0")/.." && pwd); . "$REPO/build/env.sh"
set -e
S=$WORK/src
[ -e $S ] && { echo "$S exists already"; exit 1; }
git clone --depth 1 -b v11.2.0 https://gitlab.com/qemu-project/qemu.git $S
cd $S
G="git -c user.name=builder -c user.email=builder@localhost"
git checkout -q -b aix
$G am "$REPO"/patches/qemu/*.patch

get() { # get DIRECTORY URL REVISION, as named in subprojects/*.wrap of QEMU 11.2.0
  [ -d subprojects/$1 ] || git clone -q $2 subprojects/$1
  (cd subprojects/$1 && git checkout -q $3); }
P=https://gitlab.com/qemu-project
get dtc $P/dtc.git b6910bec11614980a21e46fbccc35934b671bd81
get keycodemapdb $P/keycodemapdb.git f5772a62ec52591ff6870b7e8ef32482371f22c6
get berkeley-softfloat-3 $P/berkeley-softfloat-3.git b64af41c3276f97f0e181920400ee056b9c88037
get berkeley-testfloat-3 $P/berkeley-testfloat-3.git e7af9751d9f9fd3b47911f51a5cfd08af256a9ab
get slirp https://gitlab.freedesktop.org/slirp/libslirp.git 26be815b86e8d49add8c9a8b320239b9594ff03d
for n in berkeley-softfloat-3 berkeley-testfloat-3; do
  cp -R subprojects/packagefiles/$n/. subprojects/$n/; done
cd subprojects/slirp && $G am "$REPO"/patches/libslirp/*.patch
echo "Source ready in $S"
