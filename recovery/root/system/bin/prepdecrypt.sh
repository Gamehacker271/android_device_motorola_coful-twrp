#!/system/bin/sh

LOG_TAG="prepdecrypt"
log_msg() {
    log -t "$LOG_TAG" "$1" 2>/dev/null || echo "$LOG_TAG: $1"
}

slot=$(getprop ro.boot.slot_suffix)
sys_blk="/dev/block/mapper/system${slot}"
vnd_blk="/dev/block/mapper/vendor${slot}"

# Wait up to 5 seconds for super logical block devices
i=0
while [ $i -lt 50 ]; do
    if [ -e "$sys_blk" ] && [ -e "$vnd_blk" ]; then
        break
    fi
    sleep 0.1
    i=$((i + 1))
done

[ ! -e "$sys_blk" ] && [ -e "/dev/block/bootdevice/by-name/system" ] && sys_blk="/dev/block/bootdevice/by-name/system"
[ ! -e "$vnd_blk" ] && [ -e "/dev/block/bootdevice/by-name/vendor" ] && vnd_blk="/dev/block/bootdevice/by-name/vendor"

mkdir -p /tmp/prep_sys /tmp/prep_vnd

if [ -e "$sys_blk" ]; then
    mount -t erofs -o ro "$sys_blk" /tmp/prep_sys 2>/dev/null || mount -t ext4 -o ro "$sys_blk" /tmp/prep_sys 2>/dev/null
    sys_prop=""
    if [ -f /tmp/prep_sys/system/build.prop ]; then
        sys_prop="/tmp/prep_sys/system/build.prop"
    elif [ -f /tmp/prep_sys/build.prop ]; then
        sys_prop="/tmp/prep_sys/build.prop"
    fi
    if [ -n "$sys_prop" ]; then
        osver=$(grep -m1 '^ro\.build\.version\.release=' "$sys_prop" | cut -d= -f2 | tr -d '\r')
        sdkver=$(grep -m1 '^ro\.build\.version\.sdk=' "$sys_prop" | cut -d= -f2 | tr -d '\r')
        patchlevel=$(grep -m1 '^ro\.build\.version\.security_patch=' "$sys_prop" | cut -d= -f2 | tr -d '\r')
        buildtags=$(grep -m1 '^ro\.build\.tags=' "$sys_prop" | cut -d= -f2 | tr -d '\r')
        [ -z "$buildtags" ] && buildtags=$(grep -m1 '^ro\.system\.build\.tags=' "$sys_prop" | cut -d= -f2 | tr -d '\r')
        [ -n "$osver" ] && /system/bin/resetprop ro.build.version.release "$osver"
        [ -n "$osver" ] && /system/bin/resetprop ro.build.version.release_or_codename "$osver"
        [ -n "$osver" ] && /system/bin/resetprop ro.bootimage.build.version.release "$osver"
        [ -n "$osver" ] && /system/bin/resetprop ro.system.build.version.release "$osver"
        [ -n "$sdkver" ] && /system/bin/resetprop ro.build.version.sdk "$sdkver"
        [ -n "$patchlevel" ] && /system/bin/resetprop ro.build.version.security_patch "$patchlevel"
        [ -n "$buildtags" ] && /system/bin/resetprop ro.build.tags "$buildtags"
        log_msg "Applied system props: release=${osver} sdk=${sdkver} patch=${patchlevel} tags=${buildtags}"
    fi
    umount /tmp/prep_sys 2>/dev/null
fi

# Start MobiCore only after ro.build.tags matches the installed ROM (release-keys vs test-keys)
setprop twrp.mobicore.ready 1

if [ -e "$vnd_blk" ]; then
    mount -t erofs -o ro "$vnd_blk" /tmp/prep_vnd 2>/dev/null || mount -t ext4 -o ro "$vnd_blk" /tmp/prep_vnd 2>/dev/null
    if [ -f /tmp/prep_vnd/build.prop ]; then
        vnd_patch=$(grep -m1 '^ro\.vendor\.build\.security_patch=' /tmp/prep_vnd/build.prop | cut -d= -f2 | tr -d '\r')
        [ -n "$vnd_patch" ] && /system/bin/resetprop ro.vendor.build.security_patch "$vnd_patch"
        log_msg "Applied vendor prop: vendor_patch=${vnd_patch}"
    fi
    umount /tmp/prep_vnd 2>/dev/null
fi

rmdir /tmp/prep_sys /tmp/prep_vnd 2>/dev/null
sleep 0.5
setprop crypto.ready 1
log_msg "Set crypto.ready=1"
exit 0
