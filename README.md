# miles-dev-skills

로봇·임베디드·웹·앱 개발 작업에 특화된 개인용 Claude Code 스킬/플러그인 모음입니다.
전세계 개발자들이 가장 많이 쓰는 스킬·플러그인 상위 100개 리서치(→ [REFERENCES.md](REFERENCES.md))를
기반으로, 검증된 패턴만 추려 14개 스킬과 1개 서브에이전트로 작성했습니다.
멀티 에이전트 오케스트레이션은 [oh-my-claudecode](https://github.com/Yeachan-Heo/oh-my-claudecode)(OMC, MIT) 위에서 동작하며,
miles-dev-skills는 OMC가 모르는 **하드웨어 안전 규칙**과 도메인 스킬을 그 위에 얹습니다.

## 포함된 스킬

| 스킬 | 분야 | 트리거 상황 |
|---|---|---|
| `honest-reporting` | 공통(전 분야) | 모든 답변 — 확인/추정/모름 구분, 근거 없는 단정·무조건 동의 금지 |
| `ros2-dev` | 로보틱스 | ROS 2 노드/launch/QoS/Nav2/micro-ROS 작업 시 |
| `embedded-firmware` | 임베디드 | STM32/ESP32/nRF 펌웨어, ISR, RTOS, 드라이버 작성 시 |
| `platformio-arduino` | 임베디드 | platformio.ini, .ino, Arduino 프레임워크 프로토타이핑 시 |
| `hw-debug` | 하드웨어 | UART/I2C/SPI/CAN/BLE 통신 불량, SWD 디버깅 시 |
| `web-frontend` | 웹 | React/Next.js UI, 실시간 로봇 대시보드 개발 시 |
| `api-backend` | 웹/서버 | FastAPI/Node API, 텔레메트리 수집, 로봇 관제 백엔드 시 |
| `flutter-app` | 앱 | Flutter 앱, BLE/WiFi 로봇 컨트롤러 앱 개발 시 |
| `robot-hmi-design` | UI/HMI | 운영자 UI, 로봇 대시보드, 텔레옵 콘솔, 펜던트, E-stop UI 설계·리뷰 시 |
| `kicad-pcb` | 하드웨어(설계) | KiCad 회로도/PCB 설계·리뷰, ERC/DRC, BOM·풋프린트 확인, 거버 출력 시 |
| `robot-deploy` | 배포 | Docker/ROS 배포, 펌웨어 CI, OTA 업데이트 설계 시 |
| `agent-orchestration` | 공통(워크플로) | 여러 파일·영역에 걸친 작업 — Fable이 OMC 워크플로·에이전트를 골라 위임하고, 하드웨어 안전 규칙 적용·검증 |
| `orchestration-monitor` | 모니터링 | "모니터 띄워줘" — 모델·서브에이전트 작업 현황과 토큰 사용량 GUI (cmux 분할창/브라우저) |
| `orchestration-setup` | 셋업 | 새 PC에서 miles + OMC 플러그인, OMC HUD, 기본 모델(Fable), 전역 CLAUDE.md를 한 번에 셋업 |

## 스킬별 사용 예제

각 스킬을 어떤 요청에서 쓰는지, 그때 Claude가 무엇을 하는지 정리했습니다.

### `honest-reporting`
> 예: "이 보드 UART 115200으로 맞아?" (설명 기반 자동 호출 — 다른 저장소에서는 이 스킬이 호출될 때만 적용, 이 저장소에서는 루트 CLAUDE.md §0으로 상시 적용)

→ 사실 주장마다 **확인함 / 추정 / 모름**을 붙이고, 실행하지 않은 빌드·테스트는 "미검증"으로 씁니다.

### `ros2-dev`
> 예: "카메라 노드를 만들고 launch 파일에 넣어줘. 이미지 토픽은 센서용 QoS로."

→ `ROS_DISTRO`나 `package.xml`로 배포판을 먼저 확인하고, `ros2 pkg create`로 패키지를 만듭니다. 센서 스트림은 `SensorDataQoS`, launch 값은 `DeclareLaunchArgument`로 둡니다.

### `embedded-firmware`
> 예: "STM32에서 UART 수신을 DMA로 받고 ISR에서 링버퍼에 넣는 코드 짜줘."

→ MCU·클럭·RAM 가정을 먼저 밝히고, ISR은 플래그/큐 저장만 하며 공유 변수는 `volatile`로 선언합니다. 빌드는 호스트에서만 확인하고, 타이밍은 보드에서 로직 애널라이저로 측정해야 하므로 **보드 미검증**으로 보고합니다.

### `platformio-arduino`
> 예: "ESP32에서 센서값을 읽어 MQTT로 보내는 스케치 만들어줘. 환경 이름은 esp32dev."

→ `platformio.ini`에 `[env]` 공통 설정과 `[env:esp32dev]`를 두고, 라이브러리는 `@^x.y`로 고정합니다. `delay()` 대신 `millis()` 비차단 타이머를 쓰고, 빌드는 `pio run -e esp32dev`로 확인합니다. 업로드(`-t upload`)는 사용자 승인 후 메인 세션에서 합니다.

### `hw-debug`
> 예: "I2C 센서가 주소 스캔에 안 잡혀. 전원은 들어와 있어."

→ 전원 → 클럭 → 전기 → 프로토콜 → 로직 순서로 계층을 좁힙니다. 풀업 저항(2.2k–10k), SDA/SCL 교차 여부를 먼저 보고, 결과는 "증상 → 격리한 계층 → 근거 → 유력 원인 → 다음 테스트" 형식으로 씁니다.

### `web-frontend`
> 예: "관절 상태를 보여주는 Next.js 대시보드 만들어줘. 데이터는 WebSocket으로 받아."

→ 기존 `package.json` 스택을 먼저 따르고, 없으면 Next.js App Router + TypeScript strict + Tailwind를 씁니다. WebSocket 연결은 Provider 한 곳에 두고 지수 백오프 재연결과 연결 상태 표시를 넣으며, 고빈도 데이터는 10–15 Hz로 묶어 그립니다.

### `api-backend`
> 예: "로봇 이동 명령 API 만들어줘. 네트워크 재시도로 두 번 실행되면 안 돼."

→ FastAPI + Pydantic v2로 `/api/v1/...` 라우트를 만들고, 물리 동작 명령에는 idempotency key를 둡니다. 명령은 `pending → sent → acked → done/failed/timeout` 생명주기로 저장하며, 타임아웃과 재조정 경로를 포함합니다.

### `flutter-app`
> 예: "BLE로 로봇 컨트롤러에 연결하는 화면 만들어줘. 끊기면 자동 재연결해."

→ Riverpod provider로 연결 상태(scanning → connecting → discovering → ready → lost)를 노출하고, 백오프 재연결과 Android 12+ `BLUETOOTH_SCAN/CONNECT` 권한을 설정합니다. 화면은 `AsyncValue`의 loading/error/data 세 상태를 모두 처리합니다.

### `robot-hmi-design`
> 예: "태블릿용 로봇 텔레옵 화면 설계해줘. 장갑 끼고 한 손으로 써야 해."

→ 정지 버튼을 모든 화면의 고정 위치에 가장 크게 두고(확인 없이 한 번에 전송, 로봇 응답 전까지 "정지 요청 중" 표시), 로봇 모드를 텍스트로 항상 보여줍니다. 지령값과 실제값, 지연 시간, 데이터 수신 시각을 따로 표시하고, 홀드형 deadman을 놓으면 정지하게 하며 로봇 측 워치독을 요구합니다. 일반 디자인 작업은 `design-skills:*`·`frontend-design`에, 구현은 `web-frontend`/`flutter-app`에 넘깁니다.

### `kicad-pcb`
> 예: "모터 드라이버 보드 발주 전에 KiCad 파일 리뷰해줘. 전원 입력은 배터리 직결이야."

→ `kicad-cli sch erc` → `kicad-cli pcb drc --schematic-parity` → BOM·풋프린트 핀 매핑 확인 → 거버/드릴/좌표 파일 출력 순서로 진행합니다. 역극성 보호, 전류 루프·켈빈 센싱, 게이트 드라이버 배치, CAN/RS-485 종단·ESD, 커넥터 키잉, 테스트 포인트, E-stop 회로 분리를 체크리스트로 보고, 수치 한계는 데이터시트·제조사 공정 능력 기준으로만 씁니다. 결과는 **설계 검토만, 실측 미검증**으로 보고하며, 제조사 업로드·부품 주문은 사용자 승인 후 메인 세션에서 합니다.

### `robot-deploy`
> 예: "ROS 2 노드를 Docker로 묶고 로봇 두 대에 단계적으로 배포하는 계획 짜줘."

→ `ros:<distro>-ros-base` 기반 멀티 스테이지 빌드와 필요한 장치만 매핑한 `docker compose` 구성을 제안합니다. 배포 순서는 bench → 카나리 로봇 1대 → 전체이며, 실제 배포는 사용자 승인 후 메인 세션에서 합니다.

### `agent-orchestration`
> 예: "모터 온도를 펌웨어에서 읽어 웹 대시보드에 표시해줘." (여러 영역에 걸친 작업 시 설명 기반 자동 호출)

→ `ralplan`으로 계획을 세우고 `/team`이나 `executor`(`model: opus`)에 구현을 맡깁니다. 펌웨어 변경은 `hw-safety-reviewer` 검토를 거친 뒤 보고하고, 플래시는 사용자 승인 후 메인 세션에서만 합니다.

### `orchestration-monitor`
> 예: "모니터 띄워줘"

→ 로컬 서버(`http://127.0.0.1:8765/`)를 띄우고 모델별 토큰 사용량과 서브에이전트 상태를 3초마다 갱신합니다. Claude가 스킬 디렉터리의 `monitor.py`를 `--launch`로 실행합니다(Windows에서는 `python3` 대신 `py -3`). 일회성 확인이면 `--dump`로 JSON만 출력할 수 있습니다.

### `orchestration-setup`
> 예: "SETUP.md 읽고 셋업해줘"

→ 각 단계를 먼저 확인하고 이미 된 단계는 건너뜁니다. `settings.json`과 `CLAUDE.md`는 수정 전에 `.bak-<날짜>`로 백업하고, 기본 모델을 `fable`로 맞춘 뒤 전역 CLAUDE.md에 miles 오버레이를 추가합니다. 적용은 새 Claude Code 세션부터입니다.

### `hw-safety-reviewer` (에이전트)
> 예: "방금 바꾼 모터 정지 ISR 코드 hw-safety-reviewer로 검토해줘."

→ 읽기 전용 Opus 에이전트가 `SAFE TO PROCEED / FIX BEFORE ON-TARGET TEST / BLOCK` 중 하나의 판정과 `path:line` 근거(CONFIRMED/PLAUSIBLE)를 냅니다. 보드에서만 확인할 수 있는 항목 목록도 함께 나오며, 수정하거나 장치에 명령을 보내지는 않습니다.

## 스킬 명령어 모음

이 셋업에서 쓸 수 있는 스킬을 호출하는 방법을 한곳에 모았습니다. 아래 표의 설명은 각 `SKILL.md` frontmatter의 `description`을 요약한 것이며, 설치 방법·주의점은 [연동 외부 플러그인](#연동-외부-플러그인-companion)을 참고하세요.

### 호출 규칙

- **플러그인 스킬:** `/<플러그인>:<스킬>` — 예: `/miles-dev-skills:hw-debug`
- **개인 스킬**(`~/.claude/skills`에 복사한 것): 접두사 없이 `/<스킬>` — 예: `/anatomy`, `/remotion-create`
- **자연어 호출:** 요청이 스킬 `description`과 맞으면 Claude가 스킬을 자동으로 불러오므로 슬래시 없이 말해도 됩니다.
- **에이전트**(`hw-safety-reviewer`)는 슬래시 명령이 아니라 서브에이전트입니다. "hw-safety-reviewer로 검토해줘"처럼 요청합니다.

### OMC 키워드 트리거

| 입력 | 실행되는 것 |
|---|---|
| "autopilot" | `autopilot` |
| "ralplan" | `ralplan` |
| "deep interview" | `deep-interview` |
| "deslop" / "anti-slop" | `ai-slop-cleaner` |
| "tdd" | TDD 모드 |
| "deepsearch" | 코드베이스 검색 |
| "ultrathink" | 깊은 추론 |
| "cancelomc" | 실행 중인 OMC 모드 취소 |
| `/team` | 팀 오케스트레이션 (명시 호출) |
| "모니터 띄워줘" | `orchestration-monitor` |
| "SETUP.md 읽고 셋업해줘" | `orchestration-setup` |

### 상황별 추천 명령

| 상황 | 명령 |
|---|---|
| 요구사항이 모호하다 | `/oh-my-claudecode:deep-interview` |
| 계획을 세우고 싶다 | `/oh-my-claudecode:ralplan` |
| 승인된 계획을 구현한다 | `/oh-my-claudecode:execute` |
| 펌웨어·드라이버 변경을 리뷰한다 | "hw-safety-reviewer로 검토해줘" |
| 보드 통신이 안 된다 | `/miles-dev-skills:hw-debug` |
| 지난 작업을 기억에서 찾는다 | `/claude-mem:mem-search` |
| UI 팔레트·폰트를 고른다 | `/ui-ux-pro-max:ui-ux-pro-max` |
| 설명용 그림이 필요하다 | `/anatomy` |
| 영상을 만든다 | `/remotion-create` |
| 랜딩페이지 카피를 쓴다 | `/marketing-skills:copywriting` |
| 실행 중인 모드를 멈춘다 | `/oh-my-claudecode:cancel` |

### miles-dev-skills (`/miles-dev-skills:<스킬>`)

| 명령 | 설명 |
|---|---|
| `/miles-dev-skills:honest-reporting` | 확인/추정/모름 구분, 근거 없는 단정·무조건 동의 금지 |
| `/miles-dev-skills:ros2-dev` | ROS 2 패키지·노드·launch·QoS·TF2·Nav2·micro-ROS |
| `/miles-dev-skills:embedded-firmware` | STM32/ESP32/nRF/Cortex-M 펌웨어, ISR, DMA, RTOS |
| `/miles-dev-skills:platformio-arduino` | PlatformIO/Arduino 빠른 프로토타이핑 |
| `/miles-dev-skills:hw-debug` | UART/I2C/SPI/CAN/BLE/SWD 통신·하드웨어 디버깅 |
| `/miles-dev-skills:web-frontend` | React/Next.js/TypeScript, 로봇 대시보드 |
| `/miles-dev-skills:api-backend` | FastAPI/Node API, REST·WebSocket, 텔레메트리 |
| `/miles-dev-skills:flutter-app` | Flutter/Dart 앱, BLE 로봇 컨트롤러 |
| `/miles-dev-skills:robot-hmi-design` | 로봇·기계 운영자 UI(HMI), E-stop·알람 표시 규칙 |
| `/miles-dev-skills:kicad-pcb` | KiCad 회로도/PCB 설계·리뷰, ERC/DRC |
| `/miles-dev-skills:robot-deploy` | Docker/ROS 배포, OTA, 펌웨어 CI/CD |
| `/miles-dev-skills:agent-orchestration` | 여러 단계 작업의 모델·에이전트 위임 규칙 (멀티 스텝 세션 시작 시 로드) |
| `/miles-dev-skills:orchestration-monitor` | 모델·서브에이전트 현황과 토큰 사용량 GUI ("모니터 띄워줘") |
| `/miles-dev-skills:orchestration-setup` | 새 PC에서 miles + OMC 셋업 ("SETUP.md 읽고 셋업해줘") |
| `miles-dev-skills:hw-safety-reviewer` (에이전트) | 하드웨어 안전 리뷰(읽기 전용, Opus) — "hw-safety-reviewer로 검토해줘" |

### oh-my-claudecode (`/oh-my-claudecode:<스킬>`)

| 명령 | 설명 |
|---|---|
| `/oh-my-claudecode:plan` | 선택적 인터뷰가 있는 전략 계획 |
| `/oh-my-claudecode:ralplan` | 합의 기반 계획 진입점, 모호한 ralph/autopilot/team 요청을 실행 전에 걸러냄 |
| `/oh-my-claudecode:deep-interview` | 소크라테스식 심층 인터뷰, 모호성 수치가 낮아져야 실행 승인 |
| `/oh-my-claudecode:execute` | 승인된 작업을 검증된 코드까지 진행 |
| `/oh-my-claudecode:team` | 공유 작업 목록으로 에이전트 N개가 협업 |
| `/oh-my-claudecode:autopilot` | 아이디어에서 동작하는 코드까지 완전 자율 실행 |
| `/oh-my-claudecode:ralph` | 작업이 끝날 때까지 도는 루프 + 검증 리뷰어 |
| `/oh-my-claudecode:ultragoal` | `.omc/ultragoal`에 계획·원장을 남기는 지속형 다중 목표 워크플로 |
| `/oh-my-claudecode:review` | 끝난 작업의 결함·위험·단순화 여지 평가 |
| `/oh-my-claudecode:verify` | 완료를 주장하기 전에 변경이 실제로 동작하는지 검증 |
| `/oh-my-claudecode:trace` | 경쟁 가설로 원인을 추적하는 증거 기반 트레이싱 |
| `/oh-my-claudecode:debug` | 로그·트레이스·상태로 현재 OMC 세션/저장소 상태 진단 |
| `/oh-my-claudecode:research` | 열린 질문을 조사해 출처가 있는 결과 반환 |
| `/oh-my-claudecode:external-context` | 병렬 document-specialist로 외부 웹·문서 조회 |
| `/oh-my-claudecode:tdd` | 합의된 경계에서 테스트 먼저, red/green 한 사이클씩 |
| `/oh-my-claudecode:ai-slop-cleaner` | AI가 만든 군더더기 코드를 삭제 우선으로 정리 |
| `/oh-my-claudecode:cancel` | 실행 중인 OMC 모드(autopilot/ralph/ultragoal/team 등) 취소·정리 |
| `/oh-my-claudecode:hud` | HUD(상태줄) 레이아웃·프리셋 설정 |
| `/oh-my-claudecode:omc-setup` | OMC 설치·갱신 |
| `/oh-my-claudecode:omc-doctor` | OMC 설치 문제 진단·수정 |
| `/oh-my-claudecode:wiki` | 세션 간 쌓이는 마크다운 지식 베이스 — **이 셋업에서는 claude-mem 사용** |
| `/oh-my-claudecode:remember` | 프로젝트 지식을 어디에 둘지 정리 — **이 셋업에서는 claude-mem 사용** |
| `/oh-my-claudecode:deepinit` | 계층형 AGENTS.md로 코드베이스 심층 초기화 |
| `/oh-my-claudecode:visual-verdict` | 스크린샷과 기준 이미지를 비교하는 시각 QA 판정 |
| `/oh-my-claudecode:skillify` | 세션의 반복 워크플로를 스킬 초안으로 변환 |

### claude-mem (`/claude-mem:<스킬>`)

세션 간 영구 메모리와 to-do/작업 상태를 담당합니다. 이 셋업의 메모리 저장소는 claude-mem 하나입니다.

<details><summary>사용자용 스킬 26종</summary>

| 명령 | 설명 |
|---|---|
| `/claude-mem:mem-search` | 영구 메모리 검색 (search → timeline → get_observations 3단계) |
| `/claude-mem:smart-explore` | tree-sitter AST로 토큰을 아끼는 구조 기반 코드 검색 |
| `/claude-mem:knowledge-agent` | 관찰 기록으로 질의 가능한 지식 베이스 구성 |
| `/claude-mem:make-plan` | 문서 조사가 포함된 단계별 구현 계획 작성 |
| `/claude-mem:do` | 서브에이전트로 단계별 계획 실행 (`make-plan` 결과용) |
| `/claude-mem:handoff` | 새 세션이 이어받을 `HANDOFF.md` 생성 |
| `/claude-mem:timeline-report` | 프로젝트 전체 개발 이력을 "Journey Into [Project]" 보고서로 작성 |
| `/claude-mem:standup` | worktree/브랜치/PR을 비교해 통합 계획을 만드는 읽기 전용 스탠드업 |
| `/claude-mem:weekly-digests` | 전체 타임라인을 주 단위 서술 요약으로 생성 |
| `/claude-mem:learn-codebase` | 소스 파일을 전부 읽어 코드베이스 파악 |
| `/claude-mem:how-it-works` | claude-mem의 관찰 수집·주입·데이터 위치 설명 |
| `/claude-mem:cloud-sync` | cmem.ai Pro 클라우드 동기화 설정·확인 |
| `/claude-mem:backup-setup` | 로컬 DB 스냅샷 백업 설정·확인·복원 |
| `/claude-mem:agent-cost-report` | 기간별 에이전트 비용 보고서 (기본 최근 7일, Claude Code 기록의 토큰을 OpenRouter 정가로 추정, HTML/PDF) |
| `/claude-mem:request-progress` | 최근 대화를 요청 단위로 묶어 진행 상황 정리 |
| `/claude-mem:pathfinder` | 코드베이스를 기능별 플로차트로 그리고 중복 관심사·통합 구조 제안 |
| `/claude-mem:what-the` | 기술적인 대상을 평이한 말로 풀어 설명 |
| `/claude-mem:babysit` | PR 리뷰·CI가 머지 가능해질 때까지 감시 |
| `/claude-mem:oh-my-issues` | GitHub 이슈 백로그를 근본 원인별로 묶어 정리 |
| `/claude-mem:owner-goals` | 사용자가 직접 쓴 프롬프트에서 목표를 영역별로 정리 |
| `/claude-mem:design-is` | Dieter Rams의 좋은 디자인 10원칙으로 디자인 감사 |
| `/claude-mem:wowerpoint` | 문서 하나를 슬라이드 덱으로 변환 |
| `/claude-mem:screenpipe` | Screenpipe가 기록한 화면·음성 이력 검색, 선택 저장 |
| `/claude-mem:mode-creator` | 커스텀 claude-mem 모드 생성·설치·검증 |
| `/claude-mem:childhood` | 배포 후 릴리스(패키지·프로덕션·늦은 CI)를 지켜봄 |
| `/claude-mem:ccs-align` | CCS Align 시트의 시간별 점검 사이클 실행 |

</details>

- **유지보수용(일반 사용 안 함):** `build`, `build-and-release`, `release`, `version-bump`
- **MCP 도구:** `search`, `timeline`, `get_observations`, `save_memory`, `work_state_write`, `work_state_read`, `smart_search`, `smart_outline`, `smart_unfold`
- **CLI:** 진단 `npx claude-mem doctor`

### superpowers (개인 스킬, 접두사 없음)

| 명령 | 설명 |
|---|---|
| `/brainstorming` | 새 기능·컴포넌트 등 창작 작업 전 아이디어 탐색 (선택) |
| `/writing-plans` | 스펙이 있는 다단계 작업의 계획 작성 (선택) |
| `/executing-plans` | 현재 세션에서 구현자가 직접 계획 실행 (선택) |
| `/subagent-driven-development` | 독립 작업으로 나뉜 계획을 서브에이전트로 실행 (선택) |
| `/dispatching-parallel-agents` | 상태를 공유하지 않는 독립 작업 2개 이상을 병렬 처리 |
| `/test-driven-development` | 기능·버그 수정 전에 테스트부터 작성 |
| `/systematic-debugging` | 버그·테스트 실패 시 수정 전에 체계적으로 원인 분석 |
| `/verification-before-completion` | 완료·통과를 주장하기 전에 검증 명령 실행과 출력 확인 |
| `/requesting-code-review` | 작업 완료·머지 전 요구사항 충족 리뷰 요청 |
| `/receiving-code-review` | 리뷰 피드백을 기술적으로 검증한 뒤 반영 |
| `/using-git-worktrees` | 기능 작업을 격리된 worktree에서 진행 |
| `/finishing-a-development-branch` | 구현 완료 후 통합 방식 결정 |
| `/writing-skills` | 스킬 작성·수정·배포 전 검증 |
| `/diagnosing-superpowers` | superpowers 세션이 잘못됐을 때 원인 분석·버그 리포트 작성 |

- `brainstorming`·`writing-plans`·`executing-plans`·`subagent-driven-development`는 OMC 워크플로(`plan`/`deep-interview`/`execute`)가 우선합니다([`agent-orchestration`](skills/agent-orchestration/SKILL.md) §3b).
- `using-superpowers`는 OMC 루프 권한과 충돌해 일부러 설치하지 않았습니다.

### ui-ux-pro-max (`/ui-ux-pro-max:<스킬>`)

| 명령 | 설명 |
|---|---|
| `/ui-ux-pro-max:ui-ux-pro-max` | 웹·모바일·데스크톱 UI/UX 설계·리뷰, 팔레트·폰트·스타일 검색 |
| `/ui-ux-pro-max:design-system` | 토큰 구조(primitive→semantic→component), 컴포넌트 명세, 슬라이드 생성 |
| `/ui-ux-pro-max:ui-styling` | shadcn/ui + Tailwind CSS로 접근성 있는 UI 스타일링 |
| `/ui-ux-pro-max:design` | 브랜드 아이덴티티·토큰·로고 생성 등 종합 디자인 |
| `/ui-ux-pro-max:brand` | 브랜드 보이스·시각 아이덴티티·메시지 프레임워크 |
| `/ui-ux-pro-max:banner-design` | SNS·광고·웹 히어로·인쇄용 배너 디자인 |
| `/ui-ux-pro-max:slides` | Chart.js 기반 전략 HTML 프레젠테이션 |

운영자/제어 화면은 `robot-hmi-design`이 우선입니다.

### 그림·이펙트·영상

| 명령 | 설명 | 비고 |
|---|---|---|
| `/anatomy` | 기술 개념을 실물 장치처럼 보여주는 인터랙티브 아이소메트릭 SVG | 공개 갤러리 게시는 사용자 명시 승인 후에만 |
| `/pixelfx:pixelfx` | pixelfx 라이브러리(244종)로 픽셀아트 이펙트·스프라이트 애니메이션 | 플러그인형, 접두사 필요 |

### remotion (개인 스킬, 접두사 없음)

| 명령 | 설명 |
|---|---|
| `/remotion-best-practices` | 모든 Remotion 스킬의 라우터 |
| `/remotion-create` | 새 Remotion 영상 생성 |
| `/remotion-render` | 영상·스틸·편집 가능한 OpenTimelineIO 타임라인 내보내기 |
| `/remotion-studio` | 영상 미리보기 |
| `/remotion-captions` | 자막 전사·표시·애니메이션 |
| `/remotion-maps` | 지도 애니메이션 |
| `/remotion-markup` | 콘텐츠·애니메이션·이펙트 모범 사례 |
| `/remotion-multimedia` | Mediabunny 다루기 |
| `/remotion-interactivity` | Studio에서 레이어·타이밍·스타일을 편집할 수 있게 마크업 구성 |
| `/remotion-saas` | Remotion으로 앱 만들기 |
| `/remotion-docs` | Remotion 문서 검색 |
| `/remotion-license` | 라이선스 정보·약관·구매처 |
| `/remotion-upgrade` | Remotion 및 관련 패키지 업그레이드 |

Remotion 본체는 자체 라이선스입니다. 개인·직원 3명 이하 영리 회사·비영리·평가용은 무료이고, 그 이상은 유료 Company License이므로 상업적 사용 전에 `/remotion-license`로 확인하세요.

### marketing-skills (`/marketing-skills:<스킬>`, 53종)

<details><summary>카테고리별 스킬 이름</summary>

| 분류 | 스킬 |
|---|---|
| CRO/전환 | `cro`, `copywriting`, `copy-editing`, `popups`, `signup`, `onboarding`, `paywalls`, `offers`, `pricing`, `ab-testing`, `marketing-psychology` |
| SEO/콘텐츠 | `seo-audit`, `ai-seo`, `programmatic-seo`, `schema`, `site-architecture`, `content-strategy`, `competitors`, `free-tools`, `link-building`, `directory-submissions` |
| 광고/크리에이티브 | `ads`, `ad-creative`, `image`, `video`, `aso` |
| 세일즈 | `cold-email`, `prospecting`, `sales-enablement`, `revops`, `sms`, `referrals` |
| 성장/커뮤니티 | `social`, `emails`, `community-marketing`, `influencer-marketing`, `co-marketing`, `lead-magnets`, `events`, `public-relations`, `churn-prevention` |
| 측정 | `analytics`, `attribution`, `conversion-tracking` |
| 전략/리서치 | `marketing-plan`, `product-marketing`, `marketing-ideas`, `marketing-loops`, `marketing-council`, `competitor-profiling`, `reverse-engineer-marketing`, `customer-research`, `launch` |

</details>

호출 예: `/marketing-skills:copywriting`, `/marketing-skills:seo-audit`

### 참고: freellmapi

스킬이 아니며 설치하지 않았습니다. 무료 LLM 프록시이므로 [연동 외부 플러그인](#연동-외부-플러그인-companion) 표의 주의점을 확인하세요.

## 오케스트레이션 (Fable 지휘 + oh-my-claudecode)

메인 세션(기본값: `fable` 별칭 — 최신 Fable 릴리스)이 계획·모드 선택·검증·승인을 맡고, 실제 작업은 OMC 워크플로와 에이전트가 합니다.

- **기본 흐름:** `plan`/`ralplan` → `execute`(독립 작업이 여럿이면 `/team`) → `review` → `verify`. 요구사항이 모호하면 먼저 `deep-interview`.
- **OMC 에이전트(기본 모델):** `explore`·`writer`(Haiku), `executor`·`debugger`·`tracer`·`test-engineer`·`verifier`·`designer`(Sonnet), `architect`·`code-reviewer`·`security-reviewer`·`critic`·`planner`(Opus) 등 19종. 이 저장소 규칙에서는 `executor`·`debugger`를 `model: opus`로 호출합니다(작업 모델 = Opus).
- **miles 전용 에이전트:** `hw-safety-reviewer`(Opus, 읽기 전용). 펌웨어·드라이버·ISR·제어 루프·버스 프로토콜·E-stop·OTA 변경의 필수 관문입니다.
- **하드웨어 규칙:** 보드 플래시, 실제 장치 명령, OTA, 로봇 배포, PCB 제조사 업로드·부품 주문, push·삭제는 메인 세션에서 사용자 승인 후에만 합니다. OMC 워커나 루프(`team`/`autopilot`/`ralph`)는 하지 않습니다.
- **공식 플러그인(선택):** `playwright@claude-plugins-official` — Playwright MCP로 브라우저 스크린샷·시각 확인.
- **공식 플러그인(선택):** `figma@claude-plugins-official` — `figma:*` 스킬 + Figma MCP (claude.ai Figma 커넥터와 중복되면 하나만 유지). 둘 다 `orchestration-setup`에서 제안만 합니다.
- **companion 플러그인(선택):** claude-mem·superpowers·ui-ux-pro-max·anatomy·pixelfx·remotion·marketingskills — OMC처럼 외부 설치만 하고(코드 복사 없음), 라우팅은 `agent-orchestration` §3b를 따릅니다(루프 권한은 OMC). 아래 [연동 외부 플러그인](#연동-외부-플러그인-companion) 참고.

규칙 전체는 `skills/agent-orchestration/SKILL.md`에 있습니다. OMC 설명은 [OMC README](https://github.com/Yeachan-Heo/oh-my-claudecode)를 참고하세요.

### 중복 에이전트 사용 규칙

여러 플러그인이 같은 역할의 에이전트를 제공합니다. 기본은 OMC 에이전트이고, 다른 것은 해당 워크플로 안에서나 특화 점검이 필요할 때만 씁니다. 모든 호출에 `model`을 명시합니다.

| 역할 | 기본(먼저 사용) | 다른 후보 | 언제 다른 후보를 쓰나 |
|---|---|---|---|
| 코드 리뷰 | `oh-my-claudecode:code-reviewer` (Opus) | `pr-review-toolkit:code-reviewer`, `feature-dev:code-reviewer` | PR 리뷰를 `/pr-review-toolkit:review-pr`로 돌릴 때 / `/feature-dev:feature-dev` 워크플로 안에서만 |
| PR 특화 점검 | — | `pr-review-toolkit:silent-failure-hunter`(에러 처리·삼킨 예외), `pr-test-analyzer`(테스트 커버리지), `type-design-analyzer`(타입 설계), `comment-analyzer`(주석 정확성) | 기본 리뷰에 더해 해당 관점이 필요할 때 추가 |
| 코드 단순화 | `oh-my-claudecode:code-simplifier` | `pr-review-toolkit:code-simplifier`, `code-simplifier:code-simplifier`, `/simplify` | 해당 플러그인 워크플로 안에서만 |
| 코드 탐색 | `oh-my-claudecode:explore` (Haiku) | 기본 `Explore`, `feature-dev:code-explorer`, `claude-security:explore` | `Explore`는 OMC 없을 때 fallback / `code-explorer`는 feature-dev 안 / `claude-security:explore`는 보안 스캔 내부 전용(직접 호출 안 함) |
| 아키텍처 | `oh-my-claudecode:architect` (Opus, 읽기 전용) | `feature-dev:code-architect`, `code-modernization:architecture-critic` | feature-dev 안 / 레거시 현대화 작업에서만 |
| 계획 | `oh-my-claudecode:planner` (`/oh-my-claudecode:plan`, `ralplan`) | 기본 `Plan` | OMC 없을 때 fallback |
| 테스트 | `oh-my-claudecode:test-engineer` | `code-modernization:test-engineer` | 레거시 동작 고정(characterization) 테스트를 modernize 워크플로에서 쓸 때 |
| 보안 | `oh-my-claudecode:security-reviewer` (변경분 리뷰) | `/claude-security` 스캔, `code-modernization:security-auditor` | 저장소 전체 보안 스캔이 필요할 때 / modernize 워크플로 안 |
| 하드웨어 안전 | `miles-dev-skills:hw-safety-reviewer` (Opus) | 없음 (대체 불가) | 펌웨어·드라이버·ISR·버스·E-stop·OTA 변경엔 항상 필수, 일반 리뷰와 별개로 실행 |
| 범용 작업 | — | `general-purpose` | OMC가 설치된 상태에선 사용 안 함(메인 모델 상속). OMC 없을 때만 `model` 명시해서 사용 |

- 같은 역할에 두 개를 동시에 돌리지 않습니다(예: 리뷰어 2종 동시 실행 X). 독립 2차 의견이 필요하면 다른 모델 티어로 한 번 더 요청합니다.
- `claude-security:*` 내부 에이전트(스캔·패치용)는 `/claude-security`가 알아서 부르므로 직접 호출하지 않습니다.
- 규칙 원문은 `skills/agent-orchestration/SKILL.md` §2에 있습니다(기본 라우팅).

### 모니터 GUI

Claude에게 **"모니터 띄워줘"**라고 하거나 직접 실행하세요 (Python 3 표준 라이브러리만 사용):

```bash
python3 skills/orchestration-monitor/monitor.py --launch
```

`http://127.0.0.1:8765/`에서 모델별 토큰 사용량, 세션별 모델 비율, 서브에이전트(OMC 에이전트 포함) 상태와 마지막 작업을 3초마다 갱신해 보여줍니다. cmux 안에서 실행하면 옆 분할창에 열립니다. 한 줄 요약은 OMC HUD(상태줄)에서 볼 수 있습니다.

### 새 PC 셋업

저장소를 clone한 뒤 그 폴더에서 `claude`를 실행하고 **"SETUP.md 읽고 셋업해줘"**라고 하면 됩니다.
자세한 절차는 [SETUP.md](SETUP.md)와 `skills/orchestration-setup/SKILL.md`를 참고하세요.

## 설치 방법

### 방법 1 — 개인 전역 스킬로 사용 (가장 간단)

스킬 폴더를 `~/.claude/skills/`에 복사하면 모든 프로젝트에서 자동 활성화됩니다:

```powershell
Copy-Item -Recurse C:\miles_skills\miles-dev-skills\skills\* $env:USERPROFILE\.claude\skills\
```

### 방법 2 — 로컬 마켓플레이스 플러그인으로 설치

Claude Code에서:

```
/plugin marketplace add C:\miles_skills\miles-dev-skills
/plugin install miles-dev-skills@miles-dev-skills
```

### 방법 3 — 특정 프로젝트에만 적용

프로젝트의 `.claude/skills/`에 필요한 스킬 폴더만 복사합니다.

## 구조

```
miles-dev-skills/
├── .claude-plugin/
│   ├── plugin.json          # 플러그인 매니페스트
│   └── marketplace.json     # 로컬 마켓플레이스 정의
├── agents/                  # hw-safety-reviewer (나머지 에이전트는 OMC가 제공)
├── scripts/
│   └── check-versions.sh    # 템플릿 마커·plugin.json·marketplace.json 버전 일치 검사
├── references/
│   └── hardware/            # 하드웨어 규칙 출처 감사 — SOURCES(공개 출처)·PAID-STANDARDS(유료, 미열람)·AUDIT(규칙별 근거)
├── skills/
│   └── <skill-name>/SKILL.md
├── SETUP.md                 # 새 PC 셋업 진입점 (Claude가 읽고 실행)
├── REFERENCES.md            # 전세계 인기 스킬/플러그인 TOP 100 리서치
└── README.md
```

## 스킬 추가/수정 방법

1. `skills/<새이름>/SKILL.md` 생성 — frontmatter의 `name`, `description`이 핵심입니다.
   `description`에 "언제 이 스킬을 쓰는지"를 구체적으로 적어야 Claude가 자동으로 불러옵니다.
2. `.claude-plugin/plugin.json`의 `skills` 배열에 경로 추가.
3. 본문은 간결하게: 규칙 위주(MUST DO / MUST NOT), 표와 체크리스트 활용.
   긴 참고자료는 스킬 폴더 안에 별도 `.md`로 두고 본문에서 링크하면
   필요할 때만 로드됩니다(progressive disclosure).

## 연동 외부 플러그인 (companion)

OMC와 같은 방식으로, 각 업스트림에서 설치하고 이 저장소에는 코드를 복사하지 않습니다. `orchestration-setup` 3b 단계에서 그룹별로 제안만 하며(수락한 것만 설치, 이미 있으면 건너뜀), 라우팅·우선순위는 `skills/agent-orchestration/SKILL.md` §3b에 있습니다.

| 이름 | 용도 | 설치 ID | 주의점 |
|---|---|---|---|
| [claude-mem](https://github.com/thedotmack/claude-mem) (Apache-2.0) | 세션 간 영구 메모리, to-do/작업 상태(`work_state_write`/`read`, `save_memory`) | `claude-mem@thedotmack` | 모든 세션 hooks + 로컬 worker, 데이터 `~/.claude-mem`. Windows는 `npx claude-mem install` 후 터미널/IDE 재시작, PATH 오류 시 `npx claude-mem doctor`. 익명 텔레메트리 기본 ON(정보 안내만), 클라우드 동기화는 opt-in(`CLAUDE_MEM_ONLINE_OPTIN=false`), observer가 OpenRouter/Gemini면 활동 내용이 해당 업체로 전송 |
| [superpowers](https://github.com/obra/superpowers) (MIT) | TDD·systematic-debugging·verification-before-completion 등 프로세스 스킬 | `superpowers@superpowers-dev` (권장: 스킬 복사) | 플러그인형은 SessionStart hook으로 `using-superpowers`를 주입해 OMC 루프 권한과 충돌 → `using-superpowers`를 뺀 `skills/*`만 `~/.claude/skills/`에 복사. brainstorming/writing-plans/executing-plans/subagent-driven-development보다 OMC `plan`/`deep-interview`/`execute`가 우선 |
| [ui-ux-pro-max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) (MIT) | 디자인 토큰·팔레트·폰트·스타일 검색 (스킬 7종, 로컬 Python 3 검색) | `ui-ux-pro-max@ui-ux-pro-max-skill` | `frontend-design`·OMC `designer`와 겹침. 운영자/제어 화면은 `robot-hmi-design` 우선 |
| [anatomy](https://github.com/wheresryan22/anatomy) (MIT) | 아이소메트릭 SVG 설명 그림 | — (`npx skills add wheresryan22/anatomy -g -a claude-code` 또는 `~/.claude/skills/anatomy`에 clone) | Node 20.10+, Chrome. `scripts/publish.mjs`는 공개 갤러리에 GitHub 사용자명·프롬프트·모델·시간/토큰(세션 로그에서 읽음)을 올림 → 사용자 명시 승인 시에만, `--no-session`으로 로그 읽기 방지 |
| [pixelfx](https://github.com/patch-gg/pixelfx) (MIT) | 게임/픽셀아트 이펙트 (244 fx) | `pixelfx@pixelfx` | Node 18+, ffmpeg 선택 |
| [remotion](https://github.com/remotion-dev/remotion) (스킬 MIT) | 코드로 영상 제작 (`remotion-*` 13종) | `remotion@remotion` | Remotion 본체는 자체 라이선스: 개인·직원 3명 이하 영리 회사·비영리·평가용은 무료, 그 이상 회사는 유료 Company License — 상업적 사용 전 확인 |
| [marketingskills](https://github.com/coreyhaines31/marketingskills) (MIT) | 마케팅 카피·SEO·CRO·광고·그로스 (53종) | `marketing-skills@marketingskills` | 스킬 목록이 커서 상시 토큰 비용, README에 파트너 광고 포함 |
| [freellmapi](https://github.com/tashfeenahmed/freellmapi) (MIT) | 무료 LLM 공급자들을 묶은 로컬 OpenAI 호환 `/v1` 프록시 (Claude 플러그인 아님) | **미설치** (셋업 대상 아님) | `curl \| bash` 설치 스크립트는 먼저 읽어볼 것. 프롬프트가 제3자 무료 엔드포인트로 가므로 코드·비밀·고객 데이터 금지. README상 개인 실험용, 각 공급자 약관 적용 |

## 함께 쓰면 좋은 외부 플러그인 (리서치 상위권)

- **Context7** — React/Next.js 등 최신 라이브러리 문서 주입 (설치 34만+)
- **Superpowers** — 계획→스펙→테스트 워크플로 (설치 75만+) → 연동 방식은 위 [companion 표](#연동-외부-플러그인-companion) 참고
- **Playwright** (`playwright@claude-plugins-official`) — 웹 대시보드 E2E·스크린샷 확인 (`orchestration-setup`에서 선택 설치)
- **GitHub Plugin** — PR 리뷰/이슈 연동
- **ros2-engineering-skills** (dbwls99706) — 더 깊은 ROS 2 레퍼런스가 필요할 때
- **[KiCAD-MCP-Server](https://github.com/mixelpixx/KiCAD-MCP-Server)** (mixelpixx, MIT) — KiCad 9/10 ERC/DRC·내보내기를 MCP로 실행 (`kicad-pcb` 스킬에서 선택 사용, 쓰기 전 git 커밋 필수)

전체 순위는 [REFERENCES.md](REFERENCES.md) 참고.
