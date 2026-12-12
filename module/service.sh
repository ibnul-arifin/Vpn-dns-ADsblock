#!/system/bin/sh
MODDIR=${0%/*}
D=/data/adb/dns_vpn
rmdir $D/lock 2>/dev/null
rm -rf $D/vpn/lock; rm -f $D/vpn/cancel
rm -f $D/vpn/pid
until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 5; done

# pasang ulang perisai bila tertimpa module lain atau gagal saat boot
if [ -f $D/hosts ] && ! cmp -s $D/hosts /system/etc/hosts; then
  chcon u:object_r:system_file:s0 $D/hosts 2>/dev/null
  mount -o bind $D/hosts /system/etc/hosts
fi

# sambungkan lagi VPN yang aktif sebelum reboot
if [ -f $D/vpn/auto ]; then
  ( i=0
    until /system/bin/ping -c 1 -W 3 1.1.1.1 >/dev/null 2>&1; do i=$((i + 1)); [ $i -ge 60 ] && exit; sleep 10; done
    sh $MODDIR/vpnc on "$(cat $D/vpn/auto)" > $D/vpn/vpn.log 2>&1 ) &
fi

# pemasangan otomatis; dicoba lagi di boot berikutnya bila gagal (maksimal 5 kali)
[ -f $D/auto ] || exit 0
n=$(cat $D/tries 2>/dev/null); n=${n:-0}
i=0
until /system/bin/ping -c 1 -W 3 f-droid.org 2>/dev/null | grep -q '^PING'; do
  i=$((i + 1)); [ $i -ge 60 ] && exit 0
  sleep 10
done
sleep 20
echo $((n + 1)) > $D/tries
if sh $MODDIR/dnsctl install auto > $D/install.log 2>&1 || [ $n -ge 4 ]; then
  rm -f $D/auto
fi
