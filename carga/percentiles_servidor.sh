#!/usr/bin/env bash
# Percentiles de duracion_ms medidos POR EL SERVIDOR (logs JSON de reportes).
# Uso: az vm run-command invoke -g rg-clouddata-dev -n vm-clouddata-dev --command-id RunShellScript --scripts "$(cat carga/percentiles_servidor.sh)" --query "value[0].message" -o tsv
docker logs --since 60m clouddata-reportes-1 2>&1 \
  | grep '"mensaje": "peticion"' \
  | sed -E 's/.*"estado": ([0-9]+), "duracion_ms": ([0-9.]+).*/\1 \2/' \
  | sort -k2 -n \
  | awk '{ n++; t[n] = $2; if ($1 >= 500) e++ }
         END { if (n == 0) { print "sin peticiones"; exit }
               printf "peticiones=%d  errores_5xx=%d\n", n, e
               printf "p50=%.1f ms  p95=%.1f ms  p99=%.1f ms  max=%.1f ms\n",
                      t[int(n*0.50)+1], t[int(n*0.95)], t[int(n*0.99)], t[n] }'
