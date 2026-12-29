# Avisa si una dirección falla tres veces seguidas y a la siguiente entra:  awk -f regla.awk auth.log
match($0, /from [0-9.]+ port/) { ip = substr($0, RSTART + 5, RLENGTH - 10) }
/Failed password/   { fallos[ip]++ }
/Accepted password/ { if (fallos[ip] >= 3) print $1, "ALERTA", ip, "entra tras", fallos[ip], "fallos"; delete fallos[ip] }
