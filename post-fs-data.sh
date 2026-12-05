#!/system/bin/sh
# Original mechanism: rapperskull; Apache-2.0 License.
# Local maintenance: OxygenOS 17; no physical partition writes.
MODDIR=${0%/*}
IMG="$MODDIR/nvbk/oplusstanvbk.img"
WORK="$MODDIR/nvbk/mounted"
LOG="$MODDIR/post-fs-data.log"
LOCK=/dev/.oneplus13t-nvbk.lock
umask 077
# Lock is boot-local; never remove another invocation's lock.
if ! mkdir "$LOCK" 2>/dev/null; then
  echo '[WARN] NVBK invocation already running or stale lock' >> "$LOG"
  exit 1
fi
LOOP=''; DEV=''; TMP=''; RENAMED=0; COMMITTED=0; WORK_CREATED=0
log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"; }
fail() { log "ERROR: $*"; exit 1; }
cleanup() {
  rc=$?
  trap - EXIT HUP INT TERM
  if [ "$COMMITTED" = 0 ]; then
    [ -z "$TMP" ] || rm -f "$TMP"
    if [ -n "$LOOP" ]; then
      NODE="$LOOP"
      [ "$RENAMED" = 0 ] || NODE="$DEV"
      if /system/bin/losetup -d "$NODE"; then
        if [ "$RENAMED" = 1 ]; then
          if [ ! -e "$LOOP" ] && [ ! -L "$LOOP" ]; then
            mv -T "$DEV" "$LOOP" || log 'WARN: loop node restore failed; reboot required'
          else
            log 'WARN: original loop node occupied; leaving detached alias until reboot'
          fi
        fi
      else
        log 'WARN: detach failed; retaining backing file until reboot'
        WORK_CREATED=0
      fi
    fi
    [ "$WORK_CREATED" = 0 ] || rm -f "$WORK"
  fi
  rmdir "$LOCK" 2>/dev/null
  exit "$rc"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
[ ! -f "$LOG" ] || mv -f "$LOG" "$LOG.prev"
exec > "$LOG" 2>&1
log 'BEGIN v17.0.3'
# Resolve the renamed node via its actual device number, not its name.
verify_loop() {
  [ -b "$1" ] && [ ! -L "$1" ] || return 1
  hex=$(stat -c '%t:%T' "$1") || return 1
  major=${hex%:*}; minor=${hex#*:}
  case "$major:$minor" in *[!0-9a-fA-F:]*|:|*:|:*) return 1;; esac
  SYS="/sys/dev/block/$((0x$major)):$((0x$minor))"
  backing=$(cat "$SYS/loop/backing_file") || return 1
  # sysfs may report the filesystem-relative path rather than /data/... .
  case "$backing" in
    "$WORK"|"${WORK#/data}"|"$(readlink -f "$WORK")") ;;
    *) log "Unexpected loop backing: $backing"; return 1;;
  esac
  [ "$(cat "$SYS/loop/offset")" = 0 ] || return 1
  [ "$(cat "$SYS/size")" = "$((SIZE / 512))" ] || return 1
  log "Loop verified: $1 ($major:$minor hex), backing=$backing, bytes=$SIZE"
}
[ "$(getprop ro.boot.prjname)" = 24821 ] || fail 'Unsupported project'
SLOT=$(resetprop ro.boot.slot_suffix)
case "$SLOT" in _a|_b) ;; *) fail "Invalid slot: $SLOT";; esac
PART="/dev/block/bootdevice/by-name/oplusstanvbk$SLOT"
log "Project=24821 slot=$SLOT kernel=$(uname -r)"
log "Baseband=$(getprop gsm.version.baseband)"
[ -f "$IMG" ] && [ ! -L "$IMG" ] || fail 'Missing or invalid NVBK file'
SIZE=$(stat -c %s "$IMG") || fail 'Cannot determine NVBK length'
case "$SIZE" in ''|*[!0-9]*) fail 'Invalid NVBK length';; esac
[ "$SIZE" -gt 0 ] && [ "$((SIZE % 512))" = 0 ] || fail 'NVBK length is not positive and sector aligned'
log "Source length=$SIZE bytes (no image hash check)"
[ -L "$PART" ] || fail 'Partition path is not a symlink'
ORIG=$(readlink -f "$PART") || fail 'Cannot resolve partition path'
[ -b "$ORIG" ] || fail 'Partition target is not a block device'
case "$ORIG" in
  /dev/block/sd*_mod)
    verify_loop "$ORIG" || fail 'Existing redirect is not verified; leaving it untouched'
    log 'ALREADY_ACTIVE: existing redirect retained; working image not overwritten'
    COMMITTED=1
    exit 0;;
esac
# Only accept the expected UFS partition naming convention.
echo "$ORIG" | grep -Eq '^/dev/block/sd[a-z]+[0-9]+$' || fail "Unexpected original target: $ORIG"
DEV="${ORIG}_mod"
[ ! -e "$DEV" ] && [ ! -L "$DEV" ] || fail "Alias already exists: $DEV"
[ -d "$MODDIR/nvbk" ] && [ ! -L "$MODDIR/nvbk" ] || fail 'Invalid NVBK directory'
# Use a new inode every boot; do not truncate a previous backing file.
STAGE="$WORK.new.$$"
[ ! -e "$STAGE" ] && [ ! -L "$STAGE" ] || fail 'Staging collision'
cp "$IMG" "$STAGE" || { rm -f "$STAGE"; fail 'Copy failed'; }
[ "$(stat -c %s "$STAGE")" = "$SIZE" ] || { rm -f "$STAGE"; fail 'Working copy length mismatch'; }
mv -Tf "$STAGE" "$WORK" || { rm -f "$STAGE"; fail 'Cannot publish working copy'; }
WORK_CREATED=1
LOOP=$(/system/bin/losetup -sf "$WORK") || fail 'Loop allocation failed'
case "$LOOP" in /dev/block/loop[0-9]*) ;; *) LOOP=''; fail 'Unexpected loop device name';; esac
verify_loop "$LOOP" || fail 'New loop verification failed'
[ ! -e "$DEV" ] && [ ! -L "$DEV" ] || fail 'Alias collision'
mv -T "$LOOP" "$DEV" || fail 'Loop rename failed'
RENAMED=1
chcon 'u:object_r:vendor_custom_ab_block_device:s0' "$DEV" || fail 'SELinux labeling failed'
verify_loop "$DEV" || fail 'Renamed loop verification failed'
ls -lZ "$DEV"
[ "$(readlink -f "$PART")" = "$ORIG" ] || fail 'Partition link changed during setup'
TMP="$PART.nvbk.$$"
[ ! -e "$TMP" ] && [ ! -L "$TMP" ] || { TMP=''; fail 'Temporary link collision'; }
ln -s "$DEV" "$TMP" || fail 'Temporary symlink failed'
# Atomic same-directory rename is the commit point. No unlink-first window.
# Ignore catchable signals for the short commit interval.
trap '' HUP INT TERM
mv -Tf "$TMP" "$PART" || fail 'Atomic redirect failed'
COMMITTED=1
TMP=''
log "SUCCESS: $PART -> $DEV (original=$ORIG)"
ls -lZ "$PART"
exit 0
