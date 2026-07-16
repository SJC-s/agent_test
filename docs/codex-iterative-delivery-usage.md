# Codex 반복 전달 워크플로 실전 사용법

이 문서는 이 저장소에 구성된 `$iterative-delivery` 스킬을 실제 프로젝트 목표에 사용하는 방법을 단계별로 설명한다.

## 가장 빠르게 시작하기

프로젝트 루트에서 다음 명령을 실행한다.

```bash
cd /mnt/c/Users/COM-TYUP/Desktop/Jincheol/Project/agent_test

bash scripts/start-iterative-delivery.sh \
  "목표: CSV 검증 CLI를 만든다. 완료 조건: 테스트와 lint 통과, README 사용 예시 포함. 제약: 새 운영 의존성 금지."
```

스크립트는 다음 작업을 자동으로 수행한다.

1. 프로젝트 루트로 이동한다.
2. OMX를 `workspace-write` 샌드박스로 실행한다.
3. `$iterative-delivery` 스킬을 호출한다.
4. 완료 조건을 만족하거나 실제 블로커가 입증될 때까지 계획·구현·검증·재계획을 반복한다.
5. 사용자 승인 없이 커밋하지 않는다.

## 좋은 목표 입력 작성법

목표만 적으면 “완료”를 객관적으로 판단하기 어렵다. 다음 네 항목을 함께 제공한다.

```text
목표:
- 누가 어떤 문제를 해결하는가

완료 조건:
- 사용자가 관찰할 수 있는 결과
- 오류와 엣지 케이스
- 통과해야 할 테스트·lint·typecheck·build
- 필요한 문서

제약:
- 변경하면 안 되는 범위
- 새 의존성 허용 여부
- 호환성·성능·보안 요구
- 커밋·push·배포 권한

비목표:
- 이번 작업에 포함하지 않을 항목
```

현재 저장소에는 실제 애플리케이션 언어와 테스트 설정이 없으므로 새 제품을 만드는 목표에는 언어와 실행 방식도 적는다.

```bash
bash scripts/start-iterative-delivery.sh "
목표:
- Python 3.12로 주문 CSV 검증 CLI를 만든다.
- 실행 명령은 python -m order_validator input.csv 로 한다.

완료 조건:
- 필수 열이 없으면 오류 메시지를 출력하고 종료 코드 2를 반환한다.
- 올바른 입력은 종료 코드 0과 요약 결과를 출력한다.
- 단위 테스트와 lint가 통과한다.
- README에 설치·실행·입력 예시가 있다.

제약:
- 새 운영 의존성을 추가하지 않는다.
- Python 3.12를 지원한다.
- 기존 사용자 변경을 덮어쓰지 않는다.
- 커밋은 전체 검증이 끝난 뒤에만 수행한다.

비목표:
- 웹 UI와 데이터베이스 저장은 구현하지 않는다.
"
```

## 내부 실행 순서

스킬은 다음 루프를 따른다.

```text
목표와 완료 조건
      │
      ▼
저장소 현황 조사
      │
      ▼
검증 가능한 회차 계획
      │
      ▼
역할별 구현 ──► 테스트·lint·build
      ▲                  │
      │                  ▼
      └──── 재계획 ◄── 완료 조건 차이
                         │
                         ▼
                  모든 조건 통과 시 종료
```

세부 순서는 다음과 같다.

1. 가장 가까운 `AGENTS.md`와 `git status`를 읽는다.
2. 목표, 완료 조건, 제약, 비목표, 권한을 추출한다.
3. `docs/goals/<slug>/` 아래에 목표·회차 기록을 만든다.
4. 현재 저장소의 진입점과 검증 명령을 조사한다.
5. 필요한 경우 Planner→Architect→Critic/Reviewer 순서로 계획을 검토한다.
6. Implementer가 제품 코드·테스트·제품 문서를 수정한다.
7. QA와 Reviewer가 테스트 결과와 diff를 독립적으로 판정한다.
8. 완료 조건을 `통과`, `실패`, `블로커`로 평가한다.
9. 실패한 조건이 있으면 근거를 남기고 다음 회차를 계획한다.
10. 모든 조건이 통과하면 종료한다.

## 역할별 책임

| 역할 | 권한 | 책임 |
| --- | --- | --- |
| Lead | `docs/goals/` 기록 쓰기 | 목표 관리, 계획, 작업 배분, 완료 판정 |
| Architect | 읽기 전용 | 구조·경계·위험 검토 |
| Implementer | 제품 쓰기 | 제품 코드·테스트·제품 문서 수정 |
| QA | 읽기 전용 | 검증 명령, 엣지 케이스, 실패 분석 |
| Reviewer | 읽기 전용 | 실제 diff, 회귀, 보안, 누락된 테스트 검토 |

같은 파일을 여러 에이전트가 동시에 수정하지 않는다. 기본적으로 Implementer 한 명이 제품 패치를 소유한다.

테스트나 build가 cache 또는 산출물을 생성해 QA의 읽기 전용 샌드박스에서 실패하면 Lead 또는 Implementer가 명령을 실행하고 QA가 결과를 판정한다.

## 스크립트 없이 직접 실행하기

먼저 OMX를 실행한다.

```bash
omx
```

Codex 입력창에서 스킬을 호출한다.

```text
$iterative-delivery "목표: ... / 완료 조건: ... / 제약: ... / 비목표: ..."
```

이미 열려 있던 Codex 세션에서 스킬이 보이지 않으면 세션을 종료하고 다시 시작한다.

Codex CLI에서 `/agent`를 입력하면 실행 중이거나 완료된 네이티브 서브에이전트를 확인할 수 있다.

## 상황별 실행 방식 선택

| 상황 | 권장 방식 | 설명 |
| --- | --- | --- |
| 일반 기능 개발 | `$iterative-delivery` | 계획부터 완료 판정까지 전체 루프 실행 |
| 요구사항·설계가 불확실함 | `$ralplan --interactive` | Planner·Architect·Critic 합의 계획 |
| 한 세션 안의 역할 분담 | 네이티브 서브에이전트 | 작은 병렬 조사·검증에 적합 |
| 장기 병렬 작업 | `$team` 또는 `omx team` | tmux·공유 상태·worktree 사용 |
| 확정된 계획을 완료까지 지속 | `$ralph` | 구현·검증·수정을 지속 |
| 테스트·lint·build만 반복 | `$ultraqa` | 품질 게이트 전용 반복 |
| CI·스크립트형 단일 작업 | `codex exec`, `omx exec` | 비대화식 분석·검증·보고 |

## 큰 목표를 합의 계획부터 시작하기

프로젝트 루트에서 `omx`를 실행한 뒤 다음을 입력한다.

```text
$ralplan --interactive "
목표: 사용자 인증 기능을 추가한다.
완료 조건: 로그인·로그아웃·세션 만료 테스트가 통과한다.
제약: 현재 공개 API 호환성을 유지한다.
"
```

합의 계획은 다음 순서로 진행된다.

```text
Planner 초안
   ↓
Architect 설계 검토
   ↓
Critic 검증 가능성 평가
   ↓
필요하면 계획 수정
   ↓
Ralph 또는 Team 실행 선택
```

`--interactive`를 빼면 계획만 작성하고 구현을 시작하지 않는다.

Ralph를 사용할 계획이라면 다음 파일이 먼저 있어야 한다.

```text
.omx/plans/prd-<goal-slug>.md
.omx/plans/test-spec-<goal-slug>.md
```

## OMX Team 직접 실행하기

tmux pane, 공유 작업 상태, mailbox, 장기 실행 복구가 필요할 때 사용한다.

```bash
omx team 3:executor \
  ".omx/plans/prd-example.md를 test-spec-example.md에 맞춰 구현하라. 파일 소유권을 겹치지 않게 하고 한 작업 lane은 검증만 담당하라."
```

시작 결과에서 팀 이름을 확인한 뒤 상태를 감시한다.

```bash
omx team status <team-name> --json
omx team await <team-name> --timeout-ms 30000 --json
```

다음 상태를 확인한 뒤에만 종료한다.

```text
pending=0
in_progress=0
failed=0
```

```bash
omx team shutdown <team-name>
```

현재 OMX Team은 전용 worktree를 사용한다. 사용자 승인 없이 커밋하거나 merge하지 않는다.

## Ralph와 UltraQA 사용하기

### Ralph

계획과 테스트 명세가 이미 구체적일 때 완료까지 지속 실행한다.

```text
$ralph "PRD와 테스트 명세의 모든 완료 조건을 만족할 때까지 구현하고 검증하라"
```

### UltraQA

특정 품질 게이트만 반복할 때 사용한다.

```text
$ultraqa --tests
$ultraqa --build
$ultraqa --lint
$ultraqa --typecheck
```

UltraQA는 제품 방향을 다시 계획하는 기능이 아니라 테스트→진단→수정 반복에 집중한다.

## 중단한 목표 이어서 실행하기

장기 기록은 다음 위치에 생성된다.

```text
docs/goals/<goal-slug>/goal.md
docs/goals/<goal-slug>/iterations/001.md
docs/goals/<goal-slug>/iterations/002.md
```

다시 시작할 때 기존 목표 파일을 명시한다.

```bash
bash scripts/start-iterative-delivery.sh "
docs/goals/csv-validator/goal.md의 목표를 이어서 수행한다.
기존 회차를 번호순으로 읽고 첫 번째 미완료 조건부터 시작한다.
오래됐거나 환경에 민감한 검증은 다시 실행한다.
"
```

스킬은 최초 조사부터 반복하지 않고 해결되지 않은 완료 조건부터 이어서 진행한다.

## CI와 비대화식 실행

OMX 지침을 포함해 검증만 실행하려면 다음처럼 사용한다.

```bash
omx exec --json \
  "현재 저장소의 검증 명령을 실행하고 실패 원인만 구조화해서 보고하라"
```

공식 Codex 비대화식 실행도 사용할 수 있다.

```bash
codex exec --json -C . \
  "테스트 실패를 분석하고 코드는 수정하지 마라"
```

비대화식 실행에서는 새로운 승인 요청을 사용자에게 표시할 수 없다. 커밋·설치·배포보다 분석·테스트·보고처럼 경계가 좁은 작업에 사용한다.

## 생성되는 파일과 보존 범위

| 위치 | 용도 | Git 보존 |
| --- | --- | --- |
| `docs/goals/<slug>/goal.md` | 목표·완료 조건·제약 | 장기 보존 권장 |
| `docs/goals/<slug>/iterations/NNN.md` | 회차별 계획·변경·검증 | 장기 보존 권장 |
| `.omx/plans/` | OMX 실행용 PRD·테스트 명세 | 로컬 실행 상태 |
| `.omx/state/` | 팀·모드·진행 상태 | 로컬 실행 상태 |

중요한 결정과 검증 근거는 `.omx/`에만 두지 말고 `docs/goals/`로 승격한다.

현재 저장소의 `.omx/state/leader-runtime-activity.json`은 과거에 이미 Git에 추가된 파일이다. `.git/info/exclude`는 기존 추적 파일을 자동으로 해제하지 않는다.

## 운영 시 주의사항

- “좋게 만들어라” 대신 측정 가능한 완료 조건을 작성한다.
- 실제 저장소에 존재하는 테스트·lint·typecheck·build 명령만 사용한다.
- 통과시키기 위해 테스트를 삭제하거나 약화하지 않는다.
- 여러 에이전트가 같은 파일을 동시에 수정하지 않는다.
- 사용자 승인 없이 commit, merge, push, deploy를 실행하지 않는다.
- 격리된 일회성 실행 환경이 아니면 `--madmax`, `--yolo`, `--dangerously-bypass-approvals-and-sandbox`를 사용하지 않는다.
- 실패 자체가 아니라 같은 실제 블로킹 조건이 세 회차 연속 반복되고 대안이 없을 때만 블로커로 판정한다.

## 문제 해결

### 스킬이 보이지 않음

새 Codex 세션을 시작하고 다음 파일이 있는지 확인한다.

```text
.agents/skills/iterative-delivery/SKILL.md
```

### OMX Team이 시작되지 않음

```bash
tmux -V
omx doctor --team
```

Codex leader가 tmux 안에서 실행 중인지도 확인한다.

### `omx explore`가 실행되지 않음

Rust/cargo 또는 호환 실행 파일이 없는 환경에서는 `rg`나 일반 Codex 저장소 탐색으로 대체한다.

### 같은 테스트가 계속 실패함

같은 명령만 반복하지 않는다. 회차 기록에 실패 출력과 무효가 된 가정을 적고 다음 계획에서 가설·범위·검증을 변경한다.

## 관련 문서

- [반복 전달 운영 가이드](codex-iterative-delivery.md)
- [스캐폴딩 개념과 적용 기준](scaffolding.md)
- [공식 Codex 사용자 정의 문서](https://developers.openai.com/codex/concepts/customization)
- [공식 Codex 서브에이전트 문서](https://developers.openai.com/codex/multi-agent)
- [공식 Codex CLI 명령 참고서](https://developers.openai.com/codex/cli/reference)
