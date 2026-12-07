# 변경 기록

패키지(SOUL·스킬·스크립트)의 주요 변경. 날짜는 한국 시간.

## 2026-12-07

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
