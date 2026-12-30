# Hacking Desde Cero (Parte 6): Ataco Mi Servidor De 4 Formas Y 2 No Se Detectan

Las cuatro reglas de Suricata del vídeo y el laboratorio para repetir los ataques en tu propio equipo. El hospital es inventado, y el atacante y el servidor están en una red aislada que solo existe mientras dura la prueba.

| Archivo | Qué es |
| --- | --- |
| `hospital.rules` | Las cuatro reglas: muchos puertos en poco tiempo, la sonda de Nmap, la inyección SQL y la carpeta `.git` |
| `extra.rules` | Dos reglas más para comparar: contar durante un minuto y bajar el límite a tres |
| `lab.sh` | Crea los dos equipos, lanza los ataques y guarda lo que ha visto cada uno |

## Montar el laboratorio

En Linux (probado con Suricata 7.0.3 en Ubuntu 24.04):

```bash
sudo apt install suricata nmap nginx tcpdump openssl python3 curl ethtool

# Comprobar que las reglas están bien escritas
sudo suricata -T -S hospital.rules -l /tmp

# Lanzar los ataques: tarda unos 13 minutos, casi todo en los escaneos lentos
sudo sh lab.sh salida
```

En `salida/` quedan `fast.log`, con las alertas; `access.log`, con lo que ha apuntado el servidor web; `pasos.txt`, con la hora de cada ataque, y `red.pcap`, con todos los paquetes.

## El reto

Intenta que Suricata no se entere, y después arréglalo:

1. ¿Cuánto hay que esperar entre puerta y puerta para que no salte ninguna de las dos reglas de escaneo?
2. La regla de `.git` mira si la dirección empieza por `/.git/`. ¿Qué pasa si la carpeta está en `/web/.git/`?
3. La búsqueda `reunion selectividad` dispara la regla de la inyección SQL. ¿Cómo la cambiarías para que no se equivoque?

Hazlo siempre en tu propio equipo.
