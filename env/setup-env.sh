#!/usr/bin/env bash
# 실습용 부가 구성요소 설치: metrics-server, Gateway API CRD + Envoy Gateway(GatewayClass "eg")
# Killercoda 세션은 매번 새로 시작하므로 세션마다 처음 한 번 실행한다.
set -u
EG_VERSION="${EG_VERSION:-v1.6.0}"

echo "[1/2] metrics-server"
if kubectl top nodes >/dev/null 2>&1; then
  echo "  이미 동작 중"
else
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml >/dev/null
  if ! kubectl -n kube-system get deploy metrics-server -o jsonpath='{.spec.template.spec.containers[0].args}' | grep -q kubelet-insecure-tls; then
    kubectl -n kube-system patch deploy metrics-server --type=json \
      -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null
  fi
  kubectl -n kube-system rollout status deploy/metrics-server --timeout=240s >/dev/null && echo "  설치 완료(수치가 보이기까지 30초 정도 걸립니다)"
fi

echo "[2/2] Gateway API + Envoy Gateway"
if kubectl get gatewayclass eg >/dev/null 2>&1; then
  echo "  이미 동작 중"
else
  if ! helm -n envoy-gateway-system status eg >/dev/null 2>&1; then
    helm install eg oci://docker.io/envoyproxy/gateway-helm --version "$EG_VERSION" \
      -n envoy-gateway-system --create-namespace >/dev/null 2>&1
  fi
  kubectl -n envoy-gateway-system rollout status deploy/envoy-gateway --timeout=300s >/dev/null
  cat <<'EOF' | kubectl apply -f - >/dev/null
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: eg
spec:
  controllerName: gateway.envoyproxy.io/gatewayclass-controller
EOF
  echo "  설치 완료(GatewayClass: eg)"
fi
echo "준비 끝"
