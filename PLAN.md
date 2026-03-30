# Windows 10 계산기 클론 구현 계획

> **기술 스택 변경:** Python + CustomTkinter → **Delphi RAD Studio 12.0 (VCL)**
> PC에 RAD Studio 12.0이 설치되어 있음을 확인하여 Windows 네이티브 UI로 변경

---

## 1. 기술 스택

**선정: Delphi RAD Studio 12.0 (VCL)**

| 항목 | Python + CustomTkinter | **Delphi RAD Studio 12.0** | PyQt5 | Electron |
|---|---|---|---|---|
| 설치 현황 | 이미 설치됨 | **이미 설치됨** | 미설치 | 미설치 |
| UI 품질 | 높음 (모던 UI) | **매우 높음 (네이티브)** | 매우 높음 | 매우 높음 |
| Windows 10 스타일 재현 | 가능 | **완전 네이티브** | 가능 | 가능 |
| 실행 파일 | .py (인터프리터 필요) | **단일 .exe** | .py | 별도 런타임 |
| 성능 | 보통 | **최고** | 보통 | 낮음 |

**설치 확인된 Delphi:**
- RAD Studio 12.0: `C:/Program Files (x86)/Embarcadero/RAD Studio/12.0`
- CodeGear 5.0 (레거시): `C:/Program Files (x86)/CodeGear/RAD Studio/5.0`
- 컴파일러: `dcc32.exe` (32bit), `dcc64.exe` (64bit) 모두 사용 가능

---

## 2. 프로젝트 구조

```
C:/_Project_Git/0000_AI_SAMPLE/
└── calculator_delphi/
    ├── calculator_delphi.dpr      # 진입점 (프로그램 시작)
    ├── calculator_delphi.dproj    # RAD Studio 프로젝트 파일
    ├── uMainForm.pas              # 메인 폼 로직
    ├── uMainForm.dfm              # 메인 폼 레이아웃 (VCL 디자이너)
    ├── uCalcEngine.pas            # 계산 엔진 (핵심 비즈니스 로직)
    ├── uCalcButton.pas            # 커스텀 버튼 컨트롤 (TCustomControl)
    ├── uCalcDisplay.pas           # 커스텀 디스플레이 컨트롤
    ├── uMemoryManager.pas         # 메모리 스택 관리
    ├── uHistoryManager.pas        # 계산 히스토리 관리
    └── res/
        └── calculator_delphi.res  # 아이콘 리소스
```

---

## 3. 핵심 설계

### 3-1. 버튼 구현: TCustomControl 서브클래싱

`TButton`/VCL Style로는 = 버튼만 파란색(`#0078D4`)으로 유지하는 것이 불가능하므로
`TCustomControl` + `Canvas.RoundRect`로 완전한 그리기 제어.

**버튼 종류 및 색상 (Delphi TColor = BGR 역순):**

| 종류 | 버튼 예시 | 배경색 | Delphi TColor |
|---|---|---|---|
| `bkNumber` | 0~9, . | `#FFFFFF` | `$00FFFFFF` |
| `bkOperator` | ÷ × − + | `#E8E8E8` | `$00E8E8E8` |
| `bkFunction` | %, CE, C, ⌫, ¹/x, x², ²√x, +/- | `#E8E8E8` | `$00E8E8E8` |
| `bkEquals` | = | `#0078D4` (파란색) | `$00D47800` |
| `bkMemory` | MC MR M+ M- MS Mv | `#F3F3F3` | `$00F3F3F3` |

> **주의:** Delphi `TColor`는 `$00BBGGRR` 형식 (RGB 역순)

**WM_ERASEBKGND 처리 필수** (깜빡임 방지):
```pascal
procedure TCalcButton.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;
```

---

### 3-2. 계산 엔진 상태 머신 (`uCalcEngine.pas`)

```
TCalcState:
  csInputFirst   → 첫 번째 피연산자 입력 중
  csInputSecond  → 두 번째 피연산자 입력 중
  csResult       → = 계산 완료 후
  csError        → 오류 (0으로 나누기, 음수 루트 등)
```

**주요 메서드:**

| 메서드 | 설명 |
|---|---|
| `InputDigit(D)` | 숫자 입력, 소수점 중복 방지, 최대 16자리 제한 |
| `InputOperator(Op)` | 연산자 입력, 연속 입력 시 교체, 중간 계산 처리 |
| `Calculate` | = 계산, 반복 = 처리 (FLastOperand 재사용) |
| `ApplyPercent` | %: Windows 특유 맥락 계산 |
| `ApplyReciprocal` | ¹/x |
| `ApplySquare` | x² |
| `ApplySqrt` | ²√x |
| `ApplyNegate` | +/- |
| `ClearEntry` | CE: 현재 입력만 삭제 |
| `ClearAll` | C: 전체 초기화 |
| `Backspace` | ⌫: 마지막 문자 삭제 |

---

### 3-3. 메모리 관리 (`uMemoryManager.pas`)

| 메서드 | 버튼 | 설명 |
|---|---|---|
| `MemoryStore(Value)` | MS | 스택에 Push |
| `MemoryRecall` | MR | 스택 Top 반환 |
| `MemoryClear` | MC | 전체 삭제 |
| `MemoryAdd(Value)` | M+ | Top += Value |
| `MemorySubtract(Value)` | M- | Top -= Value |
| `GetAll` | Mv | 전체 목록 반환 |

**버튼 활성/비활성 규칙:**
- MC, MR: `HasMemory = True`일 때만 활성화
- M+, M-, MS: 항상 활성화
- Mv: 메모리 값 2개 이상일 때 활성화

---

### 3-4. 디스플레이 (`uCalcDisplay.pas`)

```
┌─────────────────────────────────────┐
│  3 +                  (수식, 소형, 우측 정렬) │
│                                     │
│                          1,234      │
│               (주 숫자, 대형, 우측 정렬)     │
└─────────────────────────────────────┘
```

**동적 폰트 크기 (자리수 기준):**

| 자리수 | 폰트 크기 |
|---|---|
| 1 ~ 6 자리 | 47pt |
| 7 ~ 9 자리 | 35pt |
| 10 ~ 12 자리 | 26pt |
| 13자리 이상 | 20pt |

---

### 3-5. 메인 폼 레이아웃 (`uMainForm`)

```
TMainForm (BorderStyle=bsSizeable, MinWidth=260, MinHeight=460)
├── pnlTitleBar     Align=alTop, Height=48   (≡ 햄버거 | "표준" | ↺ 히스토리)
├── pnlDisplay      Align=alTop, Height=120  (TCalcDisplay)
├── pnlMemory       Align=alTop, Height=44   (MC MR M+ M- MS Mv)
├── pnlButtons      Align=alClient           (6행 × 4열 버튼 그리드)
└── pnlHistorySlide Align=alRight, Width=0   (슬라이드 히스토리 패널)
```

버튼은 `FormCreate`에서 `BUTTON_DEFS` 배열 기반으로 동적 생성.
`FormResize` 이벤트에서 버튼 크기/위치 재계산.

---

## 4. Windows 계산기 특유 동작

### 반복 = 처리
```
3 + 4 = = =  →  7 → 11 → 15  (FLastOperand=4 재사용)
```

### 연산자 교체
```
5 + (×으로 변경)  →  수식 "5 ×"로 갱신, 계산 없이 교체
```

### 퍼센트 동작
```
100 + 10%  →  100 + 10   (10% of 100 = 10)
50  × 20%  →  50  × 10   (20% of 50  = 10)
단독 5%    →  0.05
```

### 숫자 포맷팅
- 정수: `7.0` → `7` (후행 0 제거)
- 천단위 쉼표: `1234567` → `1,234,567`
- 오버플로우: 지수 표기 (`1.23e+20`)
- 최대 입력: 16자리 제한

> **FormatSettings 고정 필수** (한국 Windows 로케일 충돌 방지):
> ```pascal
> FormatSettings.DecimalSeparator  := '.';
> FormatSettings.ThousandSeparator := ',';
> ```

---

## 5. 키보드 단축키

| 키 | 동작 |
|---|---|
| `0` ~ `9`, `.` | 숫자 입력 |
| `+`, `-`, `*`, `/` | 연산자 |
| `Enter` | = 계산 |
| `Escape` | C (전체 초기화) |
| `Delete` | CE |
| `Backspace` | ⌫ |
| `%` | % |
| `F9` | +/- |
| `r` | ¹/x |
| `@` | ²√x |
| `q` | x² |

`KeyPreview := True` 폼에 설정 필수.

---

## 6. 단계별 구현 순서

### Phase 1 - 프로젝트 초기화
- [ ] RAD Studio에서 VCL Application 프로젝트 생성
- [ ] 저장 경로: `C:/_Project_Git/0000_AI_SAMPLE/calculator_delphi/`
- [ ] 유닛 파일 5개 추가 및 uses 정리
- [ ] 폼 기본 속성 설정 (Caption, Color, Font, Constraints, KeyPreview)

### Phase 2 - 계산 엔진 구현 (핵심)
- [ ] `uCalcEngine.pas` - 상태 머신 골격
- [ ] `InputDigit`, `InputOperator`, `Calculate` 구현
- [ ] 반복 = 처리 (`FLastOperand`, `FLastOperator`)
- [ ] 단항 연산 4종 (reciprocal, square, sqrt, negate)
- [ ] `ApplyPercent` (맥락 퍼센트 포함)
- [ ] `FormatResult` (천단위 쉼표, 후행 0 제거, 지수)
- [ ] 콘솔 앱으로 엔진 단독 테스트

### Phase 3 - 커스텀 컨트롤 구현
- [ ] `uCalcButton.pas` - TCustomControl 서브클래싱
- [ ] Paint: RoundRect + 텍스트 중앙 정렬
- [ ] 마우스 호버/클릭 상태 처리 (CM_MOUSEENTER, CM_MOUSELEAVE)
- [ ] WM_ERASEBKGND 처리 (깜빡임 방지)
- [ ] `uCalcDisplay.pas` - 수식 + 숫자 이중 라인 표시

### Phase 4 - 메인 폼 조립
- [ ] `uMainForm.dfm` 패널 레이아웃 배치
- [ ] `FormCreate`에서 버튼 동적 생성 (BUTTON_DEFS 배열)
- [ ] 이벤트 연결: `HandleButtonClick` → 엔진 → 디스플레이 갱신
- [ ] `FormResize`에서 버튼 크기 동적 재배치
- [ ] 키보드 단축키 (`FormKeyDown`)

### Phase 5 - 메모리 & 히스토리
- [ ] `uMemoryManager.pas` 구현
- [ ] `uHistoryManager.pas` 구현
- [ ] 히스토리 패널 슬라이드 (TTimer 기반)
- [ ] 메모리 버튼 활성/비활성 연동

### Phase 6 - 마무리 및 테스트
- [ ] 타이틀바 커스텀 (햄버거 메뉴, 히스토리 버튼)
- [ ] 반복 = 경계값 테스트 (`3+4=====`)
- [ ] 퍼센트 시나리오 전체 테스트
- [ ] 0으로 나누기, 음수 제곱근 오류 처리 확인
- [ ] 폼 크기 조절 시 레이아웃 테스트
- [ ] 키보드 단축키 전체 테스트

---

## 7. 빌드 및 실행

```bat
REM 환경 변수 설정
call "C:/Program Files (x86)/Embarcadero/RAD Studio/12.0/bin/rsvars.bat"

REM 빌드
msbuild calculator_delphi.dproj /t:Build /p:Config=Release

REM 실행
Win32\Release\calculator_delphi.exe
```
