# Extract the directory path and change directory
MODDIR="${0%/*}"
cd "$MODDIR" || exit 1

# A root manager runs this script with its own busybox, but a manual bootstrap has nothing in
# front of it except Android's utilities, so this is written for toybox's unshare: it makes a
# mount namespace with -m and takes no propagation flag. The namespace therefore marks its own
# root slave before handing over, which is what keeps the daemon's dex2oat bind-mounts out of
# the global one.
start_daemon() {
    unshare -m /system/bin/sh -c '
        mount -o rslave none / || echo "xiaoyv: this mount namespace stays shared" >&2
        exec "$0" "$@"
    ' "$MODDIR/daemon" "$@" &
    echo $!
}

DAEMON_PID=$(start_daemon)
LOG_DIR="/data/adb/xiaoyv/log"
LOG_FILE="$LOG_DIR/daemon.log"
mkdir -p "$LOG_DIR"

# rotate logs: keep at most 3 rotated copies
[ -f "$LOG_FILE.3" ] && rm -f "$LOG_FILE.3"
[ -f "$LOG_FILE.2" ] && mv "$LOG_FILE.2" "$LOG_FILE.3"
[ -f "$LOG_FILE.1" ] && mv "$LOG_FILE.1" "$LOG_FILE.2"
[ -f "$LOG_FILE" ] && mv "$LOG_FILE" "$LOG_FILE.1"

# supervisor loop: watch the daemon and auto-restart it once after an unexpected death
{
    RESTARTED=0
    while :; do
        if ! kill -0 "$DAEMON_PID" 2>/dev/null; then
            # daemon is gone
            if [ "$RESTARTED" -eq 0 ] && [ -d "$MODDIR" ] && [ -f "$MODDIR/daemon" ]; then
                echo "[$(date '+%Y-%m-%d %H:%M:%S')] daemon pid=$DAEMON_PID exited, auto-restarting" >> "$LOG_FILE"
                DAEMON_PID=$(start_daemon)
                RESTARTED=1
            else
                echo "[$(date '+%Y-%m-%d %H:%M:%S')] daemon pid=$DAEMON_PID exited (restart limit reached)" >> "$LOG_FILE"
                break
            fi
        fi
        sleep 5
    done
} &
