#!/bin/bash
set -euo pipefail

LFS="${LFS:-/mnt/lfs}"
LFS_TGT="$(uname -m)-lfs-linux-gnu"
MAKEFLAGS="-j$(nproc)"
SOURCES="$LFS/sources"
DONE_DIR="$LFS/tools/.ft_linux-temp-done"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log()   { echo -e "${GREEN}[$(date +%H:%M:%S)]${NC} $*"; }
skip()  { echo -e "${YELLOW}[$(date +%H:%M:%S)] SKIP:${NC} $* (already done)"; }
error() { echo -e "${RED}[$(date +%H:%M:%S)] ERROR:${NC} $*"; exit 1; }

stage_done() { [ -f "$DONE_DIR/$1" ]; }
mark_done()  { touch "$DONE_DIR/$1"; }

fresh_src() {
    cd "$SOURCES"
    rm -rf "$1"-*/
    tar -xf "$1"-*.tar.*
    cd "$1"-*/
}

mkdir -pv "$DONE_DIR"

if [ -f "$SOURCES/md5sums.txt" ]; then
    log "Verifying tarballs in $SOURCES..."
    (cd "$SOURCES" && md5sum -c --quiet --ignore-missing md5sums.txt) || \
        error "Corrupted tarball(s) above. Delete and re-download them."
fi

if stage_done m4; then skip "M4"; else
    log "========== M4 =========="
    fresh_src m4
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(build-aux/config.guess)"
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf m4-*/
    mark_done m4
fi

if stage_done ncurses; then skip "Ncurses"; else
    log "========== Ncurses =========="
    fresh_src ncurses
    sed -i s/mawk// configure
    mkdir build && pushd build
      ../configure
      make -C include
      make -C progs tic
    popd
    ./configure \
        --prefix=/usr --host="$LFS_TGT" --build="$(./config.guess)" \
        --mandir=/usr/share/man --with-manpage-format=normal \
        --with-shared --without-normal --without-cxx-binding \
        --without-debug --without-ada --disable-stripping \
        --enable-widec
    make $MAKEFLAGS
    make DESTDIR="$LFS" TIC_PATH="$(pwd)/build/progs/tic" install
    ln -sfv libncursesw.so "$LFS/usr/lib/libncurses.so"
    sed -e 's/^#if.*XOPEN.*$/#if 1/' -i "$LFS/usr/include/curses.h"
    cd "$SOURCES" && rm -rf ncurses-*/
    mark_done ncurses
fi

if stage_done bash; then skip "Bash"; else
    log "========== Bash =========="
    fresh_src bash
    ./configure --prefix=/usr --build="$(sh support/config.guess)" \
        --host="$LFS_TGT" --without-bash-malloc bash_cv_strtold_broken=no
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    ln -sfv bash "$LFS/bin/sh"
    cd "$SOURCES" && rm -rf bash-*/
    mark_done bash
fi

if stage_done coreutils; then skip "Coreutils"; else
    log "========== Coreutils =========="
    fresh_src coreutils
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(build-aux/config.guess)" \
        --enable-install-program=hostname \
        --enable-no-install-program=kill,uptime \
        gl_cv_macro_MB_CUR_MAX_good=y
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    [ -f "$LFS/usr/bin/chroot" ] && mv -v "$LFS/usr/bin/chroot" "$LFS/usr/sbin"
    mkdir -pv "$LFS/usr/share/man/man8"
    if [ -f "$LFS/usr/share/man/man1/chroot.1" ]; then
        mv -v "$LFS/usr/share/man/man1/chroot.1" "$LFS/usr/share/man/man8/chroot.8"
        sed -i 's/"1"/"8"/' "$LFS/usr/share/man/man8/chroot.8"
    fi
    cd "$SOURCES" && rm -rf coreutils-*/
    mark_done coreutils
fi

if stage_done diffutils; then skip "Diffutils"; else
    log "========== Diffutils =========="
    fresh_src diffutils
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(./build-aux/config.guess)" \
        gl_cv_func_strcasecmp_works=y
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf diffutils-*/
    mark_done diffutils
fi

if stage_done file; then skip "File"; else
    log "========== File =========="
    fresh_src file
    mkdir build && pushd build
      ../configure --disable-bzlib --disable-libseccomp \
          --disable-xzlib --disable-zlib
      make
    popd
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(./config.guess)"
    make FILE_COMPILE="$(pwd)/build/src/file" $MAKEFLAGS
    make DESTDIR="$LFS" install
    rm -fv "$LFS/usr/lib/libmagic.la"
    cd "$SOURCES" && rm -rf file-*/
    mark_done file
fi

if stage_done findutils; then skip "Findutils"; else
    log "========== Findutils =========="
    fresh_src findutils
    ./configure --prefix=/usr --localstatedir=/var/lib/locate \
        --host="$LFS_TGT" --build="$(build-aux/config.guess)"
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf findutils-*/
    mark_done findutils
fi

if stage_done gawk; then skip "Gawk"; else
    log "========== Gawk =========="
    fresh_src gawk
    sed -i 's/extras//' Makefile.in
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(build-aux/config.guess)"
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf gawk-*/
    mark_done gawk
fi

if stage_done grep; then skip "Grep"; else
    log "========== Grep =========="
    fresh_src grep
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(./build-aux/config.guess)"
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf grep-*/
    mark_done grep
fi

if stage_done gzip; then skip "Gzip"; else
    log "========== Gzip =========="
    fresh_src gzip
    ./configure --prefix=/usr --host="$LFS_TGT"
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf gzip-*/
    mark_done gzip
fi

if stage_done make; then skip "Make"; else
    log "========== Make =========="
    fresh_src make
    ./configure --prefix=/usr --without-guile \
        --host="$LFS_TGT" --build="$(build-aux/config.guess)"
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf make-*/
    mark_done make
fi

if stage_done patch; then skip "Patch"; else
    log "========== Patch =========="
    fresh_src patch
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(build-aux/config.guess)"
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf patch-*/
    mark_done patch
fi

if stage_done sed; then skip "Sed"; else
    log "========== Sed =========="
    fresh_src sed
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(./build-aux/config.guess)"
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf sed-*/
    mark_done sed
fi

if stage_done tar; then skip "Tar"; else
    log "========== Tar =========="
    fresh_src tar
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(build-aux/config.guess)"
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    cd "$SOURCES" && rm -rf tar-*/
    mark_done tar
fi

if stage_done xz; then skip "Xz"; else
    log "========== Xz =========="
    fresh_src xz
    ./configure --prefix=/usr --host="$LFS_TGT" --build="$(build-aux/config.guess)" \
        --disable-static --docdir=/usr/share/doc/xz
    make $MAKEFLAGS && make DESTDIR="$LFS" install
    rm -fv "$LFS/usr/lib/liblzma.la"
    cd "$SOURCES" && rm -rf xz-*/
    mark_done xz
fi

if stage_done binutils-pass2; then skip "Binutils (Pass 2)"; else
    log "========== Binutils (Pass 2) =========="
    fresh_src binutils
    sed '6009s/$add_dir//' -i ltmain.sh
    mkdir -v build && cd build
    ../configure \
        --prefix=/usr --build="$(../config.guess)" \
        --host="$LFS_TGT" --disable-nls \
        --enable-shared --enable-gprofng=no \
        --disable-werror --enable-64-bit-bfd \
        --enable-new-dtags --enable-default-hash-style=gnu
    make $MAKEFLAGS
    make DESTDIR="$LFS" install
    rm -fv "$LFS/usr/lib/lib"{bfd,ctf,ctf-nobfd,opcodes,sframe}.{a,la}
    cd "$SOURCES" && rm -rf binutils-*/
    mark_done binutils-pass2
fi

if stage_done gcc-pass2; then skip "GCC (Pass 2)"; else
    log "========== GCC (Pass 2) =========="
    fresh_src gcc
    tar -xf ../mpfr-*.tar.xz && mv -v mpfr-*/ mpfr
    tar -xf ../gmp-*.tar.xz  && mv -v gmp-*/  gmp
    tar -xf ../mpc-*.tar.gz  && mv -v mpc-*/  mpc

    case $(uname -m) in
        x86_64) sed -e '/m64=/s/lib64/lib/' -i.orig gcc/config/i386/t-linux64 ;;
    esac

    sed '/thread_header =/s/@.*@/gthr-posix.h/' \
        -i libgcc/Makefile.in libstdc++-v3/include/Makefile.in

    mkdir -v build && cd build
    ../configure \
        --build="$(../config.guess)" \
        --host="$LFS_TGT" \
        --target="$LFS_TGT" \
        LDFLAGS_FOR_TARGET=-L"$PWD/$LFS_TGT/libgcc" \
        --prefix=/usr \
        --with-build-sysroot="$LFS" \
        --enable-default-pie \
        --enable-default-ssp \
        --disable-nls \
        --disable-multilib \
        --disable-libatomic \
        --disable-libgomp \
        --disable-libquadmath \
        --disable-libsanitizer \
        --disable-libssp \
        --disable-libvtv \
        --enable-languages=c,c++
    make $MAKEFLAGS
    make DESTDIR="$LFS" install
    ln -sfv gcc "$LFS/usr/bin/cc"
    cd "$SOURCES" && rm -rf gcc-*/
    mark_done gcc-pass2
fi

echo ""
log "Temporary toolchain complete! Next: 04-chroot-setup.sh (as ROOT)"
