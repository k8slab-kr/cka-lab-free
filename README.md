# K8s 실전랩 무료 랩 (CKA 연습 01~03)

한국어로 푸는 CKA 연습 문제 3개입니다. 풀고 나서 `./lab check` 한 줄로 바로 채점됩니다. Killercoda 무료 Kubernetes 실습장(kubeadm 2노드)에서 바로 동작합니다.

> 비공식 고지: Linux Foundation·CNCF와 무관한 자체 제작 연습 문제입니다. 실제 시험 문제가 아니며 합격을 보장하지 않습니다.

## Killercoda에서 실행하기

1. killercoda.com에서 Kubernetes(kubeadm 2노드, controlplane + node01) 실습장을 엽니다.
2. 아래 3단계를 실행합니다.

```bash
git clone https://github.com/k8slab-kr/cka-lab-free cka-lab && cd cka-lab && chmod +x lab   # 1) 내려받기
./lab env                                           # 2) 부가 구성요소 설치 (세션마다 처음 한 번)
./lab start 01                                      # 3) 랩 시작
```

3. 문제를 풀고 채점합니다.

```bash
./lab check 01      # 채점
./lab hint 01       # 힌트
./lab solution 01   # 정답과 해설
./lab reset 01      # 처음 상태로 되돌리기
```

## 랩 목록

| 번호 | 도메인 | 제목 | 목표 시간 |
|---|---|---|---|
| 01 | 트러블슈팅 | 워커 노드 NotReady 복구 | 8분 |
| 02 | 서비스·네트워킹 | Gateway API로 경로별 트래픽 나누기 | 10분 |
| 03 | 클러스터 구성 | Helm 차트로 앱 설치하고 값 바꾸기 | 7분 |

문제는 한국어이고, 영어 시험 지문 형식(Task)도 함께 들어 있습니다.

## 전체 키트 (유료)

전체 키트에는 랩 28개(트러블슈팅 8, 클러스터 구성 8, 서비스·네트워킹 5, 워크로드·스케줄링 4, 스토리지 3), 해설, 4주 학습 워크북이 들어 있습니다. 커리큘럼이 바뀌면 1년 무료 업데이트됩니다. 먼저 이 무료 랩 3개를 풀어 보고 결정하세요.

키트 안내: https://k8slab-kr.github.io

## 라이선스

- 이 무료 랩(01~03)은 개인 학습용으로 공개합니다. 자유롭게 풀어 보세요.
- 재배포, 재판매, 유료 강의·자료에 포함하는 행위를 금지합니다.
- 일부를 인용할 때는 출처(K8s 실전랩)를 밝혀 주세요.
- Kubernetes와 CKA는 각 소유자의 상표입니다.

## 문의

오류나 개선 의견은 저장소 Issues에 남겨 주세요.
