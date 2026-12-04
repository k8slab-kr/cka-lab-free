# 랩 02 정답과 해설

## 정답

```bash
kubectl -n shop get svc     # frontend:80, api:8080 확인

cat <<'EOF' | kubectl apply -f -
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: shop-gw
  namespace: shop
spec:
  gatewayClassName: eg
  listeners:
  - name: http
    protocol: HTTP
    port: 80
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: shop-route
  namespace: shop
spec:
  parentRefs:
  - name: shop-gw
  hostnames:
  - shop.example.com
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /api
    backendRefs:
    - name: api
      port: 8080
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: frontend
      port: 80
EOF

kubectl -n shop describe httproute shop-route   # Accepted: True 확인
```

## 해설

- Gateway API 는 역할을 셋으로 나눕니다. 인프라 담당이 GatewayClass(어떤 컨트롤러를 쓸지), 클러스터 운영자가 Gateway(어디서 무엇을 받을지), 앱 담당이 HTTPRoute(어떤 요청을 어디로 보낼지)를 맡습니다. Ingress 한 개에 몰려 있던 설정이 나뉜 것입니다.
- HTTPRoute 는 `parentRefs` 로 Gateway 에 붙습니다. 같은 네임스페이스면 이름만 쓰면 됩니다.
- 경로 매칭은 더 구체적인 규칙이 우선합니다. `/api` 와 `/` 를 함께 두면 `/api/...` 요청은 `/api` 규칙을 탑니다.
- `backendRefs.port` 는 파드의 컨테이너 포트가 아니라 Service 의 포트입니다. 이번 랩에서 api 서비스가 8080 인 이유가 이 실수를 잡기 위해서입니다.
- Gateway 의 `PROGRAMMED` 가 False 로 보이는 것은 이 실습장에 외부 로드밸런서가 없기 때문이며 채점과 무관합니다.

## 시험장 팁

- YAML 을 처음부터 쓰지 말고 공식 문서 예제를 복사해 이름과 포트만 바꾸는 것이 빠릅니다.
- 리소스를 만든 뒤에는 `describe` 로 Conditions 를 꼭 확인하세요. 오타는 대부분 여기서 드러납니다.
