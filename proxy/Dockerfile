FROM nginx:alpine
# openssl: para el certificado autofirmado de reserva (certificado.sh)
RUN apk add --no-cache openssl
# nginx.conf va como plantilla: al arrancar, la imagen cambia ${DOMINIO} y la deja en conf.d/default.conf
COPY nginx.conf /etc/nginx/templates/default.conf.template
COPY certificado.sh /docker-entrypoint.d/40-certificado.sh
RUN chmod +x /docker-entrypoint.d/40-certificado.sh
