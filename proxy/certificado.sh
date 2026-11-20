#!/bin/sh
# Se ejecuta al arrancar el contenedor del proxy, antes que nginx (/docker-entrypoint.d).
# Deja en /etc/nginx/tls el certificado que usa nginx.conf:
#   - el de Let's Encrypt, si ya está en /etc/letsencrypt/live/$DOMINIO (carpeta del servidor, solo lectura);
#   - si no, uno autofirmado, para que nginx arranque igualmente (el navegador avisará hasta tener el bueno).
# Tras crear o renovar el certificado: docker restart pi-proxy-1
set -e
origen="/etc/letsencrypt/live/$DOMINIO"
destino=/etc/nginx/tls
mkdir -p "$destino"
rm -f "$destino/fullchain.pem" "$destino/privkey.pem"
if [ -s "$origen/fullchain.pem" ] && [ -s "$origen/privkey.pem" ]; then
  ln -s "$origen/fullchain.pem" "$destino/fullchain.pem"
  ln -s "$origen/privkey.pem" "$destino/privkey.pem"
  echo "certificado.sh: certificado de Let's Encrypt para $DOMINIO"
else
  openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj "/CN=$DOMINIO" \
    -keyout "$destino/privkey.pem" -out "$destino/fullchain.pem" 2>/dev/null
  echo "certificado.sh: no hay certificado en $origen; se usa uno AUTOFIRMADO"
fi
