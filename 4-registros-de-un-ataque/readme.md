# Hacking Desde Cero (Parte 3): Cómo Saber Quién Ha Entrado En Tu Servidor

Registros del laboratorio con los que se reconstruye el ataque en el vídeo. El hospital es inventado: tanto el atacante como el servidor son contenedores de una red privada.

| Archivo | Qué es |
| --- | --- |
| `access.log` | Lo que apunta el servidor web (nginx): quién pide cada página y qué se le responde |
| `auth.log` | Los accesos al servidor: SSH, `sudo` y cuentas nuevas. Es la copia guardada en otro equipo, porque el atacante vacía el original |
| `regla.awk` | La regla que avisa cuando una dirección falla tres veces y a la siguiente entra |

## El reto

Intenta contestar solo con los dos registros:

1. ¿Desde qué dirección llega el ataque?
2. ¿Por dónde ha entrado?
3. ¿Dónde ha encontrado la contraseña?
4. ¿Qué ha dejado para poder volver?
5. ¿Qué ha borrado?

## Órdenes para empezar

```bash
# Cuántas peticiones ha hecho cada dirección
cut -d' ' -f1 access.log | sort | uniq -c

# Cuántas páginas que no existen ha pedido una de ellas
grep 10.20.0.66 access.log | grep -c '" 404 '

# Aplicar la regla de alerta
awk -f regla.awk auth.log
```
