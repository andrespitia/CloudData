#!/usr/bin/env bash
# Uso de recursos en Azure durante la prueba de carga.

set -euo pipefail
export MSYS_NO_PATHCONV=1   # Git Bash: no convertir /subscriptions/... en rutas de Windows

MINUTOS="${1:-30}"
GRUPO="rg-clouddata-dev"
VM="vm-clouddata-dev"
INICIO=$(date -u -d "-${MINUTOS} minutes" +%Y-%m-%dT%H:%M:%SZ)

VM_ID=$(az vm show -g "$GRUPO" -n "$VM" --query id -o tsv)
PG_ID=$(az postgres flexible-server list -g "$GRUPO" --query "[0].id" -o tsv)

echo "== CPU de la VM (%), media y maximo por minuto"
az monitor metrics list --resource "$VM_ID" --metric "Percentage CPU" \
  --interval PT1M --aggregation Average Maximum --start-time "$INICIO" \
  --query "value[0].timeseries[0].data[].{hora:timeStamp, media:average, maximo:maximum}" -o table

echo
echo "== Memoria disponible en la VM (bytes), minimo por minuto"
az monitor metrics list --resource "$VM_ID" --metric "Available Memory Bytes" \
  --interval PT1M --aggregation Minimum --start-time "$INICIO" \
  --query "value[0].timeseries[0].data[].{hora:timeStamp, libres:minimum}" -o table

echo
for METRICA in cpu_percent active_connections; do
  echo "== PostgreSQL: $METRICA, maximo por minuto"
  az monitor metrics list --resource "$PG_ID" --metric "$METRICA" \
    --interval PT1M --aggregation Maximum --start-time "$INICIO" \
    --query "value[0].timeseries[0].data[].{hora:timeStamp, maximo:maximum}" -o table
  echo
done

echo "== Contenedores ahora mismo (docker stats)"
az vm run-command invoke -g "$GRUPO" -n "$VM" --command-id RunShellScript \
  --scripts "docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}'" \
  --query "value[0].message" -o tsv