#!/system/bin/sh
D=/data/adb/dns_vpn
# settings baru bisa dipakai setelah boot selesai
sh ${0%/*}/vpnc off >/dev/null 2>&1
(
  until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 5; done
  if [ -f $D/orig ]; then
    IFS='|' read -r m h < $D/orig
    [ "$h" != null ] && [ -n "$h" ] && settings put global private_dns_specifier "$h"
    if [ "$m" = null ] || [ -z "$m" ]; then settings delete global private_dns_mode
    else settings put global private_dns_mode "$m"; fi
  fi
  rm -rf $D
) >/dev/null 2>&1 &
