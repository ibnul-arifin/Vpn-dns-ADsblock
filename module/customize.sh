[ "$API" -ge 28 ] || abort "! Butuh Android 9 atau lebih tinggi pler"
D=/data/adb/dns_vpn
mkdir -p $D
cp -f $MODPATH/hosts.default $D/hosts.list
[ -f $D/adblock ] || echo on > $D/adblock
touch $D/whitelist.txt $D/blacklist.txt
# izin folder webroot sengaja tidak diubah: diatur otomatis oleh KernelSU/APatch
for f in dnsctl vpnc action.sh post-fs-data.sh service.sh uninstall.sh; do set_perm $MODPATH/$f 0 0 0755; done
sh $MODPATH/dnsctl build
rm -f $D/auto $D/tries $D/done_*
touch $D/auto
ui_print "- Selesai. Reboot, lalu buka WebUI atau tombol Action ya mbut."
