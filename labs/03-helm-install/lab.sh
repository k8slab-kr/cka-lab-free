# TITLE=Helm 차트로 앱 설치하고 값 바꾸기
# DOMAIN=클러스터 구성
# TIME=7
# FREE=yes

CH=/root/charts/webapp

setup() {
  rm -rf "$CH"; mkdir -p "$CH/templates"
  cat > "$CH/Chart.yaml" <<'EOF'
apiVersion: v2
name: webapp
description: 실습용 웹 앱 차트
version: 0.1.0
appVersion: "1.27"
EOF
  cat > "$CH/values.yaml" <<'EOF'
replicaCount: 1
image:
  repository: nginx
  tag: "1.27"
service:
  type: ClusterIP
  port: 80
  nodePort: ""
EOF
  cat > "$CH/templates/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}-webapp
  labels: {app: {{ .Release.Name }}-webapp}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels: {app: {{ .Release.Name }}-webapp}
  template:
    metadata:
      labels: {app: {{ .Release.Name }}-webapp}
    spec:
      containers:
      - name: web
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        ports: [{containerPort: 80}]
EOF
  cat > "$CH/templates/service.yaml" <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}-webapp
spec:
  type: {{ .Values.service.type }}
  selector: {app: {{ .Release.Name }}-webapp}
  ports:
  - port: {{ .Values.service.port }}
    targetPort: 80
    {{- if and (eq .Values.service.type "NodePort") .Values.service.nodePort }}
    nodePort: {{ .Values.service.nodePort }}
    {{- end }}
EOF
  helm -n web uninstall shop-web >/dev/null 2>&1 || true
}

check() {
  ck_eq "릴리스 shop-web 이 web 네임스페이스에 deployed 상태" "deployed" bash -c "helm -n web status shop-web -o json | jq -r .info.status"
  ck_eq "차트는 /root/charts/webapp 의 webapp" "webapp" bash -c "helm -n web list -o json | jq -r '.[] | select(.name==\"shop-web\") | .chart' | sed 's/-[0-9.]*$//'"
  ck_eq "Deployment 복제본 3개 준비됨" "3" kubectl -n web get deploy shop-web-webapp -o jsonpath='{.status.readyReplicas}'
  ck_eq "Service 유형 NodePort" "NodePort" kubectl -n web get svc shop-web-webapp -o jsonpath='{.spec.type}'
  ck_eq "NodePort 번호 30080" "30080" kubectl -n web get svc shop-web-webapp -o jsonpath='{.spec.ports[0].nodePort}'
  ck "  NodePort 로 실제 응답(nginx)" bash -c "curl -s -m 5 http://$(kubectl get node node01 -o jsonpath='{.status.addresses[0].address}'):30080 | grep -qi nginx"
}

solve() {
  helm install shop-web "$CH" -n web --create-namespace \
    --set replicaCount=3 --set service.type=NodePort --set service.nodePort=30080 >/dev/null
  kubectl -n web rollout status deploy/shop-web-webapp --timeout=180s >/dev/null
}

cleanup() {
  helm -n web uninstall shop-web >/dev/null 2>&1 || true
  del_ns web
}
