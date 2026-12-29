#!/usr/bin/env bash
# Ultimas lineas de log JSON de un servicio, leidas dentro de la VM con Azure Run Command.

set -euo pipefail
SERVICIO="${1:-reportes}"
LINEAS="${2:-20}"
az vm run-command invoke -g rg-clouddata-dev -n vm-clouddata-dev --command-id RunShellScript \
  --scripts "docker logs --tail $LINEAS clouddata-$SERVICIO-1 2>&1" \
  --query "value[0].message" -o tsv