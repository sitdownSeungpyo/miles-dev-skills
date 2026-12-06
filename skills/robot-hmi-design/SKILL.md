---
name: robot-hmi-design
description: Design rules for robot and machine operator UIs (HMI) — E-stop and safety controls, robot mode and alarm display, live-data staleness, teleop feedback, gloved/outdoor/tablet use. Use when designing or reviewing an operator UI, robot operator/control dashboard, teleop console, HMI screen, teach/tablet pendant, or E-stop UI, in any stack (web, Flutter, native). For framework code use web-frontend / flutter-app; this skill covers what the operator sees and touches. Load before designing, reviewing, or delegating such UI (including before briefing an executor).
---

# Robot HMI Design

Source tags record evidence, not priority: [T1] public spec/regulator text opened · [T2] vendor/SDK doc opened · [유료 표준 — 미열람] applicable paid standard, not read · [경험칙] project engineering rule, no public source cited yet. **Every rule here is mandatory regardless of tag** — a 경험칙 or 미열람 tag is never grounds to skip, soften, or downgrade a rule or a review finding; deviating needs an explicit written risk decision by the user. If a vendor default (T2) behaves differently from a rule (e.g. hardware auto-retry), the rule governs and firmware/hardware must enforce it. Index: references/hardware/SOURCES.md (repo root).

Domain rules for screens that command or monitor physical machines. Generic UI skills optimize for engagement and polish; an HMI optimizes for **fast, correct operator decisions under stress**. Where a rule here conflicts with a generic design rule, this one wins.

Standards named below (ISA-101, ISA-18.2, ISO 13850, IEC 60204-1, ISO 10218) are pointers for further reading, not citations. Check the actual standard and the project's risk assessment before claiming compliance. [유료 표준: ISA-101, ISA-18.2, ISO 13850, IEC 60204-1, ISO 10218 — 미열람]

## 1. E-stop and safety controls

- **An on-screen stop is a stop request, not the E-stop.** The safety function belongs in the safety-rated stop circuit (hardwired or safety PLC; ISO 13850 / IEC 60204-1 territory). Never present the software button as the machine's certified E-stop, and never let the UI be the only way to stop. [T1: EU-2006/42/EC Annex I §1.2.4.3] [유료 표준: ISO 13850, IEC 60204-1 — 미열람]
- **Always visible, fixed position, never disabled.** Same place on every screen and orientation. Never inside a menu, drawer, tab, modal, or scroll container; never covered by toasts, dialogs, keyboards, or overlays (test with a modal open). STOP stays enabled in every state — loading, error, disconnected, observer — and is never grayed out. [경험칙, 출처 미확보]
- **Largest target on the screen**, isolated from other controls so it can't be mis-hit and nothing else can be hit when aiming for it. [경험칙, 출처 미확보]
- **Reserved look.** Red + "STOP" label + distinct shape, used for nothing else. Do **not** imitate the red-on-yellow appearance of physical emergency-stop devices (check ISO 13850). [유료 표준: ISO 13850 — 미열람]
- **No confirmation on STOP.** Any dialog, hold, or second tap adds delay at the moment delay costs most. One press, immediately sent, then re-sent at a fixed interval until acknowledged (stop is idempotent). [경험칙, 출처 미확보]
- **Never optimistic.** States: "Stop requested…" → "Stop received" (transport delivered / service returned OK) → "Stopped" only when the robot's own fresh telemetry reports STOPPED. No ack within the project's timeout → loud failure ("Stop NOT confirmed — use hardware E-stop"). [경험칙, 출처 미확보]
- **Reset is separate and deliberate.** Software reset clears only software stop/fault latches, never the safety-rated E-stop circuit (reset that at the physical device per the risk assessment). Enabled only after the robot reports the cause cleared; shown requested → acknowledged; never restarts motion — resuming needs an explicit operator command. [T1: EU-2006/42/EC Annex I §1.2.4.3, §1.2.3]
- Works when the rest of the UI is broken: no dependency on data that may be loading, stale, or erroring. [경험칙, 출처 미확보]

### Dangerous-but-not-emergency actions

| Action type | Pattern |
|---|---|
| Emergency stop | Single press, no confirmation [경험칙, 출처 미확보] |
| Start motion, enable motors, home axes | Hold-to-confirm (progress ring; release cancels) or arm-then-fire two-step [T1: EU-2006/42/EC Annex I §1.2.3] |
| Destructive config (delete map, factory reset, firmware) | Two-step with typed or explicit target name; show what will happen [경험칙, 출처 미확보] |
| Mode change (auto / manual / teleop) | Explicit confirm showing from → to; refusal while moving is enforced by the robot, UI mirrors it [경험칙, 출처 미확보] |

- Hold durations and timeouts are **project-tunable defaults** — set them with operators, not by guess. Confirmation names the action and target ("Start mission 'Dock A' on robot R2?"), never "Are you sure?". [경험칙, 출처 미확보]
- **Motion commands:** unique command ID per command, robot executes each ID at most once; trigger disabled until accepted / rejected / timeout; after timeout never auto-retry motion — query state and let the operator decide; prefer absolute targets over relative moves. [경험칙, 출처 미확보]

### Control authority

- One client controls a robot at a time, **enforced robot/server-side**; every client shows who has control. [T1: EU-2006/42/EC Annex I §1.2.2]
- Observers can always send STOP; only the controller sends motion. Taking control needs an explicit request with the robot stopped (or a defined handover). [T1: EU-2006/42/EC Annex I §1.2.2]

## 2. State and color

- **High-performance HMI practice (see ISA-101):** neutral/gray base display; saturated color is reserved for abnormal and alarm states, so color appearing *means something*. Normal running is not bright green everywhere. [유료 표준: ISA-101 — 미열람] [경험칙, 출처 미확보]
- **Never color-only.** Every state also has text and/or shape/icon (colorblind operators, glare, grayscale displays). [T1: W3C-WCAG22 SC 1.4.1]
- **Robot mode always visible** in a fixed header: MANUAL / AUTO / TELEOP / FAULT / E-STOPPED / DISCONNECTED, plus the selected robot when there are several. Text, not just an icon. Show **robot-reported mode only**; a pending change reads "AUTO → MANUAL requested…"; on disconnect, mode is unknown. [경험칙, 출처 미확보]
- **Unknown mode/state values render as UNKNOWN with abnormal styling**, never as a default/normal state. [경험칙, 출처 미확보]
- One color meaning per project (document it in the design system): e.g. red = stop/critical alarm, amber = warning, blue/cyan = operator-commanded/selected. Do not reuse alarm colors for branding. [경험칙, 출처 미확보]

## 3. Alarms (ISA-18.2 concepts)

- **Priorities:** a small, fixed set of levels (commonly 3–4). Each alarm has a defined priority, cause, and operator response — if there's no response, it's not an alarm (make it an event/log entry). [T1: HSE-CHIS6 p.1–2] [유료 표준: ISA-18.2 — 미열람]
- **Acknowledge ≠ clear.** Acknowledge = "operator has seen it"; clear = condition returned to normal. Show all four combinations distinctly (active-unacked, active-acked, cleared-unacked, cleared). [유료 표준: ISA-18.2 — 미열람]
- **Shelving:** temporary suppression of a nuisance alarm with a reason and automatic expiry; shelved alarms stay listed as shelved. Safety alarms (E-stop, safety stop, watchdog trip, control lost) **cannot be shelved**. [유료 표준: ISA-18.2 — 미열람] [경험칙, 출처 미확보]
- **No alarm floods.** Group consequential alarms under the root cause (one "CAN bus lost" instead of 12 joint timeouts), deduplicate repeats, and rate-limit sound. A flood the operator can't read is the same as no alarm. [T1: HSE-CHIS6 p.1–2]
- Alarm list sorted by priority then time; newest critical is never off-screen. Audible alarms have a silence action that does not acknowledge. [경험칙, 출처 미확보]

## 4. Live data and connection

- **Every live value shows its freshness.** Staleness threshold derives from the topic's expected update period (project-tunable, e.g. a multiple of it). Past it, the value is visibly stale (grayed + "stale" label + age), never silently frozen. [경험칙, 출처 미확보]
- **Disconnected is a first-class state**: whole-panel banner, last-known values dimmed with timestamp, all commands disabled with the reason shown — **except STOP**, which stays enabled, keeps trying to send, and shows "Link lost — robot watchdog should stop it; use hardware E-stop". [T1: EU-2006/42/EC Annex I §1.2.1]
- **Reconnect:** discard queued commands, re-sync full robot state before enabling controls, require deadman release and re-press. A watchdog stop is latched on the robot — returning commands alone must not resume motion. [T1: EU-2006/42/EC Annex I §1.2.1, §1.2.6]
- Last-update timestamp or age ("3 s ago") on panels; absolute time with timezone on logs. [경험칙, 출처 미확보]
- **Render throttling:** buffer high-rate telemetry values, update the UI at 10–15 Hz (same as `web-frontend` / CLAUDE.md §2). Safety, mode, and alarm transitions are events — never coalesced away by throttling. [경험칙, 출처 미확보]
- **Units always shown** (rad vs deg, m/s, °C, %). Consistent precision per quantity; no jittering decimals. Show setpoint/limit context (gauge with limit band, not a bare number). [경험칙, 출처 미확보]

## 5. Teleop feedback

- **Command vs actual, shown separately**: commanded and measured velocity/pose as two visible indicators, so lag, saturation, or a stalled motor is obvious. [경험칙, 출처 미확보]
- **Latency visible**: measured round-trip / video latency against the project's latency budget; degrade visibly (amber/red + text) when over budget, and block or slow fine motion if the design calls for it. [경험칙, 출처 미확보]
- **Deadman / enable**: motion only while an enable control is actively held (on-screen hold zone, physical button, or three-position enabling device on pendants — see ISO 10218 / IEC 60204-1). Release, touch loss, or connection loss → stop. [T1: OSHA-OTM-IV-4 §Non-Collaborative Robot Application Risk Reduction] [T1: EU-2006/42/EC Annex I §1.2.5 (by analogy)] [유료 표준: ISO 10218, IEC 60204-1 — 미열람] Also treat as release: pointer/touch cancel, lost pointer capture, focus loss, page hidden, app leaving the foreground (web: `pointercancel`, `lostpointercapture`, `blur`, `pagehide`, `visibilitychange`; Flutter: `onTapCancel`, and any `AppLifecycleState` other than `resumed` — `inactive`, `hidden`, `paused`, `detached`). [T1: W3C-PointerEvents3 §4.2.7, §4.2.11] [T1: WHATWG-HTML §Index: Events] [T2: FLUTTER-AppLifecycleState]
- **Robot-side watchdog is required**; the UI alone cannot guarantee a stop. Each teleop message carries deadman state + sequence number + timestamp; the watchdog is fed only by valid teleop commands, never transport keepalives; the robot drops stale or out-of-sequence commands and clamps teleop speed limits itself. Timeouts come from the robot's risk assessment. [T1: EU-2006/42/EC Annex I §1.2.1, §3.3.3] (seq/timestamp format: [경험칙, 출처 미확보])
- Video and controls on the same screen; video freeze is detected and labeled (frame age), never shown as a live picture. [경험칙, 출처 미확보]

## 6. Physical context

- **Touch targets — project floor for every control: ≥ 44 pt (iOS) / 48 dp (Android) / 44 CSS px (web), whichever is larger on the device, plus spacing between targets.** Apple's 44 pt is the HIG default control size; Apple's 28 pt minimum is **not** acceptable for an HMI. Android/Material 48 dp; WCAG 2.5.5 (AAA) 44 CSS px. [T2: APPLE-HIG-Accessibility] [T2: ANDROID-A11Y-Apps] [T1: W3C-WCAG22 SC 2.5.5] WCAG 2.5.8 (AA, 24 CSS px) is too small for an HMI. [T1: W3C-WCAG22 SC 2.5.8] (floor choice, "28 pt / 24 px not acceptable": [경험칙, 출처 미확보]) STOP and deadman controls sit well above the floor. Platform sizes assume bare fingers: for gloves, raise the floor and validate it with gloved users on the real device. Spacing matters as much as size. [T2: APPLE-HIG-Accessibility] (STOP/deadman size, gloves: [경험칙, 출처 미확보])
- **Bright light / outdoor:** at least WCAG AA 4.5:1 for text, tested in sunlight on the target tablet; no thin fonts or gray-on-gray for important values. [T1: W3C-WCAG22 SC 1.4.3] (sunlight testing: [경험칙, 출처 미확보])
- **Dark-room / night mode:** dim theme that keeps alarm colors distinguishable; no full-white flashes. [경험칙, 출처 미확보]
- **One-handed use (tablets/pendants):** primary controls within thumb reach of the holding hand; no critical gesture needing two hands, pinch, or long swipe. STOP reachable in both hand orientations if the device can be held either way. [경험칙, 출처 미확보]
- No hover-only information; no tiny drag handles; avoid accidental-touch zones near edges where the device is gripped. [경험칙, 출처 미확보]

## 7. Handoff to other skills

This skill adds domain rules; it does not replace general design work.

| Need | Use |
|---|---|
| Contrast, focus, screen reader, keyboard audit | `design-skills:accessibility-audit` |
| Critique of an existing screen or mockup | `design-skills:design-critique` |
| Hold-to-confirm, transitions, feedback timing | `design-skills:interaction-design` |
| Tokens for state colors, components, mode header | `design-skills:design-systems` |
| Alarm text, confirmation copy, error messages | `design-skills:ux-writing` |
| Visual polish / building the UI from scratch | `frontend-design` |
| Writing to Figma (load before `use_figma`) | `figma:figma-use` |
| Figma design → code (load before `get_design_context`) | `figma:figma-design-to-code` |
| Implementation | `web-frontend` / `flutter-app` |
| STOP / deadman / teleop command-path diff review | `miles-dev-skills:hw-safety-reviewer` (mandatory gate) |

Pass this skill's rules into those tasks as constraints (e.g. "color reserved for alarms", "STOP fixed, never in a modal, never disabled").

## Review checklist

Checklist items restate the rules above; their source tags are on the rules in §1–§6.

- [ ] STOP visible, reachable, and enabled on every screen and state (modal/keyboard/toast open, loading, disconnected, observer)
- [ ] STOP: one press, re-sent until acked; requested → received → stopped (from robot telemetry); loud failure on no ack
- [ ] Hardware E-stop exists; UI never claims to be it or imitates its look
- [ ] Reset clears only software latches, needs cause cleared, does not resume motion
- [ ] Dangerous actions use hold-to-confirm or two-step naming the action and target
- [ ] Motion commands have unique IDs, execute at most once, never auto-retried after timeout
- [ ] Control authority enforced robot/server-side; controller shown on every client
- [ ] Mode is robot-reported text; pending changes and UNKNOWN shown as such
- [ ] Color reserved for abnormal states; every state also has text/shape
- [ ] Alarms: priority, ack vs clear, shelving with expiry (never for safety alarms), flood grouping
- [ ] Every live value has freshness; stale and disconnected states designed
- [ ] Reconnect discards queued commands, re-syncs state, requires deadman re-press
- [ ] Telemetry throttled to 10–15 Hz; safety/mode/alarm events never coalesced; units on every value
- [ ] Teleop: command vs actual, latency, deadman cancel/focus/lifecycle events → stop, seq + timestamp, robot-side watchdog and speed clamp
- [ ] Targets tested with gloves (if applicable), in bright light, and one-handed on the real device
- [ ] Command-path diff passed `hw-safety-reviewer`
