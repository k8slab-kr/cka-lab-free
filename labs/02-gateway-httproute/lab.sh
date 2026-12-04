# TITLE=Gateway API로 경로별 트래픽 나누기
# DOMAIN=서비스·네트워킹
# TIME=10
# FREE=yes

NS=shop

setup() {
  need_env
  kubectl create ns "$NS" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
  cat <<'EOF' | kubectl apply -f - >/dev/null
apiVersion: apps/v1
kind: Deployment
metadata: {name: frontend, namespace: shop}
spec:
  replicas: 1
  selector: {matchLabels: {app: frontend}}
  template:
    metadata: {labels: {app: frontend}}
    spec:
      containers:
      - name: web
        image: hashicorp/http-echo:1.0
        args: ["-text=frontend", "-listen=:8080"]
        ports: [{containerPort: 8080}]
---
apiVersion: v1
kind: Service
metadata: {name: frontend, namespace: shop}
spec:
  selector: {app: frontend}
  ports: [{port: 80, targetPort: 8080}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: api, namespace: shop}
spec:
  replicas: 1
  selector: {matchLabels: {app: api}}
  template:
    metadata: {labels: {app: api}}
    spec:
      containers:
      - name: api
        image: hashicorp/http-echo:1.0
        args: ["-text=api", "-listen=:8080"]
        ports: [{containerPort: 8080}]
---
apiVersion: v1
kind: Service
metadata: {name: api, namespace: shop}
spec:
  selector: {app: api}
  ports: [{port: 8080, targetPort: 8080}]
EOF
  kubectl -n "$NS" rollout status deploy/frontend --timeout=120s >/dev/null
  kubectl -n "$NS" rollout status deploy/api --timeout=120s >/dev/null
}

gw_ip() {
  kubectl -n envoy-gateway-system get svc \
    -l gateway.envoyproxy.io/owning-gateway-name=shop-gw,gateway.envoyproxy.io/owning-gateway-namespace=shop \
    -o jsonpath='{.items[0].spec.clusterIP}' 2>/dev/null
}

hit() { # hit 경로 → 응답 본문
  local ip; ip="$(gw_ip)"; [ -n "$ip" ] || return 1
  curl -s -m 5 -H 'Host: shop.example.com' "http://$ip$1"
}

check() {
  ck_eq "Gateway shop-gw 가 GatewayClass eg 사용" "eg" kubectl -n "$NS" get gateway shop-gw -o jsonpath='{.spec.gatewayClassName}'
  ck_eq "Gateway 리스너가 HTTP 80" "HTTP80" kubectl -n "$NS" get gateway shop-gw -o jsonpath='{.spec.listeners[0].protocol}{.spec.listeners[0].port}'
  ck_eq "HTTPRoute shop-route 의 호스트 이름이 shop.example.com" "shop.example.com" kubectl -n "$NS" get httproute shop-route -o jsonpath='{.spec.hostnames[0]}'
  ck_grep "HTTPRoute 가 Gateway 에 연결됨(Accepted)" "True" kubectl -n "$NS" get httproute shop-route -o jsonpath='{.status.parents[0].conditions[?(@.type=="Accepted")].status}'
  ck "  /api 요청이 api 서비스로 감" wait_until 60 bash -c "$(declare -f gw_ip hit); [ \"\$(hit /api)\" = api ]"
  ck "  / 요청이 frontend 서비스로 감" wait_until 30 bash -c "$(declare -f gw_ip hit); [ \"\$(hit /)\" = frontend ]"
}

solve() {
  cat <<'EOF' | kubectl apply -f - >/dev/null
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: shop-gw, namespace: shop}
spec:
  gatewayClassName: eg
  listeners:
  - name: http
    protocol: HTTP
    port: 80
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: shop-route, namespace: shop}
spec:
  parentRefs: [{name: shop-gw}]
  hostnames: ["shop.example.com"]
  rules:
  - matches: [{path: {type: PathPrefix, value: /api}}]
    backendRefs: [{name: api, port: 8080}]
  - matches: [{path: {type: PathPrefix, value: /}}]
    backendRefs: [{name: frontend, port: 80}]
EOF
  sleep 20
}

cleanup() {
  del_ns "$NS"
}
