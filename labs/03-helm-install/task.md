# 랩 03. Helm 차트로 앱 설치하고 값 바꾸기

- 영역: 클러스터 아키텍처·설치·구성 (시험 비중 25%) - 2025년 개편으로 명시된 주제
- 목표 시간: 7분

## 문제

`/root/charts/webapp` 에 Helm 차트가 있습니다. 이 차트로 아래 조건에 맞게 설치하세요.

1. 릴리스 이름 `shop-web`, 네임스페이스 `web` (없으면 만들 것)
2. 복제본(replicaCount) 3개
3. 서비스 유형 `NodePort`, 노드 포트 `30080`

차트 파일은 고치지 말고 설치할 때 값을 바꿔서 해결하세요.

## Task (English, exam style)

A Helm chart is located at `/root/charts/webapp`.
Install it as release `shop-web` in namespace `web` (create it if needed) with 3 replicas, Service type `NodePort` and node port `30080`.
Do not modify the chart files; override values at install time.

## 채점 항목

1. 릴리스 상태 deployed
2. 올바른 차트 사용
3. 복제본 3개 준비
4. 서비스 유형과 노드 포트
5. 노드 포트로 실제 응답

## 힌트

1. 어떤 값을 바꿀 수 있는지 먼저 봅니다: `helm show values /root/charts/webapp`
2. 값 덮어쓰기는 `--set 키=값` 또는 `-f 값파일.yaml`.
3. 네임스페이스가 없으면 `--create-namespace`.
4. 설치 후 `helm -n web list`, `kubectl -n web get deploy,svc` 로 확인.
