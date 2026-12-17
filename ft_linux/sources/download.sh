#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCES_DIR="$SCRIPT_DIR"

MODE="mandatory"
if [ "${1:-}" = "--bonus" ]; then
    MODE="bonus"
    shift
fi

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

WGET_OPTS=(--prefer-family=IPv4 --continue --tries=5 --timeout=120 --waitretry=5)

if ! command -v wget &>/dev/null; then
    error "wget is required."
    exit 1
fi

if [ ! -f "$WGET_LIST" ]; then
    error "wget list not found at $WGET_LIST"
    exit 1
fi

TOTAL=$(grep -cve '^[[:space:]]*$' "$WGET_LIST" || true)
CURRENT=0
FAILED=0
FAILED_NAMES=()

log "Mode: $MODE"
log "Downloading $TOTAL packages to $SOURCES_DIR"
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
    if wget "${WGET_OPTS[@]}" -q "$url" -O "$SOURCES_DIR/$FILENAME"; then
        echo -e "${GREEN}OK${NC}"
    else
        rm -f "$SOURCES_DIR/$FILENAME"
        echo -e "${RED}FAIL${NC}"
        FAILED=$((FAILED + 1))
        FAILED_NAMES+=("$FILENAME ($url)")
    fi
done < "$WGET_LIST"

echo ""
if [ "$FAILED" -gt 0 ]; then
    warn "$FAILED packages failed. Re-run to retry:"
    for f in "${FAILED_NAMES[@]}"; do
        echo "    - $f"
    done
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
