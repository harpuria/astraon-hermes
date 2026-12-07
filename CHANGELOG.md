# 변경 기록

패키지(SOUL·스킬·스크립트)의 주요 변경. 날짜는 한국 시간.

## 2026-12-07

- 토큰·구독 한도 절감: `tech-qa`를 코딩 CLI 없이 100% Hermes 내부 실행으로 전환해 Codex·Claude Code 구독 한도와 번들 스킬(~3K 토큰)을 모두 절약(`approvals.deny` 안전장치 추가), 코드 변경이 없는 사운드·문구·에셋 동기화 및 데이터 전용 `규모: 작음` 카드는 CLI 호출과 중복 `[검증]` 카드 생략(5번째 빌드마다 전체 검증 유지), Producer 완료 알림 빠른 경로(`kanban-notices` — 중간 체인·통과 검증 카드에서 대형 스킬 로드·중복 조회 생략), `art-director` 정적 에셋 묶음 미리보기 검수
- 파이프라인·점검 보강: 무인 모드(`컨셉은 네가 골라`) 스타일 자율 선택 시 `앵커 확정:` 기록 보장, 다른 PC 클론 시 `raw/` 원본이 없어도 기존 가공 에셋 보존, `play_web.command` 4180 포트 충돌 시 빈 포트 자동 선택, `astraon-recover`의 `retained by owner` 고착 카드 3회 조기 알림, `./astraon check`에 전역·프로필 Kanban 및 `engineer`·`tech-qa` 안전장치 점검 추가
- `docs/guide.md` 정본 전환 및 SOUL·스킬·스크립트 기준 전면 동기화(Mermaid 흐름도 2종·코딩 CLI·Node·Discord 체크리스트 내장, `dispatch_profiles` 워커 8개 고정)
- Engineer 사용량 절감: 작은 카드(`규모: 작음`)는 Sonnet / Terra로 코딩하거나 데이터만 직접 수정, 긴 출력은 로그 파일로 보내고 끝부분만 확인, 압축 뒤 카드·git·DEVLOG 다시 읽기
- 화면이 바뀐 카드는 Engineer가 보고 전에 Chromium 브라우저 검사 통과 (`e2e_pre`), 브라우저 테스트는 상태 대기 방식
- 기획 봇(systems-designer·writer·game-designer): 기존 파일은 `patch`로만 고치고, CSV 행은 끝에 추가, 순서는 `order` 열로
- tech-qa·Engineer: 긴 작업은 최대 10분 간격으로 확인
- art-director: 색 변형은 `recolor`, 대기 동작은 `breathe`, 프레임은 한 장 미리보기로 검수
- 코딩 모델을 Engineer 모델과 분리: Claude → Claude Code Opus, GPT → Codex GPT Sol (모두 medium)
- art-director·writer·systems-designer SOUL에 불확실·반대 의견 처리 추가

## 2026-12-04

- 멈춘 작업 자동 재개: `astraon-recover`(일시 오류로 막힌 카드 재시작), `astraon-idle`(밀린 결재·보고 처리)
- Producer: 밀린 일은 보고하지 않고 처리, 자기 앞으로 카드를 만들지 않음
- `./astraon setup`이 Git 작성자를 묻고 Playwright 브라우저를 설치 (`./astraon browsers`)
- 환경 점검 SKIP 기준 정리, Codex `--skip-git-repo-check`
- `forms/` 양식 추가
