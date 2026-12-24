#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

SOURCES="${SOURCES:-/sources}"
STATE_FILE="${STATE_FILE:-/root/.ft_linux_bonus_x.state}"
export SOURCES STATE_FILE
export MAKEFLAGS="${MAKEFLAGS:--j$(nproc)}"
export XORG_PREFIX="${XORG_PREFIX:-/usr}"
export XORG_CONFIG="--prefix=$XORG_PREFIX --sysconfdir=/etc --localstatedir=/var --disable-static"

require_root
require_dir "$SOURCES"

START_FROM=""
LIST_ONLY=0

while [ $# -gt 0 ]; do
    case "$1" in
        --list) LIST_ONLY=1; shift ;;
        --from) START_FROM="$2"; shift 2 ;;
        --reset) rm -f "$STATE_FILE"; log "Bonus state reset."; shift ;;
        *) error "Unknown option: $1" ;;
    esac
done

SKIPPING=0
if [ -n "$START_FROM" ]; then
    SKIPPING=1
fi

pkg_begin() {
    local name="$1"
    if [ "$SKIPPING" -eq 1 ]; then
        if [ "$name" = "$START_FROM" ]; then
            SKIPPING=0
        else
            log "SKIP $name (waiting for --from $START_FROM)"
            return 1
        fi
    fi
    if is_done "$name"; then
        log "SKIP $name (already done)"
        return 1
    fi
    log "========== Building $name =========="
    return 0
}

pkg_end() {
    mark_done "$1"
    ldconfig 2>/dev/null || true
    log "$1 complete."
}

xorg_autotools() {
    local name="$1"
    shift
    pkg_begin "$name" || return 0
    extract_src "${name}-*"
    enter_src "$name"
    ./configure $XORG_CONFIG "$@"
    make $MAKEFLAGS
    make install
    clean_src "$name"
    pkg_end "$name"
}

build_xorg_env() {
    pkg_begin "xorg-env" || return 0
    mkdir -pv /etc/profile.d
    cat > /etc/profile.d/xorg.sh << EOF
XORG_PREFIX="$XORG_PREFIX"
XORG_CONFIG="--prefix=\$XORG_PREFIX --sysconfdir=/etc --localstatedir=/var --disable-static"
export XORG_PREFIX XORG_CONFIG
EOF
    chmod 644 /etc/profile.d/xorg.sh
    pkg_end "xorg-env"
}

build_util_macros() { xorg_autotools "util-macros"; }

build_xorgproto() {
    pkg_begin "xorgproto" || return 0
    extract_src "xorgproto-*"
    enter_src "xorgproto"
    mkdir -pv build && cd build
    meson setup --prefix=$XORG_PREFIX --buildtype=release ..
    ninja
    ninja install
    clean_src "xorgproto"
    pkg_end "xorgproto"
}

build_libXau() { xorg_autotools "libXau"; }
build_libXdmcp() { xorg_autotools "libXdmcp"; }

build_xcb_proto() {
    pkg_begin "xcb-proto" || return 0
    extract_src "xcb-proto-*"
    enter_src "xcb-proto"
    PYTHON=python3 ./configure $XORG_CONFIG
    make $MAKEFLAGS
    make install
    clean_src "xcb-proto"
    pkg_end "xcb-proto"
}

build_libxcb() {
    pkg_begin "libxcb" || return 0
    extract_src "libxcb-*"
    enter_src "libxcb"
    ./configure $XORG_CONFIG --without-doxygen --docdir=$XORG_PREFIX/share/doc/libxcb
    make $MAKEFLAGS
    make install
    clean_src "libxcb"
    pkg_end "libxcb"
}

build_xtrans() { xorg_autotools "xtrans"; }

build_libX11() {
    pkg_begin "libX11" || return 0
    extract_src "libX11-*"
    enter_src "libX11"
    ./configure $XORG_CONFIG --docdir=$XORG_PREFIX/share/doc/libX11
    make $MAKEFLAGS
    make install
    clean_src "libX11"
    pkg_end "libX11"
}

build_libXext() { xorg_autotools "libXext"; }
build_libICE() { xorg_autotools "libICE"; }
build_libSM() { xorg_autotools "libSM"; }

build_libXt() {
    pkg_begin "libXt" || return 0
    extract_src "libXt-*"
    enter_src "libXt"
    ./configure $XORG_CONFIG --with-appdefaultdir=/etc/X11/app-defaults --docdir=$XORG_PREFIX/share/doc/libXt
    make $MAKEFLAGS
    make install
    clean_src "libXt"
    pkg_end "libXt"
}

build_libXmu() { xorg_autotools "libXmu"; }

build_libXpm() {
    pkg_begin "libXpm" || return 0
    extract_src "libXpm-*"
    enter_src "libXpm"
    ./configure $XORG_CONFIG --disable-open-zfile
    make $MAKEFLAGS
    make install
    clean_src "libXpm"
    pkg_end "libXpm"
}

build_libXaw() { xorg_autotools "libXaw"; }
build_libXfixes() { xorg_autotools "libXfixes"; }
build_libXcomposite() { xorg_autotools "libXcomposite"; }
build_libXrender() { xorg_autotools "libXrender"; }
build_libXcursor() { xorg_autotools "libXcursor"; }
build_libXdamage() { xorg_autotools "libXdamage"; }
build_libfontenc() { xorg_autotools "libfontenc"; }

build_libXfont2() {
    pkg_begin "libXfont2" || return 0
    extract_src "libXfont2-*"
    enter_src "libXfont2"
    ./configure $XORG_CONFIG --disable-devel-docs
    make $MAKEFLAGS
    make install
    clean_src "libXfont2"
    pkg_end "libXfont2"
}

build_libpng() {
    pkg_begin "libpng" || return 0
    extract_src "libpng-*"
    enter_src "libpng"
    ./configure --prefix=/usr --disable-static
    make $MAKEFLAGS
    make install
    clean_src "libpng"
    pkg_end "libpng"
}

build_freetype() {
    pkg_begin "freetype" || return 0
    extract_src "freetype-*"
    enter_src "freetype"
    ./configure --prefix=/usr --enable-freetype-config --disable-static
    make $MAKEFLAGS
    make install
    clean_src "freetype"
    pkg_end "freetype"
}

build_fontconfig() {
    pkg_begin "fontconfig" || return 0
    extract_src "fontconfig-*"
    enter_src "fontconfig"
    if [ -x configure ]; then
        ./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --disable-docs --docdir=/usr/share/doc/fontconfig
        make $MAKEFLAGS
        make install
    else
        mkdir -pv build && cd build
        meson setup --prefix=/usr --sysconfdir=/etc --localstatedir=/var \
            --buildtype=release -Ddoc=disabled -Dtests=disabled ..
        ninja
        ninja install
    fi
    clean_src "fontconfig"
    pkg_end "fontconfig"
}

build_libXft() { xorg_autotools "libXft"; }
build_libXi() { xorg_autotools "libXi"; }
build_libXinerama() { xorg_autotools "libXinerama"; }
build_libXrandr() { xorg_autotools "libXrandr"; }
build_libXres() { xorg_autotools "libXres"; }
build_libXtst() { xorg_autotools "libXtst"; }
build_libXv() { xorg_autotools "libXv"; }
build_libXxf86vm() { xorg_autotools "libXxf86vm"; }

build_libpciaccess() {
    pkg_begin "libpciaccess" || return 0
    extract_src "libpciaccess-*"
    enter_src "libpciaccess"
    mkdir -pv build && cd build
    meson setup --prefix=$XORG_PREFIX --buildtype=release ..
    ninja
    ninja install
    clean_src "libpciaccess"
    pkg_end "libpciaccess"
}

build_libxkbfile() { xorg_autotools "libxkbfile"; }
build_libxshmfence() { xorg_autotools "libxshmfence"; }

build_libudev_pc() {
    pkg_begin "libudev-pc" || return 0
    if [ ! -f /usr/lib/pkgconfig/libudev.pc ]; then
        cat > /usr/lib/pkgconfig/libudev.pc << 'EOF'
prefix=/usr
exec_prefix=${prefix}
libdir=${exec_prefix}/lib
includedir=${prefix}/include

Name: libudev
Description: Library to access udev device information
Version: 257
Libs: -L${libdir} -ludev
Cflags: -I${includedir}
EOF
    fi
    pkg_end "libudev-pc"
}

build_mkfontscale() { xorg_autotools "mkfontscale"; }
build_bdftopcf() { xorg_autotools "bdftopcf"; }

build_libxcvt() {
    pkg_begin "libxcvt" || return 0
    extract_src "libxcvt-*"
    enter_src "libxcvt"
    mkdir -pv build && cd build
    meson setup --prefix=$XORG_PREFIX --buildtype=release ..
    ninja
    ninja install
    clean_src "libxcvt"
    pkg_end "libxcvt"
}

python_module() {
    local name="$1"
    pkg_begin "$name" || return 0
    extract_src "${name}-*"
    enter_src "$name"
    pip3 install --no-deps --no-build-isolation --no-index --root-user-action=ignore .
    clean_src "$name"
    pkg_end "$name"
}

build_mako() { python_module "mako"; }
build_pyyaml() {
    export PYYAML_FORCE_LIBYAML=0
    python_module "pyyaml"
}

build_pixman() {
    pkg_begin "pixman" || return 0
    extract_src "pixman-*"
    enter_src "pixman"
    mkdir -pv build && cd build
    meson setup --prefix=/usr --buildtype=release ..
    ninja
    ninja install
    clean_src "pixman"
    pkg_end "pixman"
}

build_libdrm() {
    pkg_begin "libdrm" || return 0
    extract_src "libdrm-*"
    enter_src "libdrm"
    mkdir -pv build && cd build
    meson setup --prefix=/usr --buildtype=release \
        -Dudev=false -Dvalgrind=disabled ..
    ninja
    ninja install
    clean_src "libdrm"
    pkg_end "libdrm"
}

build_mesa() {
    pkg_begin "mesa" || return 0
    extract_src "mesa-*"
    enter_src "mesa"
    mkdir -pv build && cd build
    meson setup --prefix=/usr --buildtype=release \
        -Dplatforms=x11 \
        -Dgallium-drivers=softpipe \
        -Dvulkan-drivers=[] \
        -Dglx=dri \
        -Dgbm=disabled \
        -Degl=disabled \
        -Dllvm=disabled \
        -Dgles1=disabled \
        -Dgles2=disabled \
        -Dvalgrind=disabled \
        -Dlibunwind=disabled \
        -Dxmlconfig=disabled \
        ..
    ninja
    ninja install
    clean_src "mesa"
    pkg_end "mesa"
}

build_libepoxy() {
    pkg_begin "libepoxy" || return 0
    extract_src "libepoxy-*"
    enter_src "libepoxy"
    mkdir -pv build && cd build
    meson setup --prefix=/usr --buildtype=release -Dglx=yes -Degl=no ..
    ninja
    ninja install
    clean_src "libepoxy"
    pkg_end "libepoxy"
}

build_xkeyboard_config() {
    pkg_begin "xkeyboard-config" || return 0
    extract_src "xkeyboard-config-*"
    enter_src "xkeyboard-config"
    mkdir -pv build && cd build
    meson setup --prefix=$XORG_PREFIX --buildtype=release ..
    ninja
    ninja install
    clean_src "xkeyboard-config"
    pkg_end "xkeyboard-config"
}

build_libevdev() {
    pkg_begin "libevdev" || return 0
    extract_src "libevdev-*"
    enter_src "libevdev"
    mkdir -pv build && cd build
    meson setup --prefix=/usr --buildtype=release -Ddocumentation=disabled ..
    ninja
    ninja install
    clean_src "libevdev"
    pkg_end "libevdev"
}

build_mtdev() {
    pkg_begin "mtdev" || return 0
    extract_src "mtdev-*"
    enter_src "mtdev"
    ./configure --prefix=/usr --disable-static
    make $MAKEFLAGS
    make install
    clean_src "mtdev"
    pkg_end "mtdev"
}

build_xorg_server() {
    pkg_begin "xorg-server" || return 0
    extract_src "xorg-server-*"
    enter_src "xorg-server"
    ./configure $XORG_CONFIG \
        --with-xkb-path=/usr/share/X11/xkb \
        --with-xkb-output=/var/lib/xkb \
        --enable-suid-wrapper \
        --disable-systemd-logind \
        --disable-config-hal \
        --disable-glamor \
        --enable-xorg \
        --disable-xephyr \
        --disable-xvfb \
        --disable-xnest \
        --disable-dmx
    make $MAKEFLAGS
    make install
    mkdir -pv /etc/X11/xorg.conf.d
    clean_src "xorg-server"
    pkg_end "xorg-server"
}

build_xf86_input_evdev() { xorg_autotools "xf86-input-evdev"; }
build_xf86_video_vesa() { xorg_autotools "xf86-video-vesa"; }
build_xkbcomp() { xorg_autotools "xkbcomp"; }
build_setxkbmap() { xorg_autotools "setxkbmap"; }
build_xauth() { xorg_autotools "xauth"; }

build_xinit() {
    pkg_begin "xinit" || return 0
    extract_src "xinit-*"
    enter_src "xinit"
    ./configure $XORG_CONFIG --with-xinitdir=/etc/X11/xinit
    make $MAKEFLAGS
    make install
    ldconfig
    clean_src "xinit"
    pkg_end "xinit"
}

build_font_util() { xorg_autotools "font-util"; }

build_encodings() {
    pkg_begin "encodings" || return 0
    extract_src "encodings-*"
    enter_src "encodings"
    ./configure $XORG_CONFIG
    make $MAKEFLAGS
    make install
    clean_src "encodings"
    pkg_end "encodings"
}

build_font_alias() { xorg_autotools "font-alias"; }
build_font_misc_misc() { xorg_autotools "font-misc-misc"; }
build_font_cursor_misc() { xorg_autotools "font-cursor-misc"; }

build_xterm() {
    pkg_begin "xterm" || return 0
    extract_src "xterm-*"
    enter_src "xterm"
    ./configure $XORG_CONFIG --with-app-defaults=/etc/X11/app-defaults
    make $MAKEFLAGS
    make install
    make install-ti 2>/dev/null || true
    clean_src "xterm"
    pkg_end "xterm"
}

build_dwm() {
    pkg_begin "dwm" || return 0
    extract_src "dwm-*"
    enter_src "dwm"
    sed -i 's|^PREFIX = .*|PREFIX = /usr|' config.mk
    sed -i 's|^X11INC = .*|X11INC = /usr/include/X11|' config.mk
    sed -i 's|^X11LIB = .*|X11LIB = /usr/lib|' config.mk
    make $MAKEFLAGS
    make install
    clean_src "dwm"
    pkg_end "dwm"
}

build_dejavu_fonts() {
    pkg_begin "dejavu-fonts" || return 0
    extract_src "dejavu-fonts-ttf-*"
    enter_src "dejavu-fonts-ttf"
    install -v -d -m755 /usr/share/fonts/dejavu
    install -v -m644 ttf/*.ttf /usr/share/fonts/dejavu
    fc-cache -f
    clean_src "dejavu-fonts-ttf"
    pkg_end "dejavu-fonts"
}

build_xorg_input_conf() {
    pkg_begin "xorg-conf-v4" || return 0
    rm -f /etc/X11/xorg.conf.d/00-input.conf
    local kbd_ev mouse_ev
    kbd_ev=$(awk '/^H: Handlers=/ && /kbd/ && /leds/ {for(i=1;i<=NF;i++){sub(/^Handlers=/,"",$i); if($i~/^event[0-9]+$/){print $i; exit}}}' /proc/bus/input/devices)
    mouse_ev=$(awk 'BEGIN{m=0} /^N: .*Mouse/{m=1} /^H: Handlers=/ && m {for(i=1;i<=NF;i++){sub(/^Handlers=/,"",$i); if($i~/^event[0-9]+$/){print $i; exit}}}' /proc/bus/input/devices)
    [ -n "$kbd_ev" ] || error "Keyboard device not found in /proc/bus/input/devices"
    [ -n "$mouse_ev" ] || error "Mouse device not found in /proc/bus/input/devices"
    cat > /etc/X11/xorg.conf << EOF
Section "Device"
    Identifier "VideoCard0"
    Driver "vesa"
EndSection

Section "Screen"
    Identifier "Screen0"
    Device "VideoCard0"
    DefaultDepth 24
    SubSection "Display"
        Depth 24
        Modes "1024x768" "800x600"
    EndSubSection
EndSection

Section "InputDevice"
    Identifier "Keyboard0"
    Driver "evdev"
    Option "Device" "/dev/input/${kbd_ev}"
    Option "CoreKeyboard"
    Option "XkbLayout" "us"
EndSection

Section "InputDevice"
    Identifier "Mouse0"
    Driver "evdev"
    Option "Device" "/dev/input/${mouse_ev}"
    Option "CorePointer"
EndSection

Section "ServerLayout"
    Identifier "DefaultLayout"
    Screen 0 "Screen0" 0 0
    InputDevice "Keyboard0" "CoreKeyboard"
    InputDevice "Mouse0" "CorePointer"
EndSection
EOF
    log "Configured Xorg: vesa screen, keyboard=${kbd_ev}, mouse=${mouse_ev}"
    pkg_end "xorg-conf-v4"
}

install_xinitrc() {
    pkg_begin "xinitrc" || return 0
    mkdir -pv /etc/X11/xinit /root
    cat > /etc/X11/xinit/xinitrc << 'EOF'
#!/bin/sh
userresources=$HOME/.Xresources
usermodmap=$HOME/.Xmodmap
sysresources=/etc/X11/xinit/.Xresources
sysmodmap=/etc/X11/xinit/.Xmodmap

[ -f $sysresources ] && xrdb -merge $sysresources
[ -f $sysmodmap ] && xmodmap $sysmodmap
[ -f $userresources ] && xrdb -merge $userresources
[ -f $usermodmap ] && xmodmap $usermodmap

xterm &
exec dwm
EOF
    chmod 755 /etc/X11/xinit/xinitrc
    cp -v /etc/X11/xinit/xinitrc /root/.xinitrc
    pkg_end "xinitrc"
}

PACKAGES=(
    xorg-env
    util-macros xorgproto font-util libXau libXdmcp xcb-proto libxcb
    xtrans libX11 libXext libICE libSM libXt libXmu libXpm libXaw
    libXfixes libXcomposite libXrender libXcursor libXdamage
    libfontenc libpng freetype fontconfig libXfont2 libXft
    libXi libXinerama libXrandr libXres libXtst libXv libXxf86vm
    libpciaccess libxkbfile libxshmfence libxcvt
    mako pyyaml
    pixman libdrm mesa libepoxy
    xkbcomp setxkbmap xauth xkeyboard-config
    libevdev mtdev
    xorg-server libudev-pc xf86-input-evdev xf86-video-vesa
    xinit
    mkfontscale bdftopcf
    encodings font-alias font-misc-misc font-cursor-misc
    dejavu-fonts
    xterm dwm xorg-input-conf xinitrc
)

if [ "$LIST_ONLY" -eq 1 ]; then
    printf '%s\n' "${PACKAGES[@]}"
    exit 0
fi

log "Starting bonus X stack (Xorg + dwm + xterm)"
log "SOURCES=$SOURCES  XORG_PREFIX=$XORG_PREFIX"
log "State file: $STATE_FILE"
echo ""

for pkg in "${PACKAGES[@]}"; do
    fn="build_${pkg//-/_}"
    if declare -f "$fn" >/dev/null; then
        "$fn"
    else
        warn "No build function for $pkg"
    fi
done

echo ""
log "Bonus X build finished."
log "Demo: startx   # opens xterm under dwm"
log "Need display drivers in the kernel (vesa / simpledrm / virtio-gpu)."
