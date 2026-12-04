# 랩 01. 워커 노드 NotReady 복구

- 영역: 트러블슈팅 (시험 비중 30%)
- 목표 시간: 8분
- 작업 위치: controlplane 터미널 (`ssh node01` 로 워커에 접속 가능)

## 문제

클러스터의 워커 노드 `node01` 이 `NotReady` 상태입니다.
원인을 찾아 고치고, 노드가 다시 `Ready` 가 되게 하세요.
고친 상태는 노드를 재부팅해도 유지되어야 합니다.

## Task (English, exam style)

The node `node01` in the cluster is in `NotReady` state.
Investigate the cause, fix it, and bring the node back to `Ready`.
The fix must persist across a reboot.

## 채점 항목

1. node01 의 kubelet 서비스가 실행 중
2. kubelet 이 부팅 시 자동 시작되도록 설정됨
3. kubelet 이 올바른 실행 파일로 실행됨
4. node01 이 Ready

## 힌트

1. 노드가 NotReady 면 가장 먼저 그 노드의 kubelet 을 봅니다. `ssh node01` 후 `systemctl status kubelet`.
2. 실패 이유는 `journalctl -u kubelet -n 30 --no-pager` 의 마지막 줄들에 있습니다.
3. kubelet 의 실제 실행 명령은 `systemctl cat kubelet` 으로 모든 설정 파일(drop-in 포함)을 함께 볼 수 있습니다.
4. 설정 파일을 고친 뒤에는 `systemctl daemon-reload` 가 필요합니다.
