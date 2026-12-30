#!/bin/sh
# lab.sh <salida>: red aislada (atacante 10.20.0.66, servidor 10.20.0.20) con nginx y Suricata vigilando la tarjeta del servidor.
# Necesita root, suricata, nmap, nginx, tcpdump, openssl y python3. Todo ocurre dentro de dos espacios de red propios.
export no_proxy=10.20.0.20,hospital.example  # curl va directo al servidor aunque la máquina tenga proxy
set -e; A=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; S=$(cd "$1" && pwd); T=$(mktemp -d); chmod 755 "$T"
at() { ip netns exec atacante "$@"; }; sv() { ip netns exec servidor "$@"; }
fin() { kill $P 2>/dev/null || true; [ -f "$T/nginx.pid" ] && kill "$(cat "$T/nginx.pid")" 2>/dev/null; sleep 1; ip netns del atacante; ip netns del servidor; }
ip netns add atacante; ip netns add servidor; P=; trap fin EXIT
ip link add ata0 netns atacante type veth peer name srv0 netns servidor
at ip addr add 10.20.0.66/24 dev ata0; sv ip addr add 10.20.0.20/24 dev srv0
for n in atacante:ata0 servidor:srv0; do ip netns exec "${n%:*}" ip link set lo up; ip netns exec "${n%:*}" ip link set "${n#*:}" up; done
at ethtool -K ata0 tx off >/dev/null 2>&1 || true; sv ethtool -K srv0 tx off >/dev/null 2>&1 || true
mkdir -p "$T/web/.git"; printf '[remote "origin"]\n\turl = https://git.example/hospital/web.git\n' > "$T/web/.git/config"
for f in index citas buscar; do echo "<h1>$f</h1>" > "$T/web/$f.html"; done; echo 'h1{}' > "$T/web/estilo.css"; echo x > "$T/web/logo.svg"
openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj /CN=hospital.example -keyout "$T/k.pem" -out "$T/c.pem" 2>/dev/null
cat > "$T/nginx.conf" <<N
pid $T/nginx.pid; events {} http { access_log $S/access.log; error_log $T/error.log;
server { listen 80; listen 443 ssl; ssl_certificate $T/c.pem; ssl_certificate_key $T/k.pem; root $T/web; location = /buscar { try_files /buscar.html =404; } } }
N
sv nginx -c "$T/nginx.conf"
sv python3 -I -c 'import socket;s=socket.create_server(("",22));
while 1:s.accept()[0].close()' & P="$P $!"
sv tcpdump -i srv0 -nn -U -w "$S/red.pcap" 2>/dev/null & P="$P $!"
cat "$A/hospital.rules" "$A/extra.rules" > "$T/todas.rules"
sv suricata -c /etc/suricata/suricata.yaml -S "$T/todas.rules" -i srv0 -l "$S" --set default-rule-path="$T" -k none > "$S/suricata.txt" 2>&1 & P="$P $!"
i=0; until grep -q 'Engine started' "$S/suricata.txt" || [ $i -ge 60 ]; do sleep 1; i=$((i+1)); done
paso() { sleep 12; echo "== $(date -u +%T) $1" | tee -a "$S/pasos.txt"; }
PUERTOS=21,22,23,25,53,80,110,111,135,139,143,389,443,445,587,993,995,1433,1723,3306,3389,5432,5900,8080,8443
paso rapido; at nmap -F 10.20.0.20 | tee -a "$S/pasos.txt"
paso visita; for u in index.html estilo.css logo.svg citas.html; do at curl -s -o /dev/null http://10.20.0.20/$u; done
paso sql; at curl -s -o /dev/null -w '%{http_code}\n' 'http://10.20.0.20/buscar?q=1%20UNION%20SELECT%20clave' | tee -a "$S/pasos.txt"
paso urgencias; at curl -s -o /dev/null 'http://10.20.0.20/buscar?q=urgencias'
paso falso; at curl -s -o /dev/null -w '%{http_code}\n' 'http://10.20.0.20/buscar?q=reunion%20selectividad' | tee -a "$S/pasos.txt"
paso git; at curl -s http://10.20.0.20/.git/config | tee -a "$S/pasos.txt"
paso citas; at curl -s -o /dev/null http://10.20.0.20/citas.html
paso https; at curl -sk --resolve hospital.example:443:10.20.0.20 https://hospital.example/.git/config | tee -a "$S/pasos.txt"
sleep 60; paso lento1; at nmap --scan-delay 1s -p $PUERTOS 10.20.0.20 | tee -a "$S/pasos.txt"
sleep 60; paso lento15; at nmap --scan-delay 15s -p $PUERTOS 10.20.0.20 | tee -a "$S/pasos.txt"
paso fin
