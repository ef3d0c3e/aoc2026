#!/usr/bin/env bash
[ -z "${2:-}" ] && echo "usage: $0 PART INPUT" && exit 1
part=${1:-1}
input=${2:-input}

conflict() { printf '(?=([^?]))(?:.{%d})+(?!\\1)[^?]' "$1"; }

barcodes=$(grep . "$input")

if [[ $part == 1 ]]; then
    total=0
    p=0
    while [[ -n $barcodes ]]; do
        ((total += $(wc -l <<< "$barcodes") ))
        ((++p))
        barcodes=$(grep -P "$(conflict $p)" <<< "$barcodes" || :)
    done
    echo "$total"
else
    barcode=$(tr -d '\n' <<< "$barcodes")
    p=1
    while grep -qP "$(conflict $p)" <<< "$barcode"; do
        ((++p))
    done
    echo "$p"
fi
