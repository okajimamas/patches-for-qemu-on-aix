#!/usr/bin/ksh
# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (c) 2026 okajimamas
# Configure, build and install QEMU. NO_GTK=1 leaves out the window.
REPO=$(cd "$(dirname "$0")/.." && pwd); . "$REPO/build/env.sh"
set -e
sed -e "s,@LLVM@,$LLVM,g" -e "s,@RUNPATH@,$RUNPATH,g" "$REPO/build/cc.in" > $WORK/bin/cc-aix
chmod 755 $WORK/bin/cc-aix
if [ -n "$NO_GTK" ]; then gtk=--disable-gtk; else gtk=--enable-gtk; fi
mkdir -p $WORK/obj; cd $WORK/obj
# The sh of AIX breaks the quoting in configure, so bash runs it.
bash ../src/configure --cc=$WORK/bin/cc-aix --host-cc=$WORK/bin/cc-aix \
  --python=/opt/freeware/bin/python3 --ninja=/opt/freeware/bin/ninja \
  --extra-cflags="-mcpu=pwr8 -mcmodel=large" --prefix=$PREFIX \
  --target-list=x86_64-softmmu --enable-tcg --enable-vnc --enable-slirp \
  --enable-tools --disable-docs --disable-werror --disable-pie \
  --disable-modules --disable-plugins --disable-rust --disable-guest-agent \
  $gtk --disable-vte --disable-sdl --disable-opengl --disable-kvm \
  --disable-auth-pam --enable-download --audio-drv-list= \
  -Dslirp:default_library=static
ninja -j$JOBS
ninja install
echo "Installed in $PREFIX"
