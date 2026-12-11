#!/usr/bin/env bash
# =====================================================================
# Despliegue en Kubernetes + Istio (producción simulada, EFT)
#
# Lo ejecuta el job "K8s · Producción simulada" del pipeline, sobre un
# clúster kind ya creado (k8s/kind-cluster.yaml). Pasos:
#   1. metrics-server (lo necesita el autoescalado HPA)
#   2. Istio (istiod + ingress gateway) y Prometheus (métricas de la malla)
#   3. Carga en el clúster la imagen que el pipeline construyó y escaneó
#   4. Namespace, Secret de la base de datos (contraseña aleatoria) y esquema
#   5. Despliega PostgreSQL, la app (Deployment, Service, HPA, PDB) e Istio
#   6. Pruebas de aceptación (scripts/smoke-test.sh) a través del gateway de Istio
#   7. Métricas de Istio: balanceo entre réplicas, códigos HTTP, latencia, mTLS
#
# Si cualquier paso falla, el script termina con error y el pipeline NO
# continúa a producción.
#
# Variables: IMAGE_REF (imagen presente en Docker local), ISTIO_DIR (carpeta
# de la release de Istio), EXPECTED_COMMIT (opcional), CLUSTER (def. pokemon).
# Uso local: ver la sección "Kubernetes + Istio" del README.
# =====================================================================
set -Eeuo pipefail

IMAGE_REF="${IMAGE_REF:?Define IMAGE_REF (imagen a desplegar)}"
ISTIO_DIR="${ISTIO_DIR:?Define ISTIO_DIR (carpeta de la release de Istio)}"
EXPECTED_COMMIT="${EXPECTED_COMMIT:-}"
CLUSTER="${CLUSTER:-pokemon}"
GW_PORT="${GW_PORT:-8081}"
PROM_PORT="${PROM_PORT:-9090}"
NS=pokemon
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"
METRICS_SERVER_URL="https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.7.2/components.yaml"

paso() { echo; echo "==> $*"; }
PIDS=()
limpiar() { for p in "${PIDS[@]}"; do kill "$p" 2> /dev/null || true; done; }
diagnostico() {
  echo "::group::Diagnóstico del clúster (falló el despliegue)"
  kubectl -n "$NS" get pods -o wide || true
  kubectl -n "$NS" describe pods || true
  kubectl -n "$NS" logs -l app=pokemon-app -c pokemon-app --tail=80 || true
  kubectl -n "$NS" get events --sort-by=.lastTimestamp | tail -30 || true
  echo "::endgroup::"
}
trap limpiar EXIT
trap diagnostico ERR

esperar_http() {  # url intentos
  for _ in $(seq 1 "$2"); do
    curl -fs -o /dev/null "$1" && return 0
    sleep 2
  done
  echo "No responde: $1" >&2
  return 1
}

# ---------------------------------------------------------------------
paso "1. metrics-server (métricas de CPU/memoria para el autoescalado)"
kubectl apply -f "$METRICS_SERVER_URL"
# En kind los kubelets usan certificados autofirmados
kubectl -n kube-system patch deployment metrics-server --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]'

# ---------------------------------------------------------------------
paso "2. Istio (malla de servicios) y Prometheus"
"$ISTIO_DIR/bin/istioctl" install -y \
  --set profile=default \
  --set values.gateways.istio-ingressgateway.type=ClusterIP
kubectl apply -f "$ISTIO_DIR/samples/addons/prometheus.yaml"

# ---------------------------------------------------------------------
paso "3. Imagen ${IMAGE_REF}"
docker tag "$IMAGE_REF" pokemon-service:k8s
kind load docker-image pokemon-service:k8s --name "$CLUSTER"

# ---------------------------------------------------------------------
paso "4. Namespace, credenciales y esquema de la base de datos"
kubectl apply -f k8s/namespace.yaml
# Contraseña aleatoria por despliegue: nunca se guarda en el repositorio
kubectl -n "$NS" create secret generic pokemon-db \
  --from-literal=username=pokemon \
  --from-literal=password="$(openssl rand -hex 16)" \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "$NS" create configmap pokemon-schema \
  --from-file=01-schema.sql=schema.sql \
  --dry-run=client -o yaml | kubectl apply -f -

# ---------------------------------------------------------------------
paso "5. Despliegue: PostgreSQL, aplicación e Istio"
kubectl apply -f k8s/postgres.yaml -f k8s/app.yaml -f k8s/istio.yaml
kubectl -n "$NS" rollout status deploy/postgres --timeout=180s
kubectl -n "$NS" rollout status deploy/pokemon-app --timeout=420s
kubectl -n "$NS" get deploy,pods,svc,hpa -o wide
"$ISTIO_DIR/bin/istioctl" analyze -n "$NS"

# ---------------------------------------------------------------------
paso "6. Pruebas de aceptación a través del gateway de Istio"
kubectl -n istio-system port-forward svc/istio-ingressgateway "${GW_PORT}:80" > /tmp/pf-gateway.log 2>&1 &
PIDS+=("$!")
esperar_http "http://localhost:${GW_PORT}/actuator/health" 30
BASE_URL="http://localhost:${GW_PORT}" EXPECTED_COMMIT="$EXPECTED_COMMIT" EXPECTED_REPLICAS=0 \
  bash scripts/smoke-test.sh

# ---------------------------------------------------------------------
paso "7. Métricas de Istio (Prometheus)"
# Tráfico de prueba para que las métricas muestren el balanceo entre réplicas
for _ in $(seq 1 60); do curl -s -o /dev/null "http://localhost:${GW_PORT}/api/pokemons"; done
kubectl -n istio-system rollout status deploy/prometheus --timeout=180s
kubectl -n istio-system port-forward svc/prometheus "${PROM_PORT}:9090" > /tmp/pf-prometheus.log 2>&1 &
PIDS+=("$!")
esperar_http "http://localhost:${PROM_PORT}/-/ready" 30

consulta() {  # PromQL -> JSON
  curl -sG "http://localhost:${PROM_PORT}/api/v1/query" --data-urlencode "query=$1"
}
SEL='reporter="destination",destination_workload="pokemon-app",destination_workload_namespace="pokemon"'

# Prometheus recolecta cada 15 s: se espera hasta ver tráfico en al menos 2 réplicas
REPLICAS=0
for _ in $(seq 1 12); do
  REPLICAS=$(consulta "count(sum by (pod) (istio_requests_total{${SEL}}))" | jq -r '.data.result[0].value[1] // "0"')
  [ "$REPLICAS" -ge 2 ] && break
  sleep 10
done
TOTAL=$(consulta "sum(istio_requests_total{${SEL}})" | jq -r '.data.result[0].value[1] // "0"')
POR_POD=$(consulta "sum by (pod) (istio_requests_total{${SEL}})" | jq -r '.data.result[] | "| \(.metric.pod) | \(.value[1]) |"')
POR_CODIGO=$(consulta "sum by (response_code) (istio_requests_total{${SEL}})" | jq -r '.data.result[] | "\(.metric.response_code): \(.value[1])"' | paste -sd ',' - | sed 's/,/, /g')
P90=$(consulta "histogram_quantile(0.90, sum by (le) (rate(istio_request_duration_milliseconds_bucket{${SEL}}[5m])))" | jq -r '.data.result[0].value[1] // "n/a"' | awk '/^[0-9.]+$/ { printf "%.1f", $1; next } { print }')
MTLS=$(consulta "sum by (connection_security_policy) (istio_requests_total{${SEL}})" | jq -r '.data.result[] | "\(.metric.connection_security_policy): \(.value[1])"' | paste -sd ',' - | sed 's/,/, /g')

echo "Peticiones: ${TOTAL} | réplicas con tráfico: ${REPLICAS} | códigos: ${POR_CODIGO} | p90: ${P90} ms | seguridad: ${MTLS}"

# HPA: espera a que metrics-server entregue el uso de CPU
for _ in $(seq 1 12); do
  kubectl -n "$NS" get hpa pokemon-app -o jsonpath='{.status.currentMetrics[0].resource.current.averageUtilization}' 2> /dev/null | grep -q '[0-9]' && break
  sleep 10
done
HPA=$(kubectl -n "$NS" get hpa pokemon-app --no-headers 2> /dev/null || echo "sin datos")
PODS=$(kubectl -n "$NS" get pods -l app=pokemon-app -o custom-columns='POD:.metadata.name,NODO:.spec.nodeName,LISTOS:.status.containerStatuses[*].ready' --no-headers | awk '{print "| "$1" | "$2" | "$3" |"}')

{
  echo "## Kubernetes + Istio (producción simulada)"
  echo
  echo "| Campo | Valor |"
  echo "|---|---|"
  echo "| Imagen desplegada | \`${IMAGE_REF}\` |"
  echo "| Clúster | kind \`${CLUSTER}\` (1 control-plane + 2 workers) |"
  echo "| Pruebas de aceptación | ✅ aprobadas (CRUD completo vía Istio Gateway) |"
  echo "| Autoescalado (HPA) | \`${HPA}\` |"
  echo
  echo "### Réplicas (Deployment pokemon-app)"
  echo "| Pod | Nodo | Contenedores listos (app, sidecar) |"
  echo "|---|---|---|"
  echo "$PODS"
  echo
  echo "### Métricas de Istio (Prometheus)"
  echo "| Métrica | Valor |"
  echo "|---|---|"
  echo "| Peticiones recibidas | ${TOTAL} |"
  echo "| Réplicas que recibieron tráfico (balanceo) | ${REPLICAS} |"
  echo "| Respuestas por código HTTP | ${POR_CODIGO} |"
  echo "| Latencia p90 | ${P90} ms |"
  echo "| Cifrado entre servicios | ${MTLS} |"
  echo
  echo "| Pod | Peticiones |"
  echo "|---|---|"
  echo "$POR_POD"
} >> "$SUMMARY"

if [ "$REPLICAS" -lt 2 ]; then
  echo "::error::Istio no registró tráfico en al menos 2 réplicas (balanceo de carga)"
  exit 1
fi
echo "Despliegue en Kubernetes + Istio verificado."
