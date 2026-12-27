# Patches for QEMU on AIX

Patches and instructions for building QEMU 11.2.0 on 64-bit IBM AIX 7.3 (POWER,
big-endian). The result runs x86_64 guests on an AIX host, with user networking, over
VNC or in a GTK 3 window. The processor is emulated in software (TCG); there is no
hardware acceleration.

This is part of a personal project to port modern software to AIX, using AI. The full list is at [porting-to-aix-with-ai](https://github.com/okajimamas/porting-to-aix-with-ai).

This is an independent project, not affiliated with, endorsed by or supported by the
QEMU project or IBM. QEMU is a trademark of Fabrice Bellard, AIX of IBM. The names are
used only to say what the patches are for. This repository has no binaries, no disk
images and no operating systems.

## Why this exists

I like AIX, and it made me sad that there is not a single supported web browser for it. So I decided to see modern software running on AIX, using AI.

This is an experimental project, not a polished or production-ready port, and it has only been tested lightly. If you use AIX, I hope it saves you some time.

## Credits

QEMU is the work of Fabrice Bellard and the many QEMU contributors, libslirp of the
libslirp developers, and SeaBIOS of Kevin O'Connor and its contributors. We thank them.

Only the differences needed for AIX, and a few fixes found on the way, are here. If
something breaks with these patches, it is our fault, not theirs: please report it here
and not to them.

No patch in this repository was taken from someone else. In one place the result is close
to existing code: the loop of about ten lines in patch 0002 that looks for abbreviated
long options is built much like the one in `getopt_long.c` of OpenBSD and FreeBSD, by Todd
C. Miller, Dieter Baron and Thomas Klausner. It is not a copy, but we credit them, and
`util/getopt-aix.c` repeats the copyright and licence notices of that file.

## How this was made

The patches, scripts and documents were written by Claude Code, Anthropic's AI coding
tool. okajimamas directed the work.

QEMU itself has [rules for contributions made with AI
tools](https://www.qemu.org/docs/master/devel/llm-usage.html). These patches have not
been submitted there. Please read those rules before you send any of this upstream.

## The patches

In `patches/qemu`, for the tag `v11.2.0`:

| Patch | What it does | Only for AIX? |
|---|---|---|
| 0001 | recognises the host, the processor features and the calling convention | yes |
| 0002 | adds `getopt_long()`, which the AIX C library lacks | yes |
| 0003 | works around macros and structures of the AIX headers; adds `daemon()` | yes |
| 0004 | opens pseudo-terminals through `/dev/ptc` | yes |
| 0005 | supports I/O vectors with more than the 16 elements that AIX allows | yes |
| 0006 | faster lookup of translated code: no stall after each indirect jump | no |
| 0007 | carry-less multiplication with `vpmsumd` (POWER8 and later) | no, POWER |
| 0008 | no `lq`/`stq` for misaligned addresses, which made AES-GCM with AVX slow | no, POWER |
| 0009 | fixes `VINSERTI128`/`VINSERTF128` on big-endian hosts: wrong results in guests with AVX | no, big-endian |

In `patches/libslirp`, for the revision that QEMU 11.2.0 uses: one patch for a clash
between two headers.

## What was tested

On AIX 7300-04-02 on POWER11, these guests started: Alpine Linux, Debian 13 with an Xfce
desktop, Haiku, ReactOS, KolibriOS, TempleOS and 9front. They used the BIOS described in
[SEABIOS.md](SEABIOS.md). QEMU's unit tests ran without a failure.

## Known problems

- Guests with `-cpu Haswell` or `Skylake-Client` hang before the login prompt. `max`,
  `qemu64`, `SandyBridge` and `EPYC-v4` start.
- No sound.
- Speed varies: about a third of otherwise equal runs reached only half the speed in a
  SHA-256 test.
- With the BIOS that comes with QEMU, starting from an IDE disk is slow.
  [SEABIOS.md](SEABIOS.md) describes how to build a faster one.

## Building

See [BUILDING.md](BUILDING.md).

## Licence

The patches are under the licence of the files they change. New files in QEMU are under
the GNU General Public License, version 2 or later, and so are the build scripts here.
`util/getopt-aix.c` also carries the ISC and BSD 2-clause notices mentioned under Credits.
QEMU as a whole is under version 2: see [LICENSE](LICENSE), which is QEMU's own copy of
that licence. Patches 0006 and 0009 change files under the LGPL, version 2.1
or later, see [COPYING.LIB](COPYING.LIB). Some of the other files are under the MIT licence,
and so is `src/util.h`, which the libslirp patch changes: see [COPYING.MIT](COPYING.MIT).
SeaBIOS is under the LGPL, version 3; nothing of it is included here.

If you pass on what you build, you must also offer the source, including these patches.
