#!/usr/bin/env bash
# CKA 실전 랩 키트 공통 함수
# 대상 환경: kubeadm 2노드 클러스터(controlplane + 워커). 기본 워커 이름은 node01.

WORKER="${WORKER:-node01}"
CP="${CP:-controlplane}"
LAB_STATE_DIR="${LAB_STATE_DIR:-/root/.cka-lab}"
mkdir -p "$LAB_STATE_DIR"

if [ -t 1 ]; then
  C_OK=$'\e[32m'; C_NO=$'\e[31m'; C_DIM=$'\e[2m'; C_B=$'\e[1m'; C_0=$'\e[0m'
else
  C_OK=""; C_NO=""; C_DIM=""; C_B=""; C_0=""
fi

PASS=0
FAIL=0

# ck "설명" 명령... : 명령이 성공(종료 코드 0)하면 통과
ck() {
  local desc="$1"; shift
  if ( "$@" ) >/dev/null 2>&1; then
    PASS=$((PASS+1)); echo "  ${C_OK}✔${C_0} $desc"
  else
    FAIL=$((FAIL+1)); echo "  ${C_NO}✘${C_0} $desc"
  fi
}

# ck_eq "설명" "기대값" 명령... : 명령 출력(앞뒤 공백 제거)이 기대값과 같으면 통과
ck_eq() {
  local desc="$1" want="$2"; shift 2
  local got
  got="$( "$@" 2>/dev/null | tr -d '\r' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
  if [ "$got" = "$want" ]; then
    PASS=$((PASS+1)); echo "  ${C_OK}✔${C_0} $desc"
  else
    FAIL=$((FAIL+1)); echo "  ${C_NO}✘${C_0} $desc ${C_DIM}(기대: '$want' / 현재: '${got:0:80}')${C_0}"
  fi
}

# ck_grep "설명" "정규식" 명령... : 명령 출력에 정규식이 있으면 통과
ck_grep() {
  local desc="$1" pat="$2"; shift 2
  if "$@" 2>/dev/null | grep -Eq -- "$pat"; then
    PASS=$((PASS+1)); echo "  ${C_OK}✔${C_0} $desc"
  else
    FAIL=$((FAIL+1)); echo "  ${C_NO}✘${C_0} $desc"
  fi
}

summary() {
  local total=$((PASS+FAIL))
  echo
  if [ "$FAIL" -eq 0 ] && [ "$total" -gt 0 ]; then
    echo "${C_B}${C_OK}통과: ${PASS}/${total} 항목${C_0}"
    return 0
  else
    echo "${C_B}${C_NO}미통과: ${PASS}/${total} 항목 통과${C_0}  (./lab hint 로 힌트 보기)"
    return 1
  fi
}

# 워커 노드에서 명령 실행
on_worker() {
  ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 -o LogLevel=ERROR "$WORKER" "$@"
}

# 노드 Ready 여부 (True/False/Unknown)
node_ready() {
  kubectl get node "$1" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null
}

# 조건이 참이 될 때까지 기다림: wait_until 초 명령...
wait_until() {
  local t="$1"; shift
  local i=0
  while [ "$i" -lt "$t" ]; do
    if ( "$@" ) >/dev/null 2>&1; then return 0; fi
    sleep 2; i=$((i+2))
  done
  return 1
}

# 네임스페이스를 지우고 완전히 사라질 때까지 기다림
del_ns() {
  for ns in "$@"; do
    kubectl delete ns "$ns" --ignore-not-found --wait=false >/dev/null 2>&1
  done
  for ns in "$@"; do
    wait_until 120 bash -c "! kubectl get ns $ns >/dev/null 2>&1" || true
  done
}

# 임시 파드로 명령 실행(네트워크·DNS 확인용). 출력만 돌려준다.
# run_probe 네임스페이스 [라벨] -- 명령...
run_probe() {
  local ns="$1"; shift
  local labels="run=lab-probe"
  if [ "$1" != "--" ]; then labels="$1"; shift; fi
  shift
  local name="lab-probe-$RANDOM"
  kubectl -n "$ns" run "$name" --image=busybox:1.36 --restart=Never --labels="$labels" \
    --command -- sleep 120 >/dev/null 2>&1 || return 1
  kubectl -n "$ns" wait --for=condition=Ready "pod/$name" --timeout=90s >/dev/null 2>&1 || { kubectl -n "$ns" delete pod "$name" --force --grace-period=0 >/dev/null 2>&1; return 1; }
  kubectl -n "$ns" exec "$name" -- "$@" 2>&1
  local rc=$?
  kubectl -n "$ns" delete pod "$name" --force --grace-period=0 >/dev/null 2>&1
  return $rc
}

# 실습 부가 구성요소(metrics-server, Gateway API + Envoy Gateway)가 있는지
env_ready_metrics() { kubectl top nodes >/dev/null 2>&1; }
env_ready_gateway() { kubectl get gatewayclass eg >/dev/null 2>&1; }

need_env() {
  if ! env_ready_metrics || ! env_ready_gateway; then
    echo "부가 구성요소를 먼저 설치합니다(처음 한 번, 2~3분). ./lab env 와 같습니다."
    bash "$KIT_DIR/env/setup-env.sh"
  fi
}

# 파일 백업/복원(노드 설정을 건드리는 랩용)
backup_file() {
  local f="$1" key="$2"
  [ -f "$LAB_STATE_DIR/$key" ] || cp -p "$f" "$LAB_STATE_DIR/$key"
}
restore_file() {
  local f="$1" key="$2"
  if [ -f "$LAB_STATE_DIR/$key" ]; then cp -p "$LAB_STATE_DIR/$key" "$f"; rm -f "$LAB_STATE_DIR/$key"; fi
}

# bash -c 안에서도 쓸 수 있게 내보내기
export WORKER CP LAB_STATE_DIR
export -f on_worker node_ready wait_until run_probe del_ns 2>/dev/null
