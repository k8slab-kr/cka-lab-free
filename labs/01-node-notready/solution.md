# 랩 01 정답과 해설

## 정답

```bash
ssh node01
systemctl status kubelet          # activating (auto-restart) / failed 확인
journalctl -u kubelet -n 30 --no-pager
# ... "/usr/local/bin/kubelet: no such file or directory" 류의 오류

systemctl cat kubelet             # 어떤 파일이 ExecStart 를 덮어쓰는지 확인
# /etc/systemd/system/kubelet.service.d/20-lab.conf 가 잘못된 경로를 지정

rm /etc/systemd/system/kubelet.service.d/20-lab.conf   # 또는 경로를 /usr/bin/kubelet 으로 수정
systemctl daemon-reload
systemctl enable --now kubelet
systemctl restart kubelet
exit

kubectl get nodes -w              # node01 이 Ready 가 될 때까지 확인
```

## 해설

- 노드 NotReady 의 가장 흔한 원인은 kubelet 이 멈췄거나 계속 재시작하는 경우입니다. API 서버는 kubelet 의 상태 보고가 끊기면 약 40초 뒤 노드를 NotReady 로 바꿉니다.
- `systemctl status` 로 상태를, `journalctl -u kubelet` 으로 이유를 봅니다. 이 두 명령이 노드 트러블슈팅의 출발점입니다.
- kubeadm 으로 설치한 kubelet 은 기본 유닛 파일에 drop-in 파일(`10-kubeadm.conf`)을 더해 실행됩니다. 다른 drop-in 이 `ExecStart` 를 다시 정의하면 그 값이 이깁니다. `systemctl cat kubelet` 은 적용 순서대로 모든 파일을 보여 줘서 이런 덮어쓰기를 바로 찾을 수 있습니다.
- `enable` 은 재부팅 후 자동 시작, `--now` 는 지금 바로 시작입니다. 시험에서 "재부팅 후에도 유지" 조건이 있으면 enable 을 꼭 확인하세요.

## 시험장 팁

- 노드에 접속한 뒤에는 반드시 `exit` 로 controlplane 으로 돌아와 `kubectl` 로 결과를 확인합니다. 시험에서는 문제마다 접속해야 하는 호스트가 다르니 프롬프트를 확인하는 습관이 중요합니다.
