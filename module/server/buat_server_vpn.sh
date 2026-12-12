#!/usr/bin/env bash
# Jalankan di VPS Ubuntu/Debian sebagai root:  bash buat_server_vpn.sh
# Membuat server WireGuard dan mencetak KODE untuk ditempel di module.
set -euo pipefail
IF=wgmod
PORT=${PORT:-51820}
DIR=${WG_DIR:-/etc/wireguard}
[ "${SKIP_ROOT:-}" = 1 ] || [ "$(id -u)" = 0 ] || { echo "Jalankan sebagai root (sudo bash $0)"; exit 1; }

if ! command -v wg >/dev/null || ! command -v iptables >/dev/null || ! command -v curl >/dev/null; then
  apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq wireguard iptables curl
fi

mkdir -p "$DIR"; umask 077
if [ ! -s "$DIR/$IF.code" ]; then
  trace=$(curl -4 -fsS --max-time 20 https://1.1.1.1/cdn-cgi/trace)
  ip=$(echo "$trace" | sed -n 's/^ip=//p')
  cc=$(echo "$trace" | sed -n 's/^loc=//p')
  wan=$(ip -4 route show default | awk '{print $5; exit}')
  [ -n "$ip" ] && [ -n "$cc" ] && [ -n "$wan" ] || { echo "Gagal membaca IP/negara server"; exit 1; }
  skey=$(wg genkey); ckey=$(wg genkey)
  cat > "$DIR/$IF.conf" <<EOF
[Interface]
Address = 10.66.0.1/24
ListenPort = $PORT
PrivateKey = $skey
PostUp = iptables -I INPUT -p udp --dport $PORT -j ACCEPT; iptables -I FORWARD -i %i -j ACCEPT; iptables -I FORWARD -o %i -j ACCEPT; iptables -t nat -A POSTROUTING -s 10.66.0.0/24 -o $wan -j MASQUERADE
PostDown = iptables -D INPUT -p udp --dport $PORT -j ACCEPT; iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -j ACCEPT; iptables -t nat -D POSTROUTING -s 10.66.0.0/24 -o $wan -j MASQUERADE

[Peer]
PublicKey = $(echo "$ckey" | wg pubkey)
AllowedIPs = 10.66.0.2/32
EOF
  client=$(printf '[Interface]\nPrivateKey = %s\nAddress = 10.66.0.2/32\n[Peer]\nPublicKey = %s\nEndpoint = %s:%s\n' \
    "$ckey" "$(echo "$skey" | wg pubkey)" "$ip" "$PORT")
  echo "$cc:$(echo "$client" | base64 | tr -d '\n')" > "$DIR/$IF.code"
fi

echo 'net.ipv4.ip_forward=1' > "${SYSCTL_FILE:-/etc/sysctl.d/99-wgmod.conf}"
sysctl -q -w net.ipv4.ip_forward=1
systemctl enable -q wg-quick@$IF
systemctl restart wg-quick@$IF

echo
echo "SERVER SIAP. Buka UDP $PORT juga di firewall panel VPS-mu."
echo "Tempel kode ini di module (rahasia, jangan dibagikan):"
echo
cat "$DIR/$IF.code"
