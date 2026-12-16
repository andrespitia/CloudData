#!/usr/bin/env bash
#Despliegue con reemplazo inmutable de contenedores, uno a uno.
#Lo ejecuta el CD dentro de la VM mediante Azure Run Command.
#Uso: desplegar.sh <etiqueta-de-imagen>   (ej. sha-abc1234)
set -euo pipefail

NUEVO_TAG="$1"
cd /opt/clouddata
ANTERIOR_TAG=$(grep '^IMAGEN_TAG=' .env | cut -d= -f2)
echo "Version actual: $ANTERIOR_TAG -> nueva: $NUEVO_TAG"

esperar_healthy() {
  for _ in $(seq 1 40); do
    estado=$(docker inspect -f '{{.State.Health.Status}}' "clouddata-$1-1" 2>/dev/null || echo "sin-estado")
    [ "$estado" = "healthy" ] && return 0
    sleep 3
  done
  return 1
}

volver_atras() {
  echo "ERROR: $1 no quedo healthy. Volviendo a $ANTERIOR_TAG"
  docker compose logs --tail 30 "$1" || true
  sed -i "s/^IMAGEN_TAG=.*/IMAGEN_TAG=${ANTERIOR_TAG}/" .env
  docker compose up -d
  echo "DESPLIEGUE_FALLIDO"
  exit 1
}

#1. Descargar las imagenes nuevas ANTES de tocar nada (si falla, la app sigue igual)
sed -i "s/^IMAGEN_TAG=.*/IMAGEN_TAG=${NUEVO_TAG}/" .env
docker compose pull || volver_atras "pull"

#2. Reemplazar los contenedores uno a uno, comprobando la salud de cada uno
for servicio in carga-limpieza reportes; do
  docker compose up -d --no-deps "$servicio"
  esperar_healthy "$servicio" || volver_atras "$servicio"
  echo "$servicio -> $NUEVO_TAG (healthy)"
done

#3. Limpiar imagenes viejas y comprobar la API
docker image prune -f > /dev/null
curl -fsS http://localhost:8001/kpi/ventas
echo
echo "DESPLIEGUE_OK $NUEVO_TAG"
