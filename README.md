# Codex 반복 전달 워크플로 스캐폴드

이 저장소는 Codex CLI와 oh-my-codex(OMX)로 목표를 계획하고, 역할별 에이전트가 구현·검증한 뒤, 남은 차이를 근거로 다시 계획하는 작업 방식을 실험하고 재사용하기 위한 스캐폴드다.

## 빠른 시작

Codex CLI와 OMX가 설치된 상태에서 다음처럼 실행한다. tmux는 장기 OMX Team을 사용할 때만 필수다.

```bash
bash scripts/start-iterative-delivery.sh \
  "사용자가 CSV를 올리면 열을 검증하고 요약 보고서를 만드는 CLI를 완성한다. 완료 조건: 단위 테스트와 lint 통과, README 사용 예시 포함"
```

직접 시작하려면 프로젝트 루트에서 `omx`를 실행한 뒤 다음 스킬을 호출한다.

```text
$iterative-delivery "목표, 완료 조건, 제약을 여기에 작성"
```

새로 추가된 프로젝트 스킬을 이미 열려 있는 Codex 세션에서 찾지 못하면 세션을 한 번 다시 시작한다.

## 문서

- [반복 전달 실전 사용법](docs/codex-iterative-delivery-usage.md)
- [Codex CLI 반복 전달 운영 가이드](docs/codex-iterative-delivery.md)
- [스캐폴딩 개념과 적용 기준](docs/scaffolding.md)

## 현재 구성

- `AGENTS.md`: 저장소 전체 작업 규칙과 검증·Git 정책
- `.codex/agents/`: Architect, Implementer, Reviewer, QA 역할 정의
- `.codex/config.toml`: 네이티브 서브에이전트 동시성·깊이 제한
- `.agents/skills/iterative-delivery/`: 목표→계획→구현→검증→재계획 워크플로
- `scripts/start-iterative-delivery.sh`: 위 워크플로를 시작하는 권장 진입점
- `scripts/start-codex-team.sh`: 여러 독립 Codex 창을 수동으로 관찰·지휘하는 대안

`.omx/`는 실행 상태와 임시 계획을 담는 로컬 디렉터리로 사용한다. 현재 저장소에는 과거에 추가된 `.omx/state/leader-runtime-activity.json` 한 파일이 아직 추적 중이며, `.git/info/exclude`는 이미 추적 중인 파일을 해제하지 않는다. 이 파일의 추적 해제는 별도 승인·커밋으로 처리하고, 장기 보존할 목표와 회차 기록은 `docs/goals/` 아래에 둔다.
