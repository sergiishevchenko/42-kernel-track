#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCES_DIR="$SCRIPT_DIR"

MODE="mandatory"
INSECURE=0
while [ $# -gt 0 ]; do
    case "$1" in
        --bonus) MODE="bonus"; shift ;;
        --insecure) INSECURE=1; shift ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

if [ "$MODE" = "bonus" ]; then
    WGET_LIST="$SCRIPT_DIR/bonus-wget-list.txt"
    MD5SUMS="$SCRIPT_DIR/bonus-md5sums.txt"
else
    WGET_LIST="$SCRIPT_DIR/wget-list.txt"
    MD5SUMS="$SCRIPT_DIR/md5sums.txt"
fi

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()   { echo -e "${GREEN}[+]${NC} $*"; }
warn()  { echo -e "${YELLOW}[!]${NC} $*"; }
error() { echo -e "${RED}[-]${NC} $*"; }

WGET_OPTS=(--prefer-family=IPv4 --continue --tries=3 --timeout=120 --waitretry=5)
if [ "$INSECURE" -eq 1 ]; then
    WGET_OPTS+=(--no-check-certificate)
fi

LFS_MIRRORS=(
    "https://mirror.koddos.net/lfs/lfs-packages/12.4"
    "https://mirror.dogado.de/LFS/lfs-packages/12.4"
    "https://ftp.lfs-matrix.net/pub/lfs/lfs-packages/12.4"
)

if ! command -v wget &>/dev/null; then
    error "wget is required."
    exit 1
fi

if [ ! -f "$WGET_LIST" ]; then
    error "wget list not found at $WGET_LIST"
    exit 1
fi

candidate_urls() {
    local url="$1"
    local name="$2"
    local out=()

    out+=("$url")

    case "$url" in
        *ftp.gnu.org/gnu/*|*ftpmirror.gnu.org/gnu/*|*ftpmirror.gnu.org/*)
            local path="${url#*gnu.org/}"
            path="${path#gnu/}"
            out+=("https://ftpmirror.gnu.org/gnu/$path")
            out+=("https://mirrors.kernel.org/gnu/$path")
            out+=("https://mirror.netcologne.de/gnu/$path")
            ;;
    esac

    if [ "$MODE" = "mandatory" ]; then
        local mirror
        for mirror in "${LFS_MIRRORS[@]}"; do
            out+=("$mirror/$name")
        done
    fi

    printf '%s\n' "${out[@]}" | awk 'NF && !seen[$0]++'
}

try_download() {
    local dest="$1"
    shift
    local url err=""
    for url in "$@"; do
        if err=$(wget "${WGET_OPTS[@]}" -q -O "$dest" "$url" 2>&1); then
            return 0
        fi
        rm -f "$dest"
    done
    echo -e "${RED}FAIL${NC}"
    if [ -n "$err" ]; then
        echo -e "         ${YELLOW}${err##*$'\n'}${NC}"
    fi
    return 1
}

TOTAL=$(grep -cve '^[[:space:]]*$' "$WGET_LIST" || true)
CURRENT=0
FAILED=0
FAILED_NAMES=()

log "Mode: $MODE"
log "Downloading $TOTAL packages to $SOURCES_DIR"
if [ "$MODE" = "mandatory" ]; then
    log "Fallback mirrors: LFS package mirrors (EU/US)"
fi
echo ""

while IFS= read -r url; do
    [ -z "$url" ] && continue
    [[ "$url" =~ ^# ]] && continue
    CURRENT=$((CURRENT + 1))
    FILENAME=$(basename "$url")

    if [ -f "$SOURCES_DIR/$FILENAME" ]; then
        echo -e "  [${CURRENT}/${TOTAL}] ${YELLOW}SKIP${NC} $FILENAME"
        continue
    fi

    echo -ne "  [${CURRENT}/${TOTAL}] Downloading $FILENAME... "
    mapfile -t URLS < <(candidate_urls "$url" "$FILENAME")
    if try_download "$SOURCES_DIR/$FILENAME" "${URLS[@]}"; then
        echo -e "${GREEN}OK${NC}"
    else
        FAILED=$((FAILED + 1))
        FAILED_NAMES+=("$FILENAME")
    fi
done < "$WGET_LIST"

echo ""
if [ "$FAILED" -gt 0 ]; then
    warn "$FAILED packages failed. Re-run to retry:"
    for f in "${FAILED_NAMES[@]}"; do
        echo "    - $f"
    done
    echo ""
    warn "If HTTPS fails for everything: sudo apt install -y ca-certificates"
    warn "Or fetch the full bundle:"
    echo "    wget https://mirror.koddos.net/lfs/lfs-packages/12.4/12.4-systemd.tar.xz"
else
    log "All packages downloaded!"
fi

if [ -f "$MD5SUMS" ]; then
    echo ""
    log "Verifying known checksums from $(basename "$MD5SUMS")..."
    pushd "$SOURCES_DIR" > /dev/null
    MISSING=0
    while read -r hash name; do
        [ -z "${name:-}" ] && continue
        if [ ! -f "$name" ]; then
            continue
        fi
        if echo "$hash  $name" | md5sum -c - >/dev/null 2>&1; then
            echo -e "  ${GREEN}OK${NC}  $name"
        else
            echo -e "  ${RED}FAIL${NC}  $name"
            MISSING=$((MISSING + 1))
        fi
    done < "$MD5SUMS"
    if [ "$MISSING" -eq 0 ]; then
        log "Checksum verification finished."
    else
        warn "$MISSING checksum mismatch(es)."
    fi
    popd > /dev/null
fi

exit "$FAILED"
