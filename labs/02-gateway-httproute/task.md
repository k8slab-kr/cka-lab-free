# 랩 02. Gateway API로 경로별 트래픽 나누기

- 영역: 서비스·네트워킹 (시험 비중 20%) - 2025년 개편으로 새로 들어온 주제
- 목표 시간: 10분
- 준비물: `./lab env` (Gateway API와 GatewayClass `eg` 설치, 처음 한 번)

## 문제

네임스페이스 `shop` 에 서비스 `frontend`(포트 80)와 `api`(포트 8080)가 있습니다.
아래 조건으로 Gateway 와 HTTPRoute 를 만드세요.

1. Gateway 이름 `shop-gw`, GatewayClass `eg`, HTTP 리스너 포트 80
2. HTTPRoute 이름 `shop-route`, 호스트 이름 `shop.example.com`, `shop-gw` 에 연결
3. 경로가 `/api` 로 시작하는 요청은 `api` 서비스로, 나머지 모든 요청은 `frontend` 서비스로 보낼 것

## Task (English, exam style)

In namespace `shop`, create a Gateway named `shop-gw` using GatewayClass `eg` with an HTTP listener on port 80.
Create an HTTPRoute named `shop-route` for host `shop.example.com` attached to `shop-gw`.
Requests with a path prefix `/api` must go to Service `api`; all other requests must go to Service `frontend`.

## 채점 항목

1. Gateway 클래스와 리스너
2. HTTPRoute 호스트 이름
3. HTTPRoute 가 Gateway 에 받아들여짐(Accepted)
4. 실제 요청 `/api` → api, `/` → frontend

## 힌트

1. 시험에서는 공식 문서 검색이 허용됩니다. kubernetes.io 에서 "Gateway API" 를 찾거나 gateway-api.sigs.k8s.io 의 HTTPRoute 예제를 참고하세요.
2. `kubectl explain httproute.spec.rules` 로 필드 구조를 확인할 수 있습니다.
3. 서비스 포트를 확인하세요: `kubectl -n shop get svc`. backendRefs 의 port 는 Service 의 port 입니다.
4. 상태 확인: `kubectl -n shop describe httproute shop-route` 의 Conditions.
