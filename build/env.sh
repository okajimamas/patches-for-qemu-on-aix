# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (c) 2026 okajimamas
# Settings for the build scripts. Change them here or set them before you start.
: ${WORK:=$HOME/qemu-aix}         # sources, objects and the result
: ${LLVM:=/opt/llvm-22}           # Clang 22 for AIX
: ${GTK3:=/opt/gtk3-common}       # GTK 3, see BUILDING.md; only needed for the window
: ${JOBS:=8}
: ${PREFIX:=$WORK/inst}
FW=/opt/freeware
# Where the programs look for their libraries. $FW/lib comes before lib64, see BUILDING.md.
if [ -n "$NO_GTK" ]; then LIBS=; else LIBS=$GTK3/lib:; fi
RUNPATH=$LIBS$FW/lib/pthread/ppc64:$FW/lib:$FW/lib64:/usr/lib:/lib
export WORK LLVM GTK3 JOBS PREFIX RUNPATH NO_GTK
export PATH=$FW/bin:/usr/bin:/usr/sbin:/etc OBJECT_MODE=64 LC_ALL=C
export PYTHONUTF8=1 PYTHONDONTWRITEBYTECODE=1 TMPDIR=$WORK/tmp
PKG_CONFIG_PATH=$FW/lib64/pkgconfig:$FW/lib/pkgconfig
[ -n "$NO_GTK" ] || PKG_CONFIG_PATH=$GTK3/lib/pkgconfig:$GTK3/share/pkgconfig:$PKG_CONFIG_PATH
export PKG_CONFIG_PATH
unset LIBPATH
mkdir -p $TMPDIR $WORK/bin
