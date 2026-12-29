// Prueba de carga de CloudData con k6
//


import http from 'k6/http';
import { check, sleep } from 'k6';
import { Counter, Rate } from 'k6/metrics';
import { textSummary } from 'https://jslib.k6.io/k6-summary/0.1.0/index.js';

const BASE_URL = (__ENV.BASE_URL || 'http://localhost:8001').replace(/\/$/, '');
const PERFIL = __ENV.PERFIL || 'carga';

const PERFILES = {
  humo: [
    { duration: '5s', target: 1 },   // subida rapida
    { duration: '25s', target: 1 },  // 1 usuario haciendo peticiones
  ],
  carga: [
    { duration: '1m', target: 20 },  // subida
    { duration: '3m', target: 20 },  // meseta: trafico normal
    { duration: '1m', target: 0 },   // bajada
  ],
  estres: [
    { duration: '1m', target: 50 },
    { duration: '1m', target: 100 },
    { duration: '2m', target: 200 },  // por encima de lo esperado
    { duration: '2m', target: 200 },
    { duration: '1m', target: 0 },
  ],
};

if (!PERFILES[PERFIL]) {
  throw new Error(`PERFIL desconocido: ${PERFIL}. Usa humo, carga o estres.`);
}

// Metricas propias: los 5xx son errores del servidor (los 4xx serian errores del cliente)
const errores5xx = new Counter('errores_5xx');
const tasa5xx = new Rate('tasa_5xx');

export const options = {
  scenarios: {
    lectores_kpi: {
      executor: 'ramping-vus',
      startVUs: 0,
      stages: PERFILES[PERFIL],
      gracefulRampDown: '10s',
    },
  },
  // Objetivos de servicio. En "estres" se esperan fallos: los umbrales informan, no cortan.
  thresholds: {
    http_req_failed: [{ threshold: 'rate<0.01', abortOnFail: false }],
    http_req_duration: ['p(95)<500', 'p(99)<1000'],
    tasa_5xx: ['rate<0.01'],
    checks: ['rate>0.99'],
  },
  summaryTrendStats: ['avg', 'min', 'med', 'p(90)', 'p(95)', 'p(99)', 'max'],
};

// Mezcla de peticiones que imita a Power BI / usuarios consultando KPI
const PETICIONES = [
  { peso: 40, nombre: 'kpi_ventas', ruta: '/kpi/ventas' },
  { peso: 20, nombre: 'ventas_por_tienda', ruta: '/kpi/ventas-por-tienda' },
  { peso: 20, nombre: 'top_productos', ruta: '/kpi/top-productos?limite=5' },
  { peso: 15, nombre: 'ventas_por_dia', ruta: '/kpi/ventas-por-dia' },
  { peso: 5, nombre: 'health', ruta: '/health' },
];
const TOTAL_PESO = PETICIONES.reduce((suma, p) => suma + p.peso, 0);

function elegirPeticion() {
  let azar = Math.random() * TOTAL_PESO;
  for (const peticion of PETICIONES) {
    azar -= peticion.peso;
    if (azar < 0) return peticion;
  }
  return PETICIONES[0];
}

export function setup() {
  const respuesta = http.get(`${BASE_URL}/health`);
  if (respuesta.status !== 200) {
    throw new Error(`El servicio no esta sano antes de empezar (HTTP ${respuesta.status}): ${BASE_URL}/health`);
  }
  console.log(`Perfil "${PERFIL}" contra ${BASE_URL}`);
}

export default function () {
  const peticion = elegirPeticion();
  const respuesta = http.get(`${BASE_URL}${peticion.ruta}`, {
    tags: { endpoint: peticion.nombre },
    timeout: '10s',
  });

  const esError5xx = respuesta.status >= 500 || respuesta.status === 0;
  errores5xx.add(esError5xx ? 1 : 0, { endpoint: peticion.nombre });
  tasa5xx.add(esError5xx, { endpoint: peticion.nombre });

  check(respuesta, {
    'estado 200': (r) => r.status === 200,
    'responde JSON': (r) => (r.headers['Content-Type'] || '').includes('application/json'),
  });

  // Tiempo de "pensar" de un usuario real entre consultas
  sleep(0.5 + Math.random());
}

function valor(datos, metrica, campo) {
  const m = datos.metrics[metrica];
  return m && m.values && m.values[campo] !== undefined ? m.values[campo] : 0;
}

export function handleSummary(datos) {
  const fecha = new Date().toISOString().replace(/[:.]/g, '-').slice(0, 19);
  const resumen = {
    perfil: PERFIL,
    objetivo: BASE_URL,
    fecha: new Date().toISOString(),
    usuarios_virtuales_max: valor(datos, 'vus_max', 'max'),
    peticiones_totales: valor(datos, 'http_reqs', 'count'),
    rps: Number(valor(datos, 'http_reqs', 'rate').toFixed(2)),
    latencia_ms: {
      media: Number(valor(datos, 'http_req_duration', 'avg').toFixed(2)),
      p50: Number(valor(datos, 'http_req_duration', 'med').toFixed(2)),
      p95: Number(valor(datos, 'http_req_duration', 'p(95)').toFixed(2)),
      p99: Number(valor(datos, 'http_req_duration', 'p(99)').toFixed(2)),
      max: Number(valor(datos, 'http_req_duration', 'max').toFixed(2)),
    },
    errores_5xx: valor(datos, 'errores_5xx', 'count'),
    tasa_5xx_pct: Number((valor(datos, 'tasa_5xx', 'rate') * 100).toFixed(3)),
    peticiones_fallidas_pct: Number((valor(datos, 'http_req_failed', 'rate') * 100).toFixed(3)),
  };

  const tabla = [
    `| Perfil | VUs max | Peticiones | RPS | p95 (ms) | p99 (ms) | 5xx | Fallidas |`,
    `| --- | --- | --- | --- | --- | --- | --- | --- |`,
    `| ${resumen.perfil} | ${resumen.usuarios_virtuales_max} | ${resumen.peticiones_totales} | ${resumen.rps} | ` +
      `${resumen.latencia_ms.p95} | ${resumen.latencia_ms.p99} | ${resumen.errores_5xx} | ${resumen.peticiones_fallidas_pct} % |`,
  ].join('\n');

  return {
    stdout: textSummary(datos, { indent: ' ', enableColors: true }) + '\n\n' + tabla + '\n',
    [`carga/resultados/${PERFIL}-${fecha}.json`]: JSON.stringify(resumen, null, 2),
    [`carga/resultados/${PERFIL}-${fecha}.md`]: tabla + '\n',
  };
}