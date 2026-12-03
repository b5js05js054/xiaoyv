MANAGER_PACKAGE_NAME="@MANAGER_PACKAGE_NAME@"
INJECTED_PACKAGE_NAME="@INJECTED_PACKAGE_NAME@"
MODDIR="${0%/*}"
ADB_DIR="/data/adb/xiaoyv"

ui_print "*********************************************************"
ui_print "                xiaoyv diagnostic card"
ui_print "*********************************************************"

# daemon status
if pgrep -f xiaoyvd >/dev/null 2>&1; then
    ui_print "  daemon    : RUNNING (pid $(pgrep -f xiaoyvd))"
else
    ui_print "  daemon    : STOPPED"
fi

# binder service
if service list 2>/dev/null | grep -q serial_xiaoyv; then
    ui_print "  service   : serial_xiaoyv REGISTERED"
else
    ui_print "  service   : serial_xiaoyv MISSING"
fi

# module files
[ -f "$MODDIR/zygisk/arm64-v8a.so" ] || [ -f "$MODDIR/zygisk/armeabi-v7a.so" ] \
    && ui_print "  zygisk    : $(ls "$MODDIR/zygisk/"*.so 2>/dev/null | wc -l) lib(s) present"
[ -f "$MODDIR/framework/core.dex" ] \
    && ui_print "  framework : core.dex $(du -k "$MODDIR/framework/core.dex" | cut -f1) KB"

# module count
MOD_COUNT=$(ls -1 "$ADB_DIR/modules" 2>/dev/null | grep -cv '^disabled$')
ui_print "  modules   : ${MOD_COUNT:-0} configured"

# selinux
SE=$(getenforce 2>/dev/null || echo "unknown")
ui_print "  SELinux   : ${SE^^}"

# last injections
LAST=$(find "$ADB_DIR" -name 'last_injected*' -o -name 'injection.log' 2>/dev/null | head -1)
if [ -n "$LAST" ] && [ -f "$LAST" ]; then
    ui_print "  last inject: $(tail -1 "$LAST" 2>/dev/null | head -c 60)"
fi

# cli
if [ -x "$MODDIR/cli" ]; then
    ui_print "  cli       : available — $MODDIR/cli"
fi

ui_print "*********************************************************"
ui_print "  Opening manager..."
ui_print "*********************************************************"

am start -c "${MANAGER_PACKAGE_NAME}.LAUNCH_MANAGER" "${INJECTED_PACKAGE_NAME}/.BugreportWarningActivity" 2>&1 || true
