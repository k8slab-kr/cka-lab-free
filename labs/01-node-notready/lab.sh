# TITLE=워커 노드 NotReady 복구 (kubelet)
# DOMAIN=트러블슈팅
# TIME=8
# FREE=yes

setup() {
  # kubelet 실행 파일 경로를 잘못된 값으로 덮어쓰는 drop-in을 만든다
  on_worker 'set -e
    mkdir -p /etc/systemd/system/kubelet.service.d
    line=$(systemctl cat kubelet | grep "^ExecStart=/" | tail -1)
    bad=$(echo "$line" | sed "s#/usr/bin/kubelet#/usr/local/bin/kubelet#")
    printf "[Service]\nExecStart=\n%s\n" "$bad" > /etc/systemd/system/kubelet.service.d/20-lab.conf
    systemctl daemon-reload
    systemctl restart kubelet || true'
  echo "  (노드 상태가 NotReady로 바뀌기까지 40초 정도 걸릴 수 있습니다)"
}

check() {
  ck "node01 의 kubelet 서비스가 실행 중(active)" on_worker systemctl is-active --quiet kubelet
  ck "node01 의 kubelet 이 부팅 시 자동 시작(enabled)" on_worker systemctl is-enabled --quiet kubelet
  ck "kubelet 이 올바른 실행 파일(/usr/bin/kubelet)로 실행됨" bash -c "on_worker systemctl show kubelet -p ExecStart | grep -q 'path=/usr/bin/kubelet'"
  ck "node01 노드가 Ready" wait_until 90 bash -c '[ "$(node_ready node01)" = "True" ]'
}

solve() {
  on_worker 'rm -f /etc/systemd/system/kubelet.service.d/20-lab.conf; systemctl daemon-reload; systemctl enable --now kubelet; systemctl restart kubelet'
  wait_until 120 bash -c '[ "$(node_ready node01)" = "True" ]'
}

cleanup() {
  on_worker 'rm -f /etc/systemd/system/kubelet.service.d/20-lab.conf; systemctl daemon-reload; systemctl enable --now kubelet; systemctl restart kubelet'
  wait_until 120 bash -c '[ "$(node_ready node01)" = "True" ]'
}
