#!/system/bin/sh
# Menu tombol volume: VOL+ = pindah, VOL- = pilih
MODDIR=${0%/*}
CTL="sh $MODDIR/dnsctl"
menu=/data/local/tmp/dnsvpn_menu
{
  echo "x|Keluar"
  while IFS='|' read -r k h n; do echo "dns $k|DNS: $n"; done < $MODDIR/dns.list
  echo "auto|DNS: otomatis"
  echo "restore|DNS: kembalikan seperti awal"
  echo "adblock on|Anti iklan: NYALA"
  echo "adblock off|Anti iklan: MATI"
  echo "update|Perbarui daftar iklan"
  echo "vpn start auto|VPN: sambungkan otomatis"
  echo "vpn on custom|VPN: sambungkan (config sendiri)"
  echo "vpn off|VPN: putuskan"
  echo "vpn import|VPN: impor .conf dari Download"
} > $menu

key() {
  while :; do
    e=$(timeout 30 getevent -qlc 1 2>/dev/null) || return 1
    case "$e" in
      *KEY_VOLUMEUP*DOWN*) echo up; return ;;
      *KEY_VOLUMEDOWN*DOWN*) echo down; return ;;
    esac
  done
}

# diam 3 detik = nyalakan/matikan VPN di belakang layar
echo "Diam = VPN nyala/mati"
echo "VOL+ = buka tampilan, VOL- = menu teks"
pilih=vpn
akhir=$(( $(date +%s) + 3 ))
while [ $(date +%s) -lt $akhir ]; do
  e=$(timeout 1 getevent -qlc 1 2>/dev/null)
  case "$e" in
    *KEY_VOLUMEUP*DOWN*) pilih=web; break ;;
    *KEY_VOLUMEDOWN*DOWN*) pilih=menu; break ;;
  esac
done
if [ $pilih = vpn ]; then
  sh $MODDIR/vpnc toggle; rm -f $menu; exit 0
fi
APP=io.github.a13e300.ksuwebui
if [ $pilih = web ]; then
  if [ -e /data/adb/ksud ] || [ -e /data/adb/apd ]; then
    echo "Buka lewat tombol WebUI di kartu module."; rm -f $menu; exit 0
  fi
  pm path $APP >/dev/null 2>&1 || $CTL install webui
  if am start -n $APP/.WebUIActivity -e id dns_vpn_adblock >/dev/null 2>&1; then
    rm -f $menu; exit 0
  fi
  echo "Tampilan tidak bisa dibuka, memakai menu teks."
fi
sleep 1

$CTL status
echo
echo "VOL+ = pilihan berikutnya, VOL- = jalankan"
total=$(wc -l < $menu); i=1
while :; do
  line=$(sed -n "${i}p" $menu)
  echo "> ${line#*|}"
  k=$(key) || { echo "Waktu habis"; break; }
  if [ "$k" = up ]; then i=$((i % total + 1)); continue; fi
  cmd=${line%%|*}
  [ "$cmd" = x ] || $CTL $cmd
  break
done
rm -f $menu
