# Codex CLI로 목표까지 반복 전달하기

이 문서는 “목표를 정한다 → 계획한다 → 팀이 구현한다 → 테스트한다 → 결과를 보고 다시 계획한다”를 이 저장소에서 반복 실행하는 방법을 정리한다.

확인 기준은 2026-07-12이며, 로컬 설치 버전은 Codex CLI `0.144.1`, OMX `0.14.2`다. 나중에 다시 사용할 때는 `codex --version`과 `omx --version`으로 차이를 먼저 확인한다.

## 결론부터

이 저장소에서는 다음 조합을 기본값으로 사용한다.

1. `AGENTS.md`에 변하지 않는 저장소 규칙을 둔다.
2. `$iterative-delivery` 스킬에 반복 절차를 둔다.
3. Lead는 계획과 `docs/goals/` 회차 기록을 맡고, Architect·Reviewer·QA는 읽기 전용, Implementer 한 명만 제품 코드·테스트·제품 문서를 수정한다.
4. 각 회차의 완료 여부를 느낌이 아니라 명령 결과와 완료 조건으로 판정한다.
5. 조건을 못 채웠으면 실패 증거를 입력으로 계획을 갱신하고 다음 회차를 실행한다.
6. 오래 살아 있어야 하는 병렬 작업만 OMX `team`으로 올린다.

핵심 루프는 다음과 같다.

```text
목표 + 측정 가능한 완료 조건
          │
          ▼
저장소 조사 ──► 합의 계획 ──► 구현 ──► 독립 검증
                                  │         │
                                  │         ▼
                                  └── 수정 ◄─ 실패 원인
                                            │
                             완료 조건 미충족?
                                │ 예       │ 아니오
                                └─ 재계획   └─ 종료·기록
```

## Codex와 OMX의 역할 구분

Codex CLI 자체가 제공하는 표면과 OMX가 추가하는 워크플로를 섞어 생각하지 않는 것이 중요하다.

| 층 | 맡기는 일 | 이 저장소의 예 |
| --- | --- | --- |
| Codex 프로젝트 지침 | 매 작업에 적용할 규칙 | `AGENTS.md` |
| Codex 스킬 | 반복 가능한 절차와 템플릿 | `.agents/skills/iterative-delivery/` |
| Codex 네이티브 서브에이전트 | 한 세션 안의 역할별·병렬 작업 | `.codex/agents/*.toml` |
| Codex 비대화식 실행 | CI·스크립트형 단일 작업 | `codex exec`, `omx exec` |
| OMX 계획 모드 | Planner→Architect→Critic 합의 | `$ralplan` |
| OMX 팀 런타임 | tmux·공유 상태·worktree 기반 장기 조정 | `$team`, `omx team` |
| OMX 지속 실행 | 구현·검증을 완료까지 반복 | `$ralph` |
| OMX QA 루프 | 테스트·진단·수정 반복 | `$ultraqa` |

공식 문서도 `AGENTS.md`는 지속되는 프로젝트 규칙, 스킬은 반복 워크플로, 서브에이전트는 전문 작업 위임에 쓰도록 구분한다. 저장소 스킬은 `.agents/skills`에 둘 수 있다. 자세한 근거는 [Codex 사용자 정의](https://developers.openai.com/codex/concepts/customization)와 [Codex 서브에이전트](https://developers.openai.com/codex/multi-agent)를 참고한다.

## 한 번에 시작하기

### 1. 사전 점검

다음 명령은 제품 파일을 바꾸지 않지만 OMX가 제외된 `.omx/` 로그·세션 상태를 갱신할 수 있다.

```bash
codex --version
omx --version
omx doctor
tmux -V
git status --short --branch
```

`omx doctor`에서 실제 오류가 나오면 먼저 `omx setup --scope project` 또는 안내된 복구 절차를 적용한다. 설치를 갱신할 때는 기존 프로젝트 설정 diff를 반드시 확인한다.

### 2. 목표를 완료 조건과 함께 전달

권장 진입점은 다음 스크립트다.

```bash
bash scripts/start-iterative-delivery.sh \
  "목표: 주문 CSV 검증 CLI를 만든다. 완료 조건: 잘못된 열을 설명하고 종료 코드 2를 반환, 정상 입력 테스트 통과, lint 통과, README 예시 추가. 제약: 새 의존성 금지."
```

스크립트는 프로젝트 루트에서 안전한 `workspace-write` 샌드박스로 OMX/Codex를 열고 `$iterative-delivery`를 호출한다. 승인과 샌드박스를 우회하는 `--madmax`, `--yolo`, `--dangerously-bypass-approvals-and-sandbox`는 격리된 일회성 러너가 아니면 사용하지 않는다.

직접 대화형으로 실행해도 된다.

```bash
omx
```

Codex 입력창:

```text
$iterative-delivery "목표: ... / 완료 조건: ... / 제약: ..."
```

### 3. 실행 중 보는 것

Codex CLI에서는 `/agent`로 네이티브 서브에이전트의 진행과 결과를 볼 수 있다. 공식 문서는 읽기·탐색·테스트 같은 독립 작업부터 병렬화하고, 동시 쓰기는 충돌 비용 때문에 보수적으로 운영하라고 권한다. 그래서 이 저장소는 Implementer만 제품 쓰기 권한을 갖고, Lead의 쓰기는 `docs/goals/` 운영 기록으로 제한한다.

스킬은 장기 기록을 다음 위치에 남긴다.

```text
docs/goals/<goal-slug>/goal.md
docs/goals/<goal-slug>/iterations/001.md
docs/goals/<goal-slug>/iterations/002.md
...
```

OMX가 실행 중 사용하는 다음 파일은 원칙적으로 로컬 상태이며 `.git/info/exclude`의 `.omx/` 규칙으로 새 파일이 추적되지 않게 한다.

```text
.omx/plans/prd-<goal-slug>.md
.omx/plans/test-spec-<goal-slug>.md
.omx/state/...
```

단, `.git/info/exclude`는 이미 추적 중인 파일을 해제하지 않는다. 현재 `.omx/state/leader-runtime-activity.json`은 과거에 추가되어 여전히 추적 중이므로 별도 승인된 Git 변경으로 정리해야 한다. 세션이 끝나도 남겨야 하는 결정과 증거는 반드시 `docs/goals/` 기록으로 승격한다.

## 각 회차가 하는 일

### 1. 현황 고정(Grounding): 먼저 현재 상태를 고정한다

- `git status`로 사용자 변경을 확인하고 보존한다.
- README, 패키지 설정, 빌드·테스트·lint 명령을 찾는다.
- 목표와 비목표, 제약, 위험, 미확정 사항을 적는다.
- 기존 테스트가 있으면 변경 전 기준선을 실행한다.
- 외부 SDK나 최신 동작에 의존하면 공식 문서를 확인한다.

이 단계가 없으면 계획이 실제 저장소가 아니라 추측을 대상으로 하게 된다.

### 2. 계획(Plan): 구현 가능한 작은 회차로 자른다

한 회차의 계획에는 최소한 다음이 있어야 한다.

- 이번 회차가 줄일 목표 차이 한 가지
- 수정할 것으로 예상되는 파일 또는 경계
- 담당 역할과 쓰기 소유권
- 명령으로 확인할 완료 조건
- 실패 시 되돌리는 방법
- 이번 회차에서 하지 않을 일

큰 목표는 `$ralplan --interactive "..."`로 Planner→Architect→Critic 합의를 먼저 만들 수 있다. `--interactive`가 없으면 최종 계획을 출력하고 멈추는 계획 전용 흐름이다. 상호작용 모드에서는 승인 후 `ralph` 또는 `team` 실행 경로를 선택할 수 있다.

### 3. 구현(Build): 쓰기 소유자는 한 명으로 제한한다

현재 프로젝트 역할은 다음처럼 사용한다.

| 역할 | 권한 | 책임 |
| --- | --- | --- |
| Lead | 기록 쓰기 | 목표·계획·회차 판정·`docs/goals/` 기록·결과 통합 |
| Architect | 읽기 전용 | 경계, 설계, 위험 검토 |
| Implementer | 제품 쓰기 | 승인된 범위의 제품 코드·테스트·제품 문서 수정 |
| Reviewer | 읽기 전용 | 회귀, 보안, 유지보수성 검토 |
| QA | 읽기 전용 | 테스트·lint·typecheck·build와 엣지 케이스 검증 |

동시에 여러 에이전트가 같은 파일을 고치지 않는다. 이 저장소의 기본 정책은 Implementer 한 명이 제품 패치를 소유하고, Lead는 `docs/goals/` 운영 기록만 쓰며, 나머지는 증거와 권고를 반환하는 방식이다.

일부 테스트·build 명령은 cache나 산출물을 쓰므로 QA의 읽기 전용 샌드박스에서 실패할 수 있다. 그런 명령은 Lead 또는 Implementer가 실행하고, QA는 명령·출력·산출물을 독립적으로 판정한다. 권한 실패를 제품 테스트 실패로 기록하지 않는다.

### 4. 검증(Verify): 주장마다 증거를 붙인다

프로젝트에 존재하는 명령만 사용해 다음 순서로 확인한다.

1. 변경된 기능의 좁은 테스트
2. 전체 관련 테스트
3. lint·format 검사
4. typecheck
5. build 또는 실행 스모크 테스트
6. `git diff --check`와 실제 diff 검토

기록에는 명령, 종료 코드, 핵심 출력, 실행하지 못한 검증과 이유를 남긴다. 테스트가 없다는 사실은 성공 증거가 아니다. 최소한 재현 가능한 스모크 검증을 추가한다.

### 5. 재계획(Replan): 실패를 다음 계획의 입력으로 바꾼다

다음 중 하나가 있으면 같은 계획을 맹목적으로 재실행하지 말고 재계획한다.

- 완료 조건 일부가 아직 거짓이다.
- 테스트가 계획과 다른 실패 원인을 보여준다.
- 새 코드가 경계·성능·보안 위험을 드러냈다.
- 저장소 조사 결과 가정이 틀렸다.
- 사용자 요구가 갱신됐다.

새 계획에는 이전 회차와 달라진 가설, 범위, 검증을 명시한다. 실패 자체가 아니라 **같은 실제 블로킹 조건**이 세 회차 연속 반복되고 의미 있는 대안이 없을 때만 환경·권한·요구사항 블로커로 판정한다.

## OMX 모드를 수동으로 조합하는 방법

프로젝트 스킬 없이도 아래 순서로 운영할 수 있다.

### 계획 합의

Codex를 `omx`로 연 뒤 다음을 입력한다.

```text
$ralplan --interactive "목표와 완료 조건"
```

계획 산출물에 PRD, 테스트 명세, 담당 역할, 검증 경로가 있는지 확인한다. Ralph를 사용할 계획이라면 `.omx/plans/prd-*.md`와 `.omx/plans/test-spec-*.md`가 먼저 존재해야 한다.

### 네이티브 팀 실행

현재 저장소의 기본 선택이다. 예시는 다음과 같다.

```text
이 계획을 네이티브 서브에이전트로 실행해라. Architect는 설계 검증, Implementer만 제품 파일 수정, Lead는 docs/goals 운영 기록, QA는 검증, Reviewer는 최종 diff 검토를 맡긴다. 서로 독립인 읽기 작업만 병렬 실행하고 모두 끝날 때까지 기다린 뒤 결과를 통합하라. 완료 조건이 거짓이면 증거를 반영해 계획을 갱신하고 다음 회차를 실행하라.
```

### OMX 장기 팀 실행

tmux pane, 공유 작업 상태, mailbox, 장기 실행 복구가 필요한 경우에만 사용한다.

```text
$team 3:executor "PRD와 테스트 명세에 따라 구현하고 한 lane은 검증만 담당하라"
```

또는 leader가 셸에서 다음을 실행할 수 있다.

```bash
omx team 3:executor "PRD와 테스트 명세에 따라 구현하고 검증하라"
```

실행 후 출력된 팀 이름을 사용한다.

```bash
omx team status <team-name> --json
omx team await <team-name> --timeout-ms 30000 --json
```

`pending=0`, `in_progress=0`, `failed=0`을 확인한 뒤에만 종료한다.

```bash
omx team shutdown <team-name>
```

현재 OMX는 팀 worker에 전용 worktree를 기본 사용한다. 이 저장소는 사용자 승인 없는 커밋을 금지하므로, 커밋·merge가 필요한 통합 단계는 자동으로 넘지 않는다. 승인 없는 완전 자동 로컬 반복이 목적이면 네이티브 팀의 단일 Implementer 방식을 우선한다.

### 완료 지속 루프와 QA 루프

계획이 이미 충분히 구체적이고 한 소유자가 완료까지 밀어야 하면 다음을 사용한다.

```text
$ralph "PRD와 테스트 명세를 모두 만족할 때까지 구현·검증"
```

특정 품질 게이트만 반복할 때는 다음처럼 사용한다.

```text
$ultraqa --tests
$ultraqa --build
$ultraqa --lint
$ultraqa --typecheck
```

`ultraqa`는 로컬 OMX 스킬 기준 최대 5회, 같은 실패 3회 반복 시 조기 중단한다. 이것은 제품 방향을 다시 정하는 계획 루프가 아니라 테스트→진단→수정 루프다.

상태를 보거나 실행 모드를 중단할 때는 다음을 사용한다.

```bash
omx status
omx cancel
```

## 비대화식·CI 자동화

공식 Codex CLI의 `codex exec`는 사람 입력 없이 끝나는 스크립트·CI 작업용이며 JSONL 출력과 세션 재개를 지원한다. [Codex CLI reference](https://developers.openai.com/codex/cli/reference)를 참고한다.

```bash
codex exec --json -C . "테스트 실패를 분석하고 수정하지 말고 원인만 보고하라"
codex exec resume --last "이제 승인된 수정만 구현하고 관련 테스트를 실행하라"
```

OMX 지침과 hook을 함께 로드하려면 `omx exec`를 쓴다.

```bash
omx exec --json "검증 명령을 실행하고 실패 원인을 구조화해 보고하라"
```

새 승인 요청을 표시할 수 없는 비대화식 실행에서는 승인이 필요한 동작이 실패한다. 따라서 장기 팀 빌드처럼 중간 권한 판단이 있을 수 있는 흐름은 대화형 `omx` 세션에서 운영하고, CI에서는 분석·테스트·보고처럼 경계가 좁은 작업을 맡긴다.

## 목표 프롬프트 템플릿

좋은 첫 입력은 구현 아이디어보다 판정 가능한 결과를 강조한다.

```text
목표:
- 누가 어떤 문제를 해결하는가

완료 조건:
- [ ] 사용자 관점 동작
- [ ] 오류/엣지 케이스
- [ ] 실행할 테스트·lint·typecheck·build
- [ ] 필요한 문서

제약:
- 변경하면 안 되는 범위
- 새 의존성 허용 여부
- 호환성·성능·보안 요구
- 커밋·배포 권한

비목표:
- 이번 목표에 포함하지 않는 것
```

“좋게 만들어라”처럼 판정 불가능한 목표는 반복 루프를 길게 만든다. “어떤 입력에서 어떤 출력/상태가 나와야 하고 어떤 명령이 통과해야 하는가”로 바꾼다.

## 문제 해결

- 스킬이 보이지 않음: 새 Codex 세션을 시작하고 `.agents/skills/iterative-delivery/SKILL.md` 존재를 확인한다.
- `omx team`이 시작되지 않음: `tmux -V`, `$TMUX`, `omx doctor --team`을 확인한다.
- `omx explore`가 Rust/cargo 오류로 실패함: 일반 Codex 탐색이나 `rg`로 폴백한다. 구현·테스트에는 원래 `omx explore`를 쓰지 않는다.
- 팀이 끝나지 않음: `omx team status <team>`과 mailbox/state를 먼저 확인하고, 실행 중인 worker에 바로 `shutdown`하지 않는다.
- 같은 테스트가 반복 실패함: 회차 기록에 원인을 고정하고 환경 오류인지 코드 오류인지 분리한 뒤 재계획한다.
- `.omx` 기록이 사라짐: `.omx`는 로컬 런타임 상태다. 중요한 결정은 `docs/goals/`에 남긴다.

## 공식 참고 자료

- [Codex 사용자 정의: AGENTS.md, 스킬, MCP, 서브에이전트](https://developers.openai.com/codex/concepts/customization)
- [Codex 서브에이전트와 사용자 정의 에이전트](https://developers.openai.com/codex/multi-agent)
- [Codex CLI 명령 참고서와 `codex exec`](https://developers.openai.com/codex/cli/reference)
- [Codex 설정 참고서](https://developers.openai.com/codex/config-reference)

OMX 명령은 이 프로젝트에 설치된 `omx --help`, `omx team --help`와 `~/.codex/skills/{ralplan,team,ralph,ultraqa}/SKILL.md`를 기준으로 정리했다. OMX 버전이 달라지면 공식 Codex 기능과 별개로 다시 확인한다.
