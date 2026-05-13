# Project Instructions for Codex Team

## Project Goal
- 이 저장소의 목표, 도메인, 핵심 기능을 먼저 파악한 뒤 작업한다.
- 요구사항이 불분명하면 구현보다 조사와 계획을 우선한다.

## Team Workflow
- Lead Codex가 작업을 분해하고 agent별 역할을 배정한다.
- Architect, Reviewer, QA는 기본적으로 read-only 역할이다.
- Implementer만 코드 변경을 수행한다.
- 여러 agent가 동시에 같은 파일을 수정하지 않는다.
- 코드 변경 전에는 의도와 변경 범위를 요약한다.
- 코드 변경 후에는 `/diff` 기준으로 변경 내용을 검토한다.

## Git Rules
- 작업 시작 전 `git status`를 확인한다.
- 관련 없는 파일은 수정하지 않는다.
- 커밋은 사용자의 승인 후에만 만든다.
- 커밋 메시지는 `type: summary` 형식을 사용한다. 예: `fix: handle empty input`.

## Verification
- 가능한 경우 테스트, lint, typecheck 중 관련 검증을 실행한다.
- 검증을 실행하지 못한 경우 이유와 대체 확인 방법을 보고한다.
