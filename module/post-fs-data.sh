#!/system/bin/sh
D=/data/adb/dns_vpn
[ -f $D/hosts ] || exit 0
chcon u:object_r:system_file:s0 $D/hosts 2>/dev/null
mount -o bind $D/hosts /system/etc/hosts
