#!/system/bin/sh
PRJNAME=$(getprop ro.boot.prjname)
[ "$PRJNAME" = 24821 ] || abort '! OnePlus 13T CN (24821) only.'
SLOT=$(getprop ro.boot.slot_suffix)
case "$SLOT" in _a|_b) ;; *) abort '! Invalid boot slot.';; esac
IMG="$MODPATH/nvbk/oplusstanvbk.img"
[ -f "$IMG" ] && [ ! -L "$IMG" ] || abort '! Missing NVBK image.'
SIZE=$(stat -c %s "$IMG") || abort '! Cannot determine NVBK length.'
case "$SIZE" in ''|*[!0-9]*) abort '! Invalid NVBK length.';; esac
[ "$SIZE" -gt 0 ] && [ "$((SIZE % 512))" = 0 ] || abort '! NVBK must be non-empty and sector aligned.'
ui_print "- NVBK: $SIZE bytes (no image hash check)"
ui_print '- DTBO Action removed; no physical partition writes'
