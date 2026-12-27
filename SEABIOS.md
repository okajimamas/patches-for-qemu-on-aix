# A faster BIOS for IDE disks

The SeaBIOS image that comes with QEMU reads IDE disks through 16-bit port I/O. Each
access is expensive when the processor is emulated. Two build options change that:

    CONFIG_ATA_DMA=y
    CONFIG_ATA_PIO32=y

With DMA, loading an Alpine guest took 374 disk reads instead of about 44000. The time to
its login prompt went from 158 to 41 seconds, but its disk image was rebuilt at the same
time, so part of the gain may have come from that.

The source is SeaBIOS `rel-1.17.0`, unchanged. AIX has no assembler and linker for x86, so
build it on Linux, or in a Linux guest under this QEMU (about 5 minutes with 8 virtual
processors). In Alpine Linux, as root:

    apk add git make gcc musl-dev python3 binutils
    git clone --depth 1 -b rel-1.17.0 https://git.seabios.org/seabios.git
    cd seabios
    printf 'CONFIG_QEMU=y\nCONFIG_ROM_SIZE=256\nCONFIG_ATA_DMA=y\nCONFIG_ATA_PIO32=y\n' > .config
    make olddefconfig
    make -j8

Copy `out/bios.bin` to the host and start QEMU with `-bios bios.bin`. The image built this
way started Alpine, Debian, ReactOS, Haiku, KolibriOS, TempleOS and 9front.

SeaBIOS is under the LGPL, version 3. If you pass the image on, you must also offer its
source and the build configuration.
