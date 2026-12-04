# 랩 03 정답과 해설

## 정답

```bash
helm show values /root/charts/webapp

helm install shop-web /root/charts/webapp -n web --create-namespace \
  --set replicaCount=3 \
  --set service.type=NodePort \
  --set service.nodePort=30080

helm -n web list
kubectl -n web get deploy,svc
```

값 파일로 해도 됩니다.

```bash
cat > /root/shop-values.yaml <<'EOF'
replicaCount: 3
service:
  type: NodePort
  nodePort: 30080
EOF
helm install shop-web /root/charts/webapp -n web --create-namespace -f /root/shop-values.yaml
```

## 해설

- Helm 은 차트(템플릿 묶음)와 값(values)을 합쳐 쿠버네티스 매니페스트를 만듭니다. 차트를 고치지 않고 값만 바꿔 같은 차트를 여러 환경에 쓰는 것이 핵심입니다.
- `helm show values` 로 바꿀 수 있는 키를 먼저 확인하면 오타를 줄일 수 있습니다. 키 이름이 틀리면 Helm 은 오류 없이 무시하므로 결과가 기본값 그대로 나옵니다.
- 이미 설치했는데 값을 잘못 넣었다면 지우고 다시 설치하는 대신 `helm upgrade shop-web /root/charts/webapp -n web --set ...` 로 바꿀 수 있습니다. 이때 처음 넣은 값을 유지하려면 `--reuse-values` 를 함께 씁니다.
- 설치 전에 결과 매니페스트를 보고 싶으면 `helm template shop-web /root/charts/webapp --set ...` 을 씁니다.

## 시험장 팁

- 시험 문제는 보통 차트 저장소(repo)를 추가하는 단계부터 나옵니다: `helm repo add <이름> <주소>`, `helm repo update`, `helm search repo <이름>`. 유료 키트의 Helm 업그레이드·롤백 랩에서 연습합니다.
