# 프로젝트 작업 상태

> 기준 문서: [PLAN.md](./PLAN.md)
> 마지막 업데이트: 2026-03-30

---

## 전체 진행률

| Phase | 내용 | 상태 | 진행률 |
|---|---|---|---|
| Phase 1 | 프로젝트 초기화 | ⚪ 대기 | 0 / 4 |
| Phase 2 | 계산 엔진 구현 | ⚪ 대기 | 0 / 7 |
| Phase 3 | 커스텀 컨트롤 구현 | ⚪ 대기 | 0 / 5 |
| Phase 4 | 메인 폼 조립 | ⚪ 대기 | 0 / 5 |
| Phase 5 | 메모리 & 히스토리 | ⚪ 대기 | 0 / 4 |
| Phase 6 | 마무리 및 테스트 | ⚪ 대기 | 0 / 6 |

**총 진행률: 0 / 31**

---

## 상태 범례

| 기호 | 상태 | 의미 |
|---|---|---|
| ⚪ | 대기 | 아직 시작하지 않음 |
| 🔵 | 진행중 | 현재 작업 중 |
| 🟡 | 리뷰 | 코드 리뷰/테스트 중 |
| 🟢 | 완료 | 작업 완료 |
| 🔴 | 블로킹 | 이슈로 인한 중단 |
| ⏸️ | 보류 | 일시 보류 |


---

## Phase 1 - 프로젝트 초기화

| # | 작업 | 상태 | 비고 |
|---|---|---|---|
| 1-1 | RAD Studio에서 VCL Application 프로젝트 생성 | ⚪ ||
| 1-2 | 저장 경로: `calculator_delphi/` | ⚪ ||
| 1-3 | 유닛 파일 5개 추가 및 uses 정리 | ⚪ |uCalcEngine, uCalcButton, uCalcDisplay, uMemoryManager, uHistoryManager |
| 1-4 | 폼 기본 속성 설정 | ⚪ |Caption, Color, Font, Constraints, KeyPreview |

---

## Phase 2 - 계산 엔진 구현

| # | 작업 | 상태 | 비고 |
|---|---|---|---|
| 2-1 | `uCalcEngine.pas` 상태 머신 골격 | ⚪ |csInputFirst / csInputSecond / csResult / csError |
| 2-2 | `InputDigit`, `InputOperator`, `Calculate` 구현 | ⚪ ||
| 2-3 | 반복 = 처리 (`FLastOperand`, `FLastOperator`) | ⚪ |3+4=== → 7→11→15 |
| 2-4 | 단항 연산 4종 구현 | ⚪ |reciprocal, square, sqrt, negate |
| 2-5 | `ApplyPercent` (맥락 퍼센트 포함) | ⚪ |100+10% → 100+10 |
| 2-6 | `FormatResult` (포맷팅) | ⚪ |천단위 쉼표, 후행 0 제거, 지수 표기 |
| 2-7 | 콘솔 앱으로 엔진 단독 테스트 | ⚪ ||

---

## Phase 3 - 커스텀 컨트롤 구현

| # | 작업 | 상태 | 비고 |
|---|---|---|---|
| 3-1 | `uCalcButton.pas` TCustomControl 서브클래싱 | ⚪ ||
| 3-2 | Paint 메서드: RoundRect + 텍스트 중앙 정렬 | ⚪ |CornerRadius=4 (RoundRect X3=Y3=8) |
| 3-3 | 마우스 호버/클릭 상태 처리 | ⚪ |CM_MOUSEENTER, CM_MOUSELEAVE |
| 3-4 | WM_ERASEBKGND 처리 (깜빡임 방지) | ⚪ |Message.Result := 1 |
| 3-5 | `uCalcDisplay.pas` 수식 + 숫자 이중 라인 | ⚪ |동적 폰트 크기 (47/35/26/20pt) |

---

## Phase 4 - 메인 폼 조립

| # | 작업 | 상태 | 비고 |
|---|---|---|---|
| 4-1 | `uMainForm.dfm` 패널 레이아웃 배치 | ⚪ |pnlTitleBar / pnlDisplay / pnlMemory / pnlButtons / pnlHistorySlide |
| 4-2 | `FormCreate`에서 버튼 동적 생성 | ⚪ |BUTTON_DEFS 배열 기반 (6행 × 4열) |
| 4-3 | 이벤트 연결 (버튼 → 엔진 → 디스플레이) | ⚪ |HandleButtonClick 구현 |
| 4-4 | `FormResize`에서 버튼 크기 동적 재배치 | ⚪ ||
| 4-5 | 키보드 단축키 (`FormKeyDown`) | ⚪ |KeyPreview=True 필수 |

---

## Phase 5 - 메모리 & 히스토리

| # | 작업 | 상태 | 비고 |
|---|---|---|---|
| 5-1 | `uMemoryManager.pas` 구현 | ⚪ |MS/MR/MC/M+/M-/Mv |
| 5-2 | `uHistoryManager.pas` 구현 | ⚪ |최대 50개 항목 |
| 5-3 | 히스토리 패널 슬라이드 (TTimer 기반) | ⚪ |우측 슬라이드 인/아웃 |
| 5-4 | 메모리 버튼 활성/비활성 연동 | ⚪ |MC/MR: HasMemory일 때만 활성 |

---

## Phase 6 - 마무리 및 테스트

| # | 작업 | 상태 | 비고 |
|---|---|---|---|
| 6-1 | 타이틀바 커스텀 (햄버거 메뉴, 히스토리 버튼) | ⚪ ||
| 6-2 | 반복 = 경계값 테스트 | ⚪ |`3+4=====` → 7→11→15→19→23 |
| 6-3 | 퍼센트 시나리오 전체 테스트 | ⚪ ||
| 6-4 | 오류 처리 확인 | ⚪ |0÷0, (-9)제곱근 |
| 6-5 | 폼 크기 조절 시 레이아웃 테스트 | ⚪ ||
| 6-6 | 키보드 단축키 전체 테스트 | ⚪ ||

---

## 생성 파일 현황

| 파일 | 상태 | 비고 |
|---|---|---|
| `calculator_delphi.dpr` | ⚪ |진입점 |
| `calculator_delphi.dproj` | ⚪ |RAD Studio 프로젝트 |
| `uMainForm.pas` | ⚪ |메인 폼 로직 |
| `uMainForm.dfm` | ⚪ |메인 폼 레이아웃 |
| `uCalcEngine.pas` | ⚪ |계산 엔진 (핵심) |
| `uCalcButton.pas` | ⚪ |커스텀 버튼 |
| `uCalcDisplay.pas` | ⚪ |커스텀 디스플레이 |
| `uMemoryManager.pas` | ⚪ |메모리 관리 |
| `uHistoryManager.pas` | ⚪ |히스토리 관리 |

---

## 이슈 / 메모

_(작업 중 발견된 이슈나 결정사항을 여기에 기록)_
