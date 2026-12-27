# Building QEMU 11.2.0 on AIX 7.3

The scripts in `build/` were run from start to end with `NO_GTK=1` on AIX 7300-04-02 on
POWER11. With 48 jobs the build took 3 and a half minutes and 2.7 GB, all 104 unit test
programs passed, and Alpine Linux started to its login prompt. The version with the window
was built with the same settings, but by hand and not with these scripts.

## 1. What you need

- AIX 7.3, 64-bit, POWER8 or later. Built on 7300-04-02.
- Clang 22.1.8: `clang+llvm-22.1.8-powerpc64-ibm-aix-7.2.tar.xz` from
  [IBM's releases](https://github.com/IBM/llvm-project/releases). Set `LLVM` to the
  folder where you unpack it.
- From the AIX Toolbox, with the versions used: bash 5.3, coreutils 9.5, sed 4.9,
  make 4.4.1, git 2.51.2, curl 8.24.0, python3 3.12.16 with pip, meson 1.12.1,
  ninja-build 1.13.2, pkg-config 0.29.2, bison 3.8.2, flex 2.6.4, gettext 0.21,
  glib2 2.87.3, libffi 3.4.4, libpng 1.6.53, zlib 1.4, and the `-devel` packages of
  the libraries.
- For the window: GTK 3 with pixman 0.46.4, for example from
  [patches-for-gtk3-on-aix](https://github.com/okajimamas/patches-for-gtk3-on-aix)
  (`gtk3-common-unofficial` and its `-devel` package).
- Without the window: `pixman-devel` from the AIX Toolbox (0.42.2 was used).

## 2. Get the source

    export WORK=/path/with/space LLVM=/path/to/llvm-22 JOBS=16
    ksh build/1-get-source.sh

This gets QEMU and its subprojects from gitlab.com and gitlab.freedesktop.org at the
revisions that belong to 11.2.0, and applies the patches.

## 3. Build

    ksh build/2-build.sh             # with GTK 3
    NO_GTK=1 ksh build/2-build.sh    # VNC and text only

The result goes to `$WORK/inst`; set `PREFIX` for another place. To build the other
variant later, use a new `WORK` or remove `$WORK/obj` first.

Reasons for some of the settings:

- `configure` runs under bash, because the `sh` of AIX breaks its quoting.
- `--disable-auth-pam`: the unit test for PAM dumped core on AIX.
- `--enable-download` lets `configure` fetch missing parts, so the machine needs access to
  the internet during the build too. It gets the Python modules setuptools, wheel, packaging
  and qemu.qmp. pip keeps copies of them in `$HOME/.cache/pip`.
- libslirp is built as part of QEMU and linked statically.
- **A static pixman does not work inside QEMU on AIX.** Its constructor never runs, and
  every drawing call fails with "No composite function found". Use a shared one.
- `/opt/freeware/lib` comes before `/opt/freeware/lib64` in the library path. Otherwise
  a second copy of libintl is loaded and GTK shows no translations.

Never put the folder with the GTK libraries into `LIBPATH` for a whole session: AIX's own
X programs don't start with its `libX11.a`.

## 4. Test

Each unit test is a program of its own:

    cd $WORK/obj
    MALLOC_PERTURB_= G_TEST_SRCDIR=$WORK/src/tests/unit G_TEST_BUILDDIR=$PWD/tests/unit \
      timeout -k 5 60 ./tests/unit/test-iov

There is no `iasl` for AIX, so the ACPI table tests can't disassemble.

## 5. Run

    $WORK/inst/bin/qemu-system-x86_64 -m 2048 -smp 2 -drive file=disk.qcow2

Add `-nographic` for a text console, or `-display vnc=127.0.0.1:1` for VNC.
