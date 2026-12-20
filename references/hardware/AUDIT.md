# AUDIT - hardware rule source audit

Date: 2026-12-06. Merged from the three audit fragments (`.omc/research/hw-audit/A-safety.md`, `B-firmware.md`, `C-bus-pcb.md`). Fragment text and evidence quotes are copied as written; nothing was added except headings, this method/count section, and the cross-fragment notes marked "Merge note".

Related: `SOURCES.md` (opened free sources, tier definitions, tag legend), `PAID-STANDARDS.md` (paywalled, not read).

## Method

- Public, free, official sources were prioritized: T1 (spec / regulator / standards body), then T2 (vendor / SDK docs). Paywalled standards were skipped, not read; rules that touch them carry `[유료 표준: ... — 미열람]`.
- Only passages actually opened are cited. Where a clause could not be pinned, the tag says `조항 미확인`. Rules with no public source found are tagged `[경험칙, 출처 미확보]`.
- No T3 (own measurements / incident records) exist yet. T4 (open-source repos) are examples only; the `Sources` lines naming repos were renamed to `Examples (T4, 사례 — 규칙 근거 아님)` and are never a rule basis.
- How sources were read differs by type (PDFs text-extracted locally; HTML via WebFetch, which returns model-extracted text, so quotes from WebFetch pages are short but not char-checked). Details per source are in the fetch-failure lists below.
- Line numbers in the rule tables are the post-edit numbers recorded by each fragment. Other agents were editing skills/ and agents/ in parallel, so line numbers can have shifted; `HW` = `agents/hw-safety-reviewer.md`, `HMI` = `skills/robot-hmi-design/SKILL.md` in Unit A tables.
- Grade = strongest tag on the rule. `+경험칙` / "(+경험칙)" means part of the rule is still unsourced.

## Summary counts

Recounted from the fragment Rule audit tables (one row per table row, graded by the strongest tag in the grade column: T1 > T2 > 유료 > 경험칙). "유료-only" = rows whose only tag besides 경험칙 is a paid standard, so no public source backs the rule. The last two columns overlap with the grade columns.

| file | rows | T1 | T2 | 유료-only | 경험칙-only | T4 rename | N/A (process) | rows with any 유료 tag | rows with any 경험칙 part |
|---|---|---|---|---|---|---|---|---|---|
| `agents/hw-safety-reviewer.md` | 40 | 13 | 5 | 5 | 16 | 0 | 1 | 5 | 23 |
| `skills/robot-hmi-design/SKILL.md` | 44 | 14 | 0 | 5 | 24 | 0 | 1 | 8 | 29 |
| `skills/embedded-firmware/SKILL.md` | 58 | 3 | 26 | 5 | 22 | 2 | 0 | 6 | 43 |
| `skills/platformio-arduino/SKILL.md` | 12 | 0 | 6 | 0 | 6 | 0 | 0 | 0 | 7 |
| `skills/robot-deploy/SKILL.md` | 10 | 0 | 1 | 0 | 9 | 0 | 0 | 0 | 9 |
| `skills/ros2-dev/SKILL.md` (8차 section only) | 11 | 0 | 5 | 0 | 6 | 0 | 0 | 0 | 10 |
| `skills/hw-debug/SKILL.md` | 28 | 5 | 11 | 0 | 11 | 1 | 0 | 3 | 16 |
| `skills/kicad-pcb/SKILL.md` | 32 | 5 | 16 | 2 | 9 | 0 | 0 | 6 | 15 |
| **total** | **235** | **40** | **70** | **17** | **103** | **3** | **2** | 28 | 152 |

Count agreement with fragments:
- Fragment B states "63 rules tagged - T1 3 · T2 29 · 경험칙-only 31 · T3 0 · rules carrying a 유료 표준 tag 6". Recount of B's three files: 65 table rows = 63 rules + 2 T4 rename rows; T1 3, T2 22+6+1 = 29, 경험칙-only 12+6+8 = 26 plus 5 rows that also carry a paid tag = 31, paid-tag rows 6. **No disagreement.**
- Fragments A and C state no counts; the table above is the only count for them. Unit A rows: HW 40 (including 1 process row, HW:33, the 7차 row HW:35, and the 8차 row HW:36 listed in Unit D), HMI 44 (including the checklist row, HMI:104). The "N/A" column holds those untagged process rows.
- 8차 수정 rows (Unit D table: embedded-firmware +12, ros2-dev +9, robot-deploy +1, HW +1) are counted in their file rows above. `skills/ros2-dev/SKILL.md` was outside the 2026-12-06 audit; only its 8차 section is tagged and counted.
- 9차 수정 (Unit D): embedded-firmware +2 rows (ef:101, ef:103), ef:96 경험칙-only → T2 (+경험칙), ef:99 T2 (+경험칙) → 경험칙-only (decorative tag removed) — T2 net 0, 경험칙-only +2; ros2-dev +2 rows (ros2:74, ros2:76), ros2:72 T2 → T2 (+경험칙). HW:36 reworded, grade unchanged.
- Rows with sub-rows such as HW:29a-g and HW:31a-j count one row per sub-row as the fragment tables list them.


## Rule audit tables

### Unit A - safety rules (`agents/hw-safety-reviewer.md`, `skills/robot-hmi-design/SKILL.md`)

Audited 2026-12-06. Grades: T1 = public free official spec/regulator text; T2 = vendor/official SDK doc; 유료 = paid standard, not read; 경험칙 = no public source found/used. T3 (own measurements) — none exist. T4 — no T4 (open-source) citations existed in these two files, so nothing was moved to an "Examples (T4…)" line.
Grade column lists the strongest tag; rows with sub-claims carry several tags inline (see file).
`HW` = agents/hw-safety-reviewer.md, `HMI` = skills/robot-hmi-design/SKILL.md. Line numbers are after the edit.

| file:line | rule (short) | grade | source ID + section | evidence quote / note |
|---|---|---|---|---|
| HW:19 | check every HAL/driver/bus return code | 경험칙 | — | No vendor doc opened for this. |
| HW:20 | ISR: no blocking, defer work | T2 (+경험칙) | ZEPHYR-Interrupts §Offloading ISR Work | "Interrupt processing that is time consuming, or involves blocking, should be handed off to a thread." volatile/atomic, printf, allocation not stated on the page → 경험칙. |
| HW:21 | no dynamic alloc after init, bounded time | 경험칙 | — | |
| HW:22 | physical commands idempotent/deduped | 경험칙 | — | |
| HW:23 | every blocking wait has timeout + recovery | 경험칙 | — | |
| HW:24 | E-stop/safety UI shows only acknowledged state | 경험칙 | — | EU §1.7.1.1 ("unambiguous and easily understood") is too general to count as support. |
| HW:25 | link-drop behaviour defined | T1 (+경험칙) | EU-2006/42/EC Annex I §1.2.1 | "For cable-less control, an automatic stop must be activated when correct control signals are not received" (incl. loss of communication). Backoff/state machine → 경험칙. |
| HW:26 | protocol versioning | 경험칙 | — | |
| HW:27 | OTA A/B, signature, self-test, rollback | T2 | ESPRESSIF-ESP-IDF-OTA §OTA Process Overview, §App Rollback, §Secure OTA Updates Without Secure Boot | "at least two OTA app slot partitions (i.e., ota_0 and ota_1)"; "If the self-test has completed successfully, then you must call the function" esp_ota_mark_app_valid_cancel_rollback(). This is ESP32-specific evidence that the pattern exists. It does not show that it is required on all MCUs. |
| HW:28 | clamp units/limits at trust boundaries | 경험칙 | — | |
| HW:29a | motor boot disarmed, no auto closed loop at power-up | T1 + T2 | EU-2006/42/EC Annex I §1.2.6; TI-SLVSDY6A §8.4.1.1 p.53 | EU: "the machinery must not start unexpectedly". TI: "In sleep mode, all gate drivers are disabled, all external MOSFETs are disabled". Calibration CRC/offset/encoder checks → 경험칙. |
| HW:29b | hardware OCP path; latch fault regs; read back config regs | T2 | TI-SLVSDY6A §8.3.6.3 p.50–51, §8.4.1.1 p.53 | "After a VDS_OCP event in this mode, all the external MOSFETs are disabled and the nFAULT pin is driven low." "In sleep mode all the device registers will reset to their default values." That reset is why the rule reads registers back. See 불일치 의심 (auto-retry default). |
| HW:29c | encoder loss → gate disable | 경험칙 | — | |
| HW:29d | OV/UV, over-temp trip; failed sensor read = fault | 경험칙 | — | The DRV835x has UVLO/OTSD, but the rule is about the firmware's policy, so this stays 경험칙. |
| HW:29e | comms timeout/E-stop → Cat 0/1 stop | 유료 | IEC 60204-1 | Stop categories defined in paid standard. |
| HW:29f | E-stop guaranteed path is hardware (STO…); brake; short-brake ratings | 유료 + 경험칙 | IEC 61800-5-2 | |
| HW:29g | faults latch; re-arm only by explicit command | T1 + T2 | EU-2006/42/EC Annex I §1.2.3; TI-SLVSDY6A §8.3.6.3.1 p.51 | EU: "It must be possible to start machinery only by voluntary actuation of a control device provided for the purpose." TI: operation continues when the condition "is removed and a clear faults command is issued either through the CLR_FLT bit or an ENABLE reset pulse". |
| HW:30a | cell protection in protector/gauge IC + FET/fuse | T2 | TI-SLUUA43A §3.1 p.22 | On PF: "Precharge, charge, and discharge FETs are turned off." The FUSE pin is driven high for configured failures. |
| HW:30b | permanent faults latch, not clearable by normal commands | T2 | TI-SLUUA43A §3.1 p.22, §12.1.25 p.83 | "Data flash writing is disabled (except to store subsequent PFStatus() flags)." But see 불일치 의심: a manufacturer PF Data Reset command exists. |
| HW:30c | SMBus reads PEC-checked, timed out, stale = invalid | T1 (+경험칙) | SBS-SBDAT110 §6 p.45 (def. p.2) | "Packet Error Checking (PEC) mechanisms are available using the SMBus V1.1 Specification. These optional error checking features…" Timeout/stale → 경험칙. |
| HW:30d | charger clamps battery request to own limits | T1 | SBS-SBC110 §5.1.1 p.10 | The charger must "supply the programmatic maximum current if the request is greater than its programmatic maximum". The same applies to voltage (§5.1.2). |
| HW:30e | power stage survives BMS FET open under load | 경험칙 | — | |
| HW:31a | wireless E-stop link-loss timeout ≤ (allowed travel − braking distance at v_max)/v_max − latency; flag multi-second | 경험칙 + 유료 | ISO 13855 | |
| HW:31b | stop not disable-able in any armable build | T1 | EU-2006/42/EC Annex I §1.2.4.3 | "The emergency stop function must be available and operational at all times, regardless of the operating mode." |
| HW:31c | radio timeout → latched stop, no mode change | T1 | EU-2006/42/EC Annex I §1.2.1, §3.3.3 | §3.3.3: remote-controlled machinery must stop "automatically and immediately". Triggers include no validation signal within a specified time and loss of control. The latching part comes from §1.2.4.3. |
| HW:31d | link re-acquire never clears stop; deliberate reset | T1 | EU-2006/42/EC Annex I §1.2.4.3 | "that command must be sustained by engagement of the emergency stop device until that engagement is specifically overridden." |
| HW:31e | heartbeat from paired TX, seq, STOP frame ≠ OK | T1 (+경험칙) | EU-2006/42/EC Annex I §3.3, §3.3.3 | §3.3: machinery must "respond only to signals from the intended control units". The CRC + sequence format is 경험칙. |
| HW:31f | RX output de-energize-to-stop | 유료 + 경험칙 | IEC 60204-1 | |
| HW:31g | filtering may delay release, never stop | 경험칙 | — | |
| HW:31h | release never resumes motion | T1 | EU-2006/42/EC Annex I §1.2.4.3, §1.2.3 | Disengaging the device "must not restart the machinery but only permit restarting". This is paraphrased from the fetch output, so it may not be a word-for-word quote. |
| HW:31i | local/hardwired E-stop overrides wireless | 경험칙 | — | |
| HW:31j | wireless E-stop ≠ safety chain unless assessed | 유료 | ISO 13850, ISO 13849-1, IEC 62745 | |
| HW:32a | STOP never gated by confirmation/loading/disconnect | 경험칙 | — | EU §1.2.4.3 covers E-stop devices. Applying it to a software stop request is only an analogy. |
| HW:32b | deadman release / pointer cancel / focus / app pause → stop | T1 + T2 | W3C-PointerEvents3 §4.2.7; FLUTTER-AppLifecycleState | The sources confirm the events exist and what they mean. W3C: "The user agent MUST fire a pointer event named pointercancel when it detects a scenario to suppress a pointer event stream." Flutter: inactive = "At least one view of the application is visible, but none have input focus." The rule "→ stop" is a design choice. |
| HW:32c | teleop msg has deadman+seq+timestamp | 경험칙 | — | |
| HW:32d | robot-side watchdog fed by valid commands, clamps speed | T1 | EU-2006/42/EC Annex I §1.2.1, §3.3.3 | Same as HW:31c. Speed clamp: OSHA-OTM-IV-4 gives 250 mm/s for teach mode only, so it is not cited as general support. |
| HW:32e | reconnect never resumes motion | T1 | EU-2006/42/EC Annex I §1.2.1, §1.2.6 | "the machinery must not start unexpectedly" |
| HW:33 | schematic E-stop/power-path changes in scope | N/A | — | Scope/process rule, untagged. The "Rules:" block (read-only, report format) is also process-only and untagged. |
| HW:35 | item 16: formulas/constants re-computed independently; wrong actuation/protection formula → verdict ≥ FIX BEFORE ON-TARGET TEST, BLOCK if it raises/disables a protection threshold or widens an actuation limit | 경험칙 | — | added 5차, verdict wording 7차 |
| HMI:12 | standards list = pointers only | 유료 | ISA-101, ISA-18.2, ISO 13850, IEC 60204-1, ISO 10218 | |
| HMI:16 | on-screen stop ≠ E-stop; UI never only way to stop | T1 + 유료 | EU-2006/42/EC Annex I §1.2.4.3 | "Machinery must be fitted with one or more emergency stop devices to enable actual or impending danger to be averted." |
| HMI:17 | STOP always visible, never disabled | 경험칙 | — | This is an analogy to EU §1.2.4.3 "available … at all times" (which applies to E-stop devices) and §1.2.2 "clearly visible and identifiable". Not cited as direct support. |
| HMI:18 | STOP largest target, isolated | 경험칙 | — | |
| HMI:19 | reserved look; don't imitate red-on-yellow | 유료 | ISO 13850 | |
| HMI:20 | no confirmation on STOP; resend until ack | 경험칙 | — | |
| HMI:21 | never optimistic stop states | 경험칙 | — | |
| HMI:22 | reset separate; never restarts motion | T1 | EU-2006/42/EC Annex I §1.2.4.3, §1.2.3 | see HW:31d/31h |
| HMI:23 | STOP works when rest of UI broken | 경험칙 | — | |
| HMI:29 | E-stop row: single press | 경험칙 | — | |
| HMI:30 | start motion: hold-to-confirm / two-step | T1 | EU-2006/42/EC Annex I §1.2.3 | "only by voluntary actuation of a control device provided for the purpose". This supports a deliberate start, not hold-to-confirm in particular. |
| HMI:31 | destructive config two-step | 경험칙 | — | |
| HMI:32 | mode change confirm; refusal enforced by robot | 경험칙 | — | |
| HMI:34 | hold/timeouts project-tunable; named confirmation | 경험칙 | — | |
| HMI:35 | motion command IDs at-most-once, no auto-retry | 경험칙 | — | |
| HMI:39 | one controller, enforced robot/server-side | T1 | EU-2006/42/EC Annex I §1.2.2 | "the use of one of them precludes the use of the others, except for stop controls and emergency stops." |
| HMI:40 | observers can always STOP; only controller moves | T1 | EU-2006/42/EC Annex I §1.2.2 | same quote |
| HMI:44 | gray base, color = abnormal | 유료 + 경험칙 | ISA-101 | |
| HMI:45 | never color-only | T1 | W3C-WCAG22 SC 1.4.1 | "Color is not used as the only visual means of conveying information…" |
| HMI:46 | robot-reported mode in fixed header | 경험칙 | — | |
| HMI:47 | unknown → UNKNOWN abnormal | 경험칙 | — | |
| HMI:48 | one color meaning per project | 경험칙 | — | |
| HMI:52 | few priorities; every alarm has defined response | T1 + 유료 | HSE-CHIS6 p.1–2; ISA-18.2 | "Use about three priorities." "Have a defined response to each alarm." "(Note: process status indicators should not be designated as alarms.)" |
| HMI:53 | acknowledge ≠ clear, 4 states | 유료 | ISA-18.2 | Not covered by CHIS6. |
| HMI:54 | shelving w/ expiry; safety alarms never shelved | 유료 + 경험칙 | ISA-18.2 | CHIS6 p.3 only says "suppress alarms from out-of-service plant". |
| HMI:55 | no alarm floods; group/dedupe | T1 | HSE-CHIS6 p.1–3 | "In the last 11 minutes before the explosion the two operators had to recognise, acknowledge and act on 275 alarms." p.3: "re-engineer repeating alarms". |
| HMI:56 | sorted by priority/time; silence ≠ ack | 경험칙 | — | |
| HMI:60 | every live value shows freshness | 경험칙 | — | |
| HMI:61 | disconnected state; STOP stays enabled; robot watchdog should stop | T1 | EU-2006/42/EC Annex I §1.2.1 | cable-less automatic stop (quote at HW:25) |
| HMI:62 | reconnect discards queue, no resume | T1 | EU-2006/42/EC Annex I §1.2.1, §1.2.6 | "the machinery must not start unexpectedly" |
| HMI:63 | timestamps / age | 경험칙 | — | |
| HMI:64 | render 10–15 Hz; safety events never coalesced | 경험칙 | — | The 10–15 Hz number has no source. |
| HMI:65 | units always shown | 경험칙 | — | |
| HMI:69 | command vs actual | 경험칙 | — | |
| HMI:70 | latency visible | 경험칙 | — | |
| HMI:71 | deadman / enabling device; release → stop; cancel/focus/lifecycle events | T1 + T2 + 유료 | OSHA-OTM-IV-4 §Non-Collaborative Robot Application Risk Reduction; EU-2006/42/EC Annex I §1.2.5; W3C-PointerEvents3 §4.2.7; FLUTTER-AppLifecycleState; ISO 10218, IEC 60204-1 | OSHA: "Because the enabling device is typically a 3-position device, the worker must hold it in the center-ON position". EU §1.2.5: "permit operation of hazardous functions only by control devices requiring sustained action". visibilitychange not checked (조항 미확인). |
| HMI:72 | robot-side watchdog; valid cmds only; drop stale; clamp speed | T1 (+경험칙) | EU-2006/42/EC Annex I §1.2.1, §3.3.3 | §3.3.3 includes as a trigger: no validation signal within a specified time. The seq/timestamp format is 경험칙. |
| HMI:73 | video freeze detected | 경험칙 | — | |
| HMI:77 | touch target sizes; 24 px too small; gloves; spacing | T1 + T2 (+경험칙) | W3C-WCAG22 SC 2.5.5, 2.5.8; APPLE-HIG-Accessibility; ANDROID-A11Y-Apps | WCAG: "at least 44 by 44 CSS pixels" (AAA) and "at least 24 by 24 CSS pixels" (AA). Android: "touch target size, of at least 48dpx48dp". Apple table: iOS "44x44 pt" default, "28x28 pt" minimum (see 의미 변경). Spacing: Apple says "about 12 points of padding around elements that include a bezel". "Too small for HMI" and the gloves advice are 경험칙. |
| HMI:78 | contrast ≥ 4.5:1 | T1 (+경험칙) | W3C-WCAG22 SC 1.4.3 | "contrast ratio of at least 4.5:1". Sunlight testing → 경험칙. |
| HMI:79 | night mode | 경험칙 | — | |
| HMI:80 | one-handed use | 경험칙 | — | |
| HMI:81 | no hover-only, grip zones | 경험칙 | — | |
| HMI:104 | review checklist | — | — | I added one line: "Checklist items restate the rules above; their source tags are on the rules in §1–§6." The checklist items themselves are not tagged twice. |

### Unit B - firmware / PlatformIO / deploy (`skills/embedded-firmware/SKILL.md`, `skills/platformio-arduino/SKILL.md`, `skills/robot-deploy/SKILL.md`)

Scope: skills/embedded-firmware/SKILL.md, skills/platformio-arduino/SKILL.md, skills/robot-deploy/SKILL.md (hardware/firmware/OTA rules only).
Line numbers are post-edit (the header line added under each title shifts the originals by +2).
"Grade" = best tier attached; "+경험칙" means part of the rule is still unsourced.
Count: 63 rules tagged — T1 3 · T2 29 (2 of them only `부품별 데이터시트`) · 경험칙-only 31 · T3 0 · rules carrying a 유료 표준 tag 6.
Skipped as out of scope (pure Docker/systemd/ROS CI/toolchain advice, no hardware constraint): robot-deploy.md:14-17, 21-22, 27, 38-39. Workflow steps embedded-firmware.md:14-16, 18 are process, not rules (only :17 tagged because it names an RTOS API).

| file:line | rule (short) | grade | source ID + section | evidence quote / note |
|---|---|---|---|---|
| embedded-firmware:17 | measure with size/.map/uxTaskGetStackHighWaterMark | T2 | FreeRTOS-Kernel-task.h §uxTaskGetStackHighWaterMark | "Returns the high water mark of the stack associated with xTask. That is, the minimum free stack space there has been" |
| embedded-firmware:22 | volatile / atomics for ISR-shared data | 경험칙 + 유료 | ISO/IEC 9899 (paid) | No free official doc opened. |
| embedded-firmware:23 | short ISR, xQueueSendFromISR + portYIELD_FROM_ISR | T2 | FreeRTOS-Kernel-queue.h §xQueueSendFromISR / xQueueSendToFrontFromISR | "If xQueueSendToFrontFromISR() sets this value to pdTRUE then a context switch should be requested before the interrupt is exited." "Keep ISRs short" itself = 경험칙. |
| embedded-firmware:24 | check every HAL return code | 경험칙 + 유료 | MISRA C:2012 (paid) | — |
| embedded-firmware:25 | feed WDT from main control path, not timer ISR | T2 (ESP32 part) + 경험칙 | Espressif-ESP-IDF-WDT §Task Watchdog Timer (TWDT) | "esp_task_wdt_reset() should be called from the task to feed the TWDT." STM32 IWDG / "never from timer ISR" part: no vendor doc opened. |
| embedded-firmware:26 | I2C stuck-bus clock-out (+ debounce, timeouts) | T1 + 경험칙 | NXP-UM10204 §3.1.16 Bus clear | "If the data line (SDA) is stuck LOW, the controller should send nine clock pulses." Debounce/timeout = 경험칙. Note spec also says SCL stuck → HW reset or power-cycle. |
| embedded-firmware:27 | static allocation, FreeRTOS static APIs | T2 + 경험칙 | FreeRTOS-Kernel-task.h §xTaskCreate/xTaskCreateStatic | "xTaskCreateStatic() therefore allows a task to be created without using any dynamic memory allocation." "no malloc after init" policy = 경험칙. |
| embedded-firmware:31 | no printf in ISR; vTaskDelay not HAL_Delay | T2 + 경험칙 | FreeRTOS-Kernel-task.h §vTaskDelay | "Delay a task for a given number of ticks. The actual time that the task remains blocked depends on the tick rate." printf/HAL_Delay part = 경험칙 (ST HAL doc not opened). Header also notes xTaskDelayUntil for fixed-frequency tasks. |
| embedded-firmware:32 | FP in ISRs needs automatic FP context save | T2 | Arm-DAI0298A §4.2 Case 2, §(p.8) Table 2 | "If any interrupt handler uses the FPU … the automatic saving feature must be enabled by setting ASPEN=1." **의미 변경** — see below. |
| embedded-firmware:33 | mutex (priority inheritance) not binary semaphore | T2 | FreeRTOS-Kernel-semphr.h §xSemaphoreCreateMutex, §xSemaphoreCreateBinary | Mutex: "This type of semaphore uses a priority inheritance mechanism". Binary: "semaphore does not use a priority inheritance mechanism." |
| embedded-firmware:34 | never ship dev signing keys | T2 | MCUboot-imgtool §Incorporating the public key into the code; Espressif-ESP-IDF-SecureBootV2 (조항 미확인) | MCUboot: "Since this private key is widely distributed, it should never be used for production." ESP: "For production environments, we recommend generating the key pair using OpenSSL or another industry-standard encryption program." (heading not identified) |
| embedded-firmware:39 | LL/registers in hot paths, HAL for init | 경험칙 | — | ST UM1725 not opened. |
| embedded-firmware:40 | DMA above ~1 kB/s; UART DMA circular + IDLE | 경험칙 | — | Number is a heuristic; no ST doc opened. |
| embedded-firmware:41 | hard fault: SCB->CFSR, stacked PC/LR | T2 | Arm-Keil-AN209 p.8 (CFSR), p.13 (handler/stack frame) | "The CSFR register can be grouped into three status registers for: Usage Fault, Bus Fault, and Memory Management Fault." `-g3 -Og` = 경험칙 (untagged sub-clause). Note: AN209 warns on Cortex-M7 BusFault the stacked PC may show a different context. |
| embedded-firmware:44 | pin tasks; WiFi/BT on core 0 | T2 | Espressif-ESP-IDF-Speed §Built-in Task Priorities | "Wi-Fi Driver task has high priority (23) and is pinned to Core 0 by default ( configurable )." **의미 변경** — see below. |
| embedded-firmware:45 | esp_timer µs, NVS config, enable TWDT | T2 | Espressif-ESP-IDF-esp_timer (조항 미확인); Espressif-ESP-IDF-NVS §Introduction; Espressif-ESP-IDF-WDT §TWDT | esp_timer: "Time resolution: one microsecond". NVS: "designed to store key-value pairs in flash." TWDT: "used to monitor particular tasks, ensuring that they are able to execute within a given timeout period." |
| embedded-firmware:46 | ESP OTA: two app partitions + rollback | T2 | Espressif-ESP-IDF-OTA §OTA Process Overview, §App Rollback | "OTA requires configuring the Partition Tables of the device with at least two OTA app slot partitions" / "If the diagnostics are successful, the application should call esp_ota_mark_app_valid_cancel_rollback()" |
| embedded-firmware:49 | Zephyr: devicetree + Kconfig | T2 + 경험칙 | Zephyr-dt-vs-kconfig §Devicetree versus Kconfig | "Use devicetree to describe hardware and its boot-time configuration … Use Kconfig to configure software support". "never bypass with raw registers" = 경험칙. |
| embedded-firmware:50 | MCUboot: prod keys, signing, version monotonicity, rollback | T2 | MCUboot-imgtool §Incorporating the public key into the code; MCUboot-design §Downgrade prevention, §Boot swap types | "enforces that the new image must have a higher version/security counter number than the image it is replacing" |
| embedded-firmware:54 | low-power order of wins | 경험칙 | — | — |
| embedded-firmware:55 | event-driven wake; measure with profiler | 경험칙 | — | — |
| embedded-firmware:59 | PWM-triggered current ADC sampling | 경험칙 | — | No ST/TI motor-control app note opened. |
| embedded-firmware:60 | boot disarmed until calib/offset/encoder OK | 경험칙 | — | — |
| embedded-firmware:61 | no auto closed-loop at power-up | 경험칙 + 유료 | ISO 14118, IEC 60204-1 (paid) | — |
| embedded-firmware:62 | encoder check per cycle → gate disable | 경험칙 | — | — |
| embedded-firmware:63 | HW over-current primary; regs readback; UVLO reset | T2 (부품별 데이터시트) + 경험칙 | 부품별 데이터시트 | Rule itself says "check datasheet" for SPI-driver reset after UVLO; no specific gate-driver datasheet opened. |
| embedded-firmware:64 | HW brake chopper/clamp for regen | 경험칙 | — | — |
| embedded-firmware:65 | temp derate/trip; failed read = fault | 경험칙 | — | — |
| embedded-firmware:66 | comms watchdog, holding brake, short-brake limits | T2 (부품별 데이터시트) + 경험칙 | 부품별 데이터시트 | Rule says "per datasheet" for short-brake current. |
| embedded-firmware:67 | fault tiers; stop Cat 0/1; latch | 경험칙 + 유료 | IEC 60204-1 (paid) | Stop-category definitions not read. |
| embedded-firmware:68 | E-stop HW path, NC loop, return to disabled | 경험칙 + 유료 | ISO 13850, IEC 60204-1, IEC 61800-5-2 (paid) | — |
| embedded-firmware:69 | multi-turn lost → block position modes | 경험칙 | — | — |
| embedded-firmware:71 | Sources → Examples (T4) | T4 (rename only) | — | Renamed, contents kept. |
| embedded-firmware:75 | cell protections autonomous in gauge/AFE | T2 + 유료 | TI-SLUUBT5C §3.1, §4.1 | "The BQ40Z80 provides recoverable protection. When the protection is triggered, charging and/or discharging is disabled." Shows the device capability (bq40z80 example), not a general mandate. |
| embedded-firmware:76 | host reads alarm bits, stops before trip | T2 + 경험칙 | TI-SLUUBT5C §3.1 | Alarm flags exist: "BatteryStatus()[TCA][TDA][FD][OCA][OTA] is set according to the type of safety protections." Stop-before-trip policy = 경험칙. |
| embedded-firmware:77 | threshold + delay + recovery; golden file | T2 + 경험칙 | TI-SLUUBT5C §3.2 (CUV table) | Table rows: "Trip Min cell voltage1..7 ≤ CUV:Threshold for CUV:Delay duration" / "Min cell voltage1..7 ≥ CUV:Recovery". Version-control policy = 경험칙. |
| embedded-firmware:78 | PF latches; not host-clearable; seal | T2 | TI-SLUUBT5C §4.1, §15.4.1, Table 18-1 (§18.1.26) | "Once in SEALED mode, the gauge can never permanently return to UNSEALED or FULL ACCESS modes." Table 18-1: 0x0029 PermanentFailureData Reset — "Available in SEALED Mode" column is "—" (vs "Yes" for ShutdownMode). bq40z80-specific. |
| embedded-firmware:79 | balancing configured in gauge | T2 + 경험칙 | TI-SLUUBT5C §8.2 | "The BQ40Z80 is required to be in RELAX mode before it can determine if the cells are unbalanced". "no host balancing" = 경험칙. |
| embedded-firmware:80 | SMBus PEC incl. address/RW; bound block len; timeout | T1 + 경험칙 | SMIF-SMBus-3.2 §6.4, §6.5.7, §4.2.2 | "The PEC is a CRC-8 error-checking byte, calculated on all the message bytes (including addresses and read/write bits)." "A Block Read or Block Write is allowed to transfer a maximum of 255 data bytes." tTIMEOUT 25–35 ms (§4.2.2 table). Spec makes PEC optional; "on all transfers" is project policy. Stale-data rule = 경험칙. |
| embedded-firmware:81 | charger clamps to own limits; stop on lost comms/alarm | T1 | SBS-SBC-1.1 §5, §5.1.1 Note 2, §6.1.2 | "supply the programmatic maximum current if the request is greater than its programmatic maximum" / "When the Smart Battery Charger detects that it has lost communications, it is required to immediately stop charging" / "All Smart Battery Chargers must discontinue charging upon receipt of an AlarmWarning() message if the error indicates that charging should be terminated." |
| embedded-firmware:82 | UVLO on battery safety devices; RX UVLO = STOP | 경험칙 | — | — |
| embedded-firmware:84 | Sources → Examples (T4) | T4 (rename only) | — | Renamed, contents kept. |
| embedded-firmware:88 | host unit tests | 경험칙 | — | — |
| embedded-firmware:89 | GPIO+LA timing; stack HWM; CPU load | T2 + 경험칙 | FreeRTOS-Kernel-task.h §uxTaskGetStackHighWaterMark | Same quote as :17. |
| platformio-arduino:30 | one [env:...] per board; share in [env] | T2 | PlatformIO-env §Common [env], §Working [env:NAME] | "A working environment in PlatformIO is defined using the [env:NAME] syntax." |
| platformio-arduino:31 | pin library versions @^x.y | T2 | PlatformIO-pkg-install §Options -l/--library (Tip) | "We highly recommend pinning a package to a Registry: Specific Version and to prefix the version with the ^ (caret) symbol." "break builds months later" = 경험칙 wording. |
| platformio-arduino:32 | build_flags; esp32_exception_decoder | T2 | PlatformIO-device-monitor §Built-in Filters | "esp32_exception_decoder Custom filter for Espressif 32 which decodes crash exception". build_flags example seen on PlatformIO-env page. |
| platformio-arduino:45 | no delay() in loop; millis() timers | T2 | Arduino-ref-delay §Notes and Warnings; Arduino-ref-millis §Description; Arduino-ex-BlinkWithoutDelay | delay: "No other reading of sensors, mathematical calculations, or pin manipulation can go on during the delay function". millis: "This number will overflow (go back to zero), after approximately 50 days." Example uses `currentMillis - previousMillis >= interval` (same form as rule). |
| platformio-arduino:49 | state machine for >2 modes | 경험칙 | — | — |
| platformio-arduino:50 | debounce 25–50 ms; rate-limit prints | T2 (50 ms only) + 경험칙 | Arduino-ex-Debounce | `unsigned long debounceDelay = 50;    // the debounce time; increase if the output flickers`. 25 ms lower bound = 경험칙. |
| platformio-arduino:51 | F() macro on AVR | T2 | Arduino-ref-PROGMEM §The F() macro | "the string to be printed is normally saved in RAM. If your sketch prints a lot of stuff on the Serial Monitor, you can easily fill the RAM." |
| platformio-arduino:52 | handle sensor-not-found / NaN | 경험칙 | — | — |
| platformio-arduino:56 | WiFi.onEvent reconnect; never block on WiFi.begin | 경험칙 | — | arduino-esp32 WiFi docs not opened. |
| platformio-arduino:57 | version-tag config struct | 경험칙 | — | — |
| platformio-arduino:58 | buffer SD writes; card-removed | 경험칙 | — | — |
| platformio-arduino:62 | graduate off Arduino for OTA rollback etc. | 경험칙 | — | See 불일치 의심. |
| robot-deploy:26 | firmware CI; signed release | 경험칙 | — | — |
| robot-deploy:28 | HIL on self-hosted bench runner | 경험칙 | — | — |
| robot-deploy:32 | OTA non-negotiables: A/B, prod-key signing, version check, self-test + auto rollback | T2 | MCUboot-design §Boot swap types, §Downgrade prevention; MCUboot-imgtool §Incorporating the public key into the code; Espressif-ESP-IDF-OTA §App Rollback, §Anti-rollback | MCUboot: "This allows device firmware to make test swaps permanent only after performing a self-test routine." ESP: "Anti-rollback prevents rollback to application with security version lower than one programmed in eFuse of chip." |
| robot-deploy:33 | staged rollout bench → canary → fleet | 경험칙 | — | — |
| robot-deploy:34 | FW version in every heartbeat | 경험칙 | — | — |
| robot-deploy:43 | protocol versions compatible | 경험칙 | — | — |
| robot-deploy:44 | rollback path tested | 경험칙 | — | — |
| robot-deploy:45 | config/calibration migrate | 경험칙 | — | — |
| robot-deploy:46 | E-stop verified on canary | 경험칙 | — | — |

### Unit C - bus / PCB (`skills/hw-debug/SKILL.md`, `skills/kicad-pcb/SKILL.md`)

Scope: `skills/hw-debug/SKILL.md`, `skills/kicad-pcb/SKILL.md`. Line numbers are post-edit.
Grade column = highest tier present on the line; secondary tags listed in the source column.
Not tagged (policy/tooling, not hardware rules): hw-debug L23 (Windows port tools), L43 (CAN tools); kicad-pcb L31 waiver policy, L23/L27 git/out-dir policy, KiCAD MCP section (L90–100), "Never from Claude" (L101–104), hw-safety-reviewer routing (L88).

| file:line | rule (short) | grade | source ID + section | evidence quote / note |
|---|---|---|---|---|
| hw-debug:15 | intermittent → power/ground/EMI/race | 경험칙 | — | no public source searched out |
| hw-debug:20 | UART common causes (baud, TX/RX, GND, level) | 경험칙 | — | "90% of failures" statistic removed (의미 변경 #1) |
| hw-debug:21 | garbage chars → clock; internal RC drifts | T2 | ST-RM0090 §6.2.2 | "each device is factory calibrated by ST for 1% accuracy at TA= 25 °C" (STM32F4 example; other MCUs per datasheet) |
| hw-debug:22 | field failure → ground loops, termination; RS-485 for long runs | T2 | TI-SLLA272 §6 §9 §11 | §11: "the designer must assume that large ground potential differences (GPD) exist" |
| hw-debug:27 | pull-up sizing | T1 (+경험칙) | NXP-UM10204 §7.1; 2.2k–10k range = 경험칙 | "This capacitance limits the maximum value of Rp due to the specified rise time." Rp(min) from "minimum sink current of 3 mA" (Sm/Fm). 의미 변경 #2 |
| hw-debug:28 | SDA stuck → 9 clocks | T1 | NXP-UM10204 §3.1.16 | "If the data line (SDA) is stuck LOW, the controller should send nine clock pulses." 의미 변경 #3 |
| hw-debug:29 | 7-bit vs 8-bit address | T1 | NXP-UM10204 §3.1.10 | "This address is seven bits long followed by an eighth bit which is a data direction bit (R/W)" |
| hw-debug:30 | long wires → 100 kHz, stronger pull-ups, shield | T1 | NXP-UM10204 §5, §7.1, §7.5 | §5 "Standard-mode (Sm), with a bit rate up to 100 kbit/s"; §7.5 "If the bus lines are shielded (shield connected to VSS), interference is minimized." |
| hw-debug:31 | SMBus timeout + PEC covers address | T1 (+T2 부품별) | SBS-SMBus-3.3.1 §4.2.2, §6.4, App. C Table 17 | §6.4 "The PEC is a CRC-8 error-checking byte, calculated on all the message bytes (including addresses and read/write bits)." Table 17: "0001 011 X Smart Battery" (=0x0B). Gauge sleep NACK → 부품별 데이터시트 |
| hw-debug:35 | SPI CPOL/CPHA first | T2 (+경험칙 order) | ST-RM0090 §28.3.1 | "Four possible timing relationships may be chosen by software, using the CPOL and CPHA bits" |
| hw-debug:36 | multi-slave CS / MISO tri-state | 경험칙 | — | not sourced |
| hw-debug:37 | high-speed failures → reduce clock, check ringing | 경험칙 | — | not sourced |
| hw-debug:41 | two 120 Ω terminators, ~60 Ω, same bitrate + sample point (~87.5%) | T2 (+유료, 경험칙) | TI-SLOA101 §5; MCHP-PIC18F-Q84-DS §38.3.3.7; ISO 11898-2 유료 | SLOA101: "terminated at both ends with 120-Ω resistors". Microchip: "Use the same Nominal Sample Point (NSP) and Data Sample Point (DSP) in all nodes". ~60 Ω = arithmetic of 2×120 Ω parallel (not quoted). 87.5% number: no official public source opened → 경험칙 |
| hw-debug:42 | single node never ACKed | T2 (+유료) | TI-SLOA101 §3.1 | "Every node receiving an accurate message overwrites this recessive bit ... with a dominate bit" (single-node consequence inferred) |
| hw-debug:47 | release DE on TC, not TXE/DMA | T2 (+경험칙) | ST-RM0090 §30.3.2, §30.6.1 | "If a frame is transmitted (after the stop bit) and the TXE bit is set, the TC bit goes high." HW-DE preference and DE time bound = 경험칙 |
| hw-debug:48 | last byte corrupted / first byte lost diagnosis | 경험칙 | — | inference from L47; not separately sourced |
| hw-debug:49 | termination at ends only, 120 Ω, fail-safe bias | T2 (+유료) | TI-SLLA272 §6, §7 | "the cable trunk is commonly terminated with 120-Ω resistors, one at each cable end"; §7 external failsafe = "resistive voltage divider". Bias polarity (A up/B down) not extractable from Figure 7-1 text — rule already defers to transceiver datasheet |
| hw-debug:50 | no data → A/B swap, missing reference, DE stuck | T2 (+경험칙) | TI-SLLA272 §11 | ground reference per §11; vendor A/B labeling inconsistency = 경험칙 |
| hw-debug:51 | clear UART error flags; ORE lock-up | T2 | ST-RM0090 §30.6.1 | ORE: "An interrupt is generated if RXNEIE=1 ... cleared by a software sequence (an read to the USART_SR register followed by a read to the USART_DR register)" |
| hw-debug:52 | parser timeout + checksum drop | 경험칙 | — | Modbus serial spec not fetched from official host (see Fetch failures) |
| hw-debug:53 | LA on TX+DE+RX; scope A–B both ends | 경험칙 | — | |
| hw-debug:55 | T4 Sources line renamed | T4 (example) | RoMeLaUCLA repos | renamed to `Examples (T4, 사례 — 규칙 근거 아님):` contents unchanged |
| hw-debug:59 | can't attach: low-power, RDP | T2 | ST-RM0090 §38.16.1, §3.7.3 | "In Stop mode, the bit DBG_STOP must be previously set by the debugger." §3.7.3 = RDP section exists (heading read, body not quoted) |
| hw-debug:60 | CFSR/HFSR, stacked PC | T2 | ST-PM0214 §2.3.7, §2.4.3, §4.4.10, §4.4.14 | Table 20 "Fault status and fault address registers"; §4.4.10 "Configurable fault status register (CFSR; UFSR+BFSR+MMFSR)" |
| hw-debug:61 | prefer RTT/ITM over UART printf | 경험칙 | — | |
| hw-debug:65 | LA for protocol, scope for SI | 경험칙 | — | |
| hw-debug:66 | trigger on the failure | 경험칙 | — | |
| hw-debug:67 | GPIO toggle instrumentation | 경험칙 | — | |
| kicad-pcb:10 | numeric limits per datasheet/fab/project rules | T2 (placeholder) + 유료 | 부품별 데이터시트, 제조사 공정 규격; IPC-2221/2152 유료 | rule explicitly defers to datasheet/fab |
| kicad-pcb:21 | flags per KiCad 9.0 CLI docs | T1 | KiCad-CLI-9.0 | page opened, all flags below checked against usage lines |
| kicad-pcb:22 | fab capability sheet sets DRC | T2 (placeholder) | 제조사 공정 규격 | |
| kicad-pcb:31 | ERC exit 0/5 | T1 | KiCad-CLI-9.0 §Schematic ERC | "The exit code is 0 if no violations are found, and 5 if any violations are" (found) |
| kicad-pcb:34 | DRC --schematic-parity | T1 | KiCad-CLI-9.0 §PCB DRC | "--schematic-parity  Test for parity between PCB and schematic." "needs schematic next to the PCB" not stated in doc → 조항 미확인 for that clause |
| kicad-pcb:36 | BOM: no --format; --preset/--format-preset | T1 | KiCad-CLI-9.0 §Schematic bill of materials export | usage line lists `[--preset PRESET] [--format-preset FMT_PRESET]`, no `--format` |
| kicad-pcb:37 | footprint/pinout/ratings vs datasheet | T2 (placeholder) | 부품별 데이터시트 | |
| kicad-pcb:42 | gerbers/drill/pos commands | T1 | KiCad-CLI-9.0 §PCB Gerber export (one layer per file), §PCB drill file export, §PCB position file export | drill: "Options are excellon (default) or gerber."; pos: `--side` "front, back, or both (default)", `--format` "ascii (default), csv", `--units` "in (default) or mm" |
| kicad-pcb:43 | inspect gerbers in viewer | 경험칙 | — | |
| kicad-pcb:52 | reverse-polarity protection, loss | T2 | TI-SLVA139 p.1; 부품별 데이터시트 | "The simplest protection against reverse battery protection is a diode in series with the battery"; forward-drop disadvantage on same page |
| kicad-pcb:53 | fuse/limit; inrush; pre-charge | T2 (+경험칙) | TI-SLVA670 §1 | "Inrush current can also be generated when a capacitive load is switched onto a power rail" ; pre-charge mandate = 경험칙 |
| kicad-pcb:54-56 | decoupling at pins, short returns | T2 | TI-SLVA959 §1.2, §5.1, §5.3 | §5.3.1 "placing capacitors as close as possible to the power input pins of the device and ground pins" — see 불일치 의심 #1 (bulk) |
| kicad-pcb:57 | regen hardware sink | T2 (조항 미확인) + 경험칙 | TI-SSZTCH8 | "A TVS clamping method or other dynamic braking method can be a good way to reduce VM pumping." BMS CHG-FET scenario = 경험칙 |
| kicad-pcb:60 | high di/dt loop small | T2 (+경험칙) | TI-SLVA959 §6.3.2 | "minimizing the overall loop inductance of the high current path is critical"; "adjacent layers" not in source → 경험칙 |
| kicad-pcb:61 | Kelvin, paired sense traces, away from switch nodes | T2 | TI-SLVA959 §7.6, §7.7, §7.9 | "Use Kelvin connections"; "Routing of the sense signals must be done using a differential pair."; "do not route noise-sensitive traces parallel to noisy (switching) signals" |
| kicad-pcb:62 | gate loop short/paired, bootstrap close, gate R | T2 | TI-SLUA618 §3.1; TI-SLVA959 §5.2 | SLUA618: "parasitic inductance due to the loop formed by the gate drive and ground return traces"; SLVA959: "Place these capacitors as close to the motor drive device as possible." |
| kicad-pcb:63 | EN/PWM pulled to off | 경험칙 | — | |
| kicad-pcb:64 | switch node copper; thermal path | T2 | TI-SLVA959 §2, §6.3.1; 부품별 데이터시트 | §6.3.1 "The switch node is the most critical signal to be routed in the half-bridge configuration" |
| kicad-pcb:65 | NTC near hot parts | 경험칙 | — | |
| kicad-pcb:68 | BMS sense lines per datasheet | T2 (placeholder) + 경험칙 | 부품별 데이터시트 | |
| kicad-pcb:69 | FET orientation / body diode | 경험칙 | — | |
| kicad-pcb:72-73 | termination only at bus ends; switchable | T2 (+유료) | TI-SLOA101 §5; TI-SLLA272 §6 | see 불일치 의심 #2 |
| kicad-pcb:74 | ESD/TVS at connector, short ground | T2 (+유료) | TI-SLVA680 §2.1, §2.4 | "Place the TVS as near to the connector as design rules allow"; (§2.1 bullet list); §2.4: "with one VIA immediately adjacent to the ground pin of the TVS" |
| kicad-pcb:75 | transceiver decoupling, fail-safe, isolation creepage | T2 (+유료) | TI-SLLA272 §7, §11; 부품별 데이터시트 | §11 isolators "prevent current flow between remote system grounds"; creepage value per isolator datasheet |
| kicad-pcb:78 | keyed/locking connectors | 경험칙 | — | |
| kicad-pcb:79 | connector current per pin | T2 (placeholder) | 부품별 데이터시트 | |
| kicad-pcb:81 | test points | 경험칙 | — | |
| kicad-pcb:84 | E-stop in hardware | 유료 + 경험칙 | ISO 13850 / IEC 60204-1 / ISO 13849-1 미열람 | no free official source opened |
| kicad-pcb:85 | E-stop NC loop | 유료 + 경험칙 | ISO 13850 / IEC 60947-5-5 미열람 | |
| kicad-pcb:86 | assertion delay bounded | 경험칙 | — | |
| kicad-pcb:87 | safety signals not shared / mis-mate | 경험칙 | — | |
| kicad-pcb:49 | checklist names every "Power path & protection" / "E-stop / safety circuit" item; generic wording never replaces an item name | 경험칙 | — | added 4차, wording 7차 |

### Unit D - RT / memory preflight (8차 수정, 2026-12-20)

Rules added in 8차 수정, revised in 9차 수정. Line numbers are post-9차-edit. Sources marked † were opened in this pass (raw text via curl: FreeRTOS headers, man7.org HTML stripped locally, docs.ros.org HTML stripped locally, rt-tests man source); quotes are char-checked against those local copies.

| file:line | rule (short) | grade | source ID + section | evidence quote / note |
|---|---|---|---|---|
| embedded-firmware:88 | scope: RTOS / RT core / multi-core changes run the 4-step preflight; baseline not skippable | 경험칙 | — | process rule |
| embedded-firmware:90 | baseline numbers with command, build config, load scenario recorded | 경험칙 | — | |
| embedded-firmware:91 | flash/RAM per region via size tool + `.map` | 경험칙 | — | |
| embedded-firmware:92 | heap free + min-ever-free after worst-case run; per platform: FreeRTOS heap_4/5 `vPortGetHeapStats`, heap_3 wraps malloc; ESP-IDF `esp_get_minimum_free_heap_size`, `heap_caps_get_info` | T2 (+경험칙) | FreeRTOS-Kernel-portable.h† §xPortGetMinimumEverFreeHeapSize, §HeapStats_t; 9차: FreeRTOS-Kernel-MemMang† heap_3.c/heap_4.c/heap_5.c; Espressif-ESP-IDF-MiscSystem† §esp_get_minimum_free_heap_size; Espressif-ESP-IDF-HeapAlloc† §heap_caps_get_info | 9차: heap_3.c "relies on the compilers own malloc() and free() implementations"; `void vPortGetHeapStats( HeapStats_t * pxHeapStats )` in heap_4.c and heap_5.c only; ESP-IDF: "esp_get_minimum_free_heap_size() returns the minimum size of free heap memory that has ever been available". 8차: `size_t xPortGetMinimumEverFreeHeapSize( void )`; HeapStats_t `xMinimumEverFreeBytesRemaining`: "The minimum amount of total free memory (sum of all free blocks) there has been in the heap since the system booted." Worst-case-run requirement → 경험칙. |
| embedded-firmware:93 | per-task stack HWM after worst-case load in a stated unit: vanilla FreeRTOS words, ESP-IDF bytes, Zephyr thread analyzer / `k_thread_stack_space_get`; stack headroom % = HWM / depth × 100, same unit | T2 (+경험칙) | FreeRTOS-Kernel-task.h† §uxTaskGetStackHighWaterMark, §xTaskCreate; 9차: Espressif-ESP-IDF-FreeRTOS-IDF† §Task Creation, §uxTaskGetStackHighWaterMark; Zephyr-ThreadAnalyzer†; Zephyr-Threads† §Querying stack usage | 9차: ESP-IDF "in IDF FreeRTOS, the task stack sizes are specified in bytes"; HWM "in bytes (as opposed to words in the standard FreeRTOS documentation)"; Zephyr "k_thread_stack_space_get() reports the number of unused bytes". Stack headroom formula 검산함 (python3): 1024 B / 4096 B → 25.0 %; 128 words / 512 words → 25.0 %; mixed 128 words / 2048 B → 6.25 % (the error the same-unit rule prevents). 8차: "the minimum free stack space there has been (in words, so on a 32 bit machine a value of 1 means 4 bytes) since the task started"; xTaskCreate: "uxStackDepth The size of the task stack specified as the number of" [variables]. Port units, MSP painting → 경험칙. |
| embedded-firmware:94 | DMA/static buffers: size + region (DMA-capable, cache) | 경험칙 | — | |
| embedded-firmware:95 | task table incl. ESP32 core pinning + radio core from sdkconfig | T2 (+경험칙) | Espressif-ESP-IDF-Speed §Built-in Task Priorities | reused existing citation (not reopened in 8차) |
| embedded-firmware:96 | IRQ priority map vs `configMAX_SYSCALL_INTERRUPT_PRIORITY`; FromISR ISRs numerically ≥ that value, never default 0; compare in one encoding (shifted vs HAL unshifted / `configLIBRARY_MAX_SYSCALL_INTERRUPT_PRIORITY`); tick rate | T2 (+경험칙) | 9차: FreeRTOS-Kernel-ARM_CM4F-port.c† §vPortValidateInterruptPriority | "ISR safe FreeRTOS API functions must *only* be called from interrupts that have been assigned a priority at or below configMAX_SYSCALL_INTERRUPT_PRIORITY"; "Interrupts that  use the FreeRTOS API must not be left at their default priority of  zero" (double spaces as in source). CM4F port only. Encoding/HAL/CubeMX macro, tick rate → 경험칙 (ST HAL not opened). |
| embedded-firmware:97 | heterogeneous multi-core: peripheral/IRQ ownership, shared-memory MPU/cache attributes | 경험칙 | — | |
| embedded-firmware:98 | headroom policy: project margins; none → raw numbers + "margin 미정의" + ask; no universal %; headroom % formula | 경험칙 | — | Formula (capacity − used) / capacity × 100 검산함: 65536/49152 → 25.0 %; used = capacity → 0 %; used = 0 → 100 % (python3). HWM words→bytes: 100 words × 4 = 400 B (task.h example). |
| embedded-firmware:99 | after: same method, fill report table, regression flags, board timing (GPIO + LA) when RT path changes | 경험칙 | — | 9차: decorative task.h tag removed (the HWM source is cited at ef:93). |
| embedded-firmware:101 | who measures: executor returns host rows + exact on-target commands; on-target measurement main-session-only with user approval | 경험칙 | — | 9차; mirrors CLAUDE.md hardware overlay |
| embedded-firmware:103 | mandatory report block (lines 103–112): table always present, "out of scope" never removes it; host rows filled (stack words→bytes, static heap budget vs `configTOTAL_HEAP_SIZE`, priority/core/IRQ map, period, size); board rows 측정 불가 + command; status values; hw-safety-reviewer before done | 경험칙 | — | 9차; from behaviour test R1. words→bytes × 4 on 32-bit vanilla FreeRTOS per task.h (ef:93). |
| embedded-firmware:100 | no board/tool → 측정 불가 + reason + commands; 호스트 검증만, 보드 미검증; labels 확인함/추정/모름 | 경험칙 | — | aligned with honest-reporting |
| ros2-dev:63 | scope: same 4 steps for Linux RT / ros2_control / DDS | 경험칙 | — | process rule |
| ros2-dev:66 | kernel: `uname -r/-v`, `CONFIG_PREEMPT_RT` | T2 (+경험칙) | Linux-man-sched.7† §Real-time features in the mainline Linux kernel; ROS2-Jazzy-RealTime† §Latency | sched(7): "The real-time capabilities can be enabled with the option CONFIG_PREEMPT_RT"; ROS: "If you’re running a vanilla Linux system and you don’t have the RT_PREEMPT kernel installed, you probably won’t be able to meet the real-time goal". `/boot/config-*` path → 경험칙; 9차 `/proc/config.gz`, `/sys/kernel/realtime` → 추정 (not opened). |
| ros2-dev:67 | CPU isolation, IRQ affinity, governor | 경험칙 | — | no kernel-parameters doc opened |
| ros2-dev:68 | `chrt`/`taskset` per RT thread; rtprio limit (not 99); RT throttling | T2 | ROS2-Jazzy-RealTime† §Setting permissions for the scheduler; Linux-man-sched.7† §Privileges and resource limits, §Limiting the CPU usage of real-time and deadline processes | ROS: "do NOT set the limit to 99"; sched(7): "the RLIMIT_RTPRIO resource limit defines a ceiling on an unprivileged thread's static priority for the SCHED_RR and SCHED_FIFO policies"; `/proc/sys/kernel/sched_rt_runtime_us` listed. |
| ros2-dev:69 | mlockall after init + stack prefault, no fork after lock, memlock limit, RSS/VmLck, page faults 0 after init, no RT-loop allocation | T2 (+경험칙) | Linux-man-mlock.2† §NOTES; ROS2-Jazzy-RealTime† §Background, §Run the tests, §Adjust permissions for memory locking | mlock(2): "Real-time processes that are using mlockall() to prevent delays on page faults should reserve enough locked stack pages before entering the time-critical section"; "it is crucial not to invoke fork(2) after an mlockall() or mlock() operation". ROS: "we must avoid nondeterministic operations in the execution path, things like: pagefault events, dynamic memory allocation/deallocation". `ps`/`/proc` commands → 경험칙; 9차 per-thread `/proc/<pid>/task/<tid>/stat` minflt/majflt, glibc `mallopt(M_TRIM_THRESHOLD, -1)` / `M_MMAP_MAX = 0`, no `system()`/`popen()` → 경험칙 (proc(5), mallopt(3) not opened). |
| ros2-dev:70 | RMW, QoS (reliability, history/depth, deadline), SHM transport, executor, preallocated msgs, ros2_control rate/thread | T2 (+경험칙) | ROS2-Jazzy-QoS† §QoS policies | History/Depth/Reliability/Deadline listed ("Deadline — Duration: the expected maximum amount of time between subsequent messages being published to a topic"). Transport/executor/ros2_control → 경험칙. 9차: reliability/durability/deadline from `ros2 topic info -v`, history kind + depth from code / QoS override YAML → 경험칙 / 추정 (CLI output not checked). |
| ros2-dev:71 | headroom policy as embedded-firmware step 2 | 경험칙 | — | |
| ros2-dev:72 | after: same method, table, flags; loop histogram / cyclictest (`-q`, `--affinity=`, safe state, main session, prio vs controller); report max not only mean | T2 (+경험칙) | rt-tests-cyclictest.8† §OPTIONS; ROS2-Jazzy-RealTime† §Latency | cyclictest.8: `-m, --mlockall` "Lock current and future memory allocations to prevent being paged out"; `-p, --prio`, `-a, --affinity`, `-i, --interval`, `-h, --histogram`, `-D, --duration`. ROS: "our average latency was really good in this run, but the maximum latency was unacceptable". 9차: `-q, --quiet` and `-a, --affinity[=PROC-SET]` (optional argument → `--affinity=<cpu>`) from cyclictest.8†; safe-state / main-session / prio-relative-to-controller → 경험칙. |
| ros2-dev:74 | who measures: executor returns host rows + on-target commands; on-target main-session-only with user approval | 경험칙 | — | 9차 |
| ros2-dev:76 | mandatory report block (lines 76–85): table always present, "out of scope" never removes it; host rows (period/`update_rate`, QoS, priority/affinity/executor as written, RMW); board rows 측정 불가 + command; hw-safety-reviewer before done | 경험칙 | — | 9차; from behaviour test R2 |
| ros2-dev:73 | no target → 측정 불가 + commands; labels | 경험칙 | — | |
| robot-deploy:47 | release: RT kernel/limits/affinity/memlock match measured baseline; mismatch or no baseline blocks rollout | 경험칙 | — | |
| HW:36 | item 17: host-producible numbers (size/.map, priority/IRQ/affinity map, QoS/RMW/config diff, on-target baseline if any) before the verdict; board-only after-numbers go to return item 4; ≥ FIX BEFORE ON-TARGET TEST for unexplained priority/affinity/QoS change, headroom below margin, new RT-path allocation, missing host table | 경험칙 | — | 9차 reworded (review S1) |

## 의미 변경 (meaning changes, all)

### Unit A - safety rules

1. **HMI:77 touch targets.**
   - Before: `platform minimums (Apple HIG 44 pt, Material 48 dp, WCAG 2.5.5 AAA 44 CSS px)`
   - After: `platform sizes (Apple HIG 44 pt default control size — HIG minimum is 28 pt, Android/Material 48 dp, WCAG 2.5.5 AAA 44 CSS px)`
   - Source: the APPLE-HIG-Accessibility table row "iOS, iPadOS | 44x44 pt | 28x28 pt". Its columns are "Default control size | Minimum control size". 44 pt is Apple's default control size, not its minimum, so the old wording misstated it.
   - "Material" became "Android/Material" because the 48 dp text I actually read is on developer.android.com. The m3.material.io page did not render.
   - The design intent ("use large targets; 24 px is too small") is unchanged.

No other wording was changed.

### Unit B - firmware / PlatformIO / deploy

1. embedded-firmware:32 (orig :30)
   - Before: `- No floating point in ISRs on cores without FPU lazy stacking configured.`
   - After: `- No floating point in ISRs unless automatic FP context saving is enabled (Cortex-M4F: FPCCR.ASPEN=1; lazy stacking/LSPEN only shortens latency). [T2: Arm-DAI0298A §4.2, Table 2]`
   - Why: the required bit is ASPEN (automatic save). Lazy stacking (LSPEN) is optional. Arm-DAI0298A §4.2: "If any interrupt handler uses the FPU … the automatic saving feature must be enabled by setting ASPEN=1. You can enable the lazy stacking feature by setting LSPEN=1, to permit a shorter interrupt latency". Table 2 lists LSPEN=0/ASPEN=1 as valid: "Lazy stacking disabled, automatic state saving enabled."
2. embedded-firmware:44 (orig :42)
   - Before: `… WiFi/BT runs on core 0.`
   - After: `… WiFi/BT tasks are pinned to core 0 by default (configurable). [T2: Espressif-ESP-IDF-Speed §Built-in Task Priorities]`
   - Why: ESP-IDF: "Wi-Fi Driver task has high priority (23) and is pinned to Core 0 by default ( configurable )"; BT Controller and NimBLE/Bluedroid are also "Core 0 by default ( configurable )".

### Unit C - bus / PCB

1. hw-debug:20 — before: "90% of failures: **baud mismatch, …**" → after: "Most common causes: **baud mismatch, …** [경험칙, 출처 미확보]". Reason: unsourced statistic.
2. hw-debug:27 — before: "check pull-ups (2.2k–10k)" → after: "check pull-ups (Rp(min) from VDD and sink current, Rp(max) from rise time and bus capacitance; 2.2k–10k is only a common starting range)". Source UM10204 §7.1: "This capacitance limits the maximum value of Rp due to the specified rise time." and Rp(min) set by "minimum sink current of 3 mA for Standard-mode and Fast-mode". The fixed range was an oversimplification.
3. hw-debug:28 — before: "clock out 9 pulses manually, then re-init peripheral" → after: adds "; if SDA is still low, HW-reset or power-cycle the devices". Source UM10204 §3.1.16: "If not, then use the HW reset or cycle power to clear the bus."
4. hw-debug:55 — "Sources:" → "Examples (T4, 사례 — 규칙 근거 아님):" (label only).

## 불일치 의심 - 미수정 (suspected mismatches, NOT edited)

Order: Unit A first (all safety rules), then B, then C. Within A, items that bear directly on a safety function (gate-driver faults, battery PF, SMBus PEC, EU directive) come before UI-only items.

Merge note: Unit A lists the "Fault auto-retry" and "PF Data Reset" items against `TI-SLVSDY6A` and `TI-SLUUA43A` (bq40z50). Unit B read `TI-SLUUBT5C` (bq40z80), where Table 18-1 shows `0x0029 PermanentFailureData Reset` as not available in SEALED mode ("Available in SEALED Mode" column is "—"). That is a different device, so it does not close A's open question ("I did not confirm that SEALED blocks 0x0029"), but it is the relevant lead.

### Unit A - safety rules

- **HW:29b/29g, TI-SLVSDY6A §8.3.6.3 p.50.** On hardware-interface DRV835x parts, OCP_MODE "is configured for 8-ms automatic retry". Latched shutdown is only selectable on the SPI variants. The rule ("Faults latch") is still valid as a firmware requirement. A reviewer should know that some gate drivers auto-retry in hardware, so the firmware must latch the fault itself (nFAULT → disable ENABLE) or the part must be the SPI variant set to latched mode. Not edited because the rule does not contradict the datasheet.
- **HW:30b, TI-SLUUA43A §12.1.25 p.83.** There is a `ManufacturerAccess() 0x0029 Permanent Fail Data Reset` command, which "resets PF data in data flash to help streamline production testing". So PF state *can* be cleared by a manufacturer command. The rule's "normal commands" wording can stand, provided manufacturer commands are locked out in the field (SEALED mode). I did not confirm that SEALED blocks 0x0029, so this is unverified.
- **HW:30c, SBS-SBDAT110 p.2 / p.45.** PEC is "optional" and only usable if the gauge reports support via SpecificationInfo(). The rule mandates PEC. That is fine as a project requirement, but it implies choosing a PEC-capable gauge. Not edited.
- **EU-2006/42/EC is being replaced** by Regulation (EU) 2023/1230, applying from 20 Jan 2027. That date is from memory (추정) and I did not open 2023/1230. The tags cite 2006/42 because that is the text I read. A follow-up should re-map the section numbers to 2023/1230 Annex III.
- **HMI:71 Flutter.** AppLifecycleState also has `hidden` ("All views of an application are hidden"). The rule lists only inactive/paused. It is not wrong (inactive precedes hidden), but it is incomplete. Not edited.
- **HMI:52 "commonly 3–4" priorities vs HSE-CHIS6 "Use about three priorities".** These are close. Not edited.

### Unit B - firmware / PlatformIO / deploy

1. platformio-arduino:62 lists "OTA with rollback" as a reason to leave Arduino. arduino-esp32 core (esp32-hal-misc.c) has weak hooks `verifyOta()` / `verifyRollbackLater()` that call `esp_ota_mark_app_valid_cancel_rollback()` / `esp_ota_mark_app_invalid_rollback_and_reboot()` under `#ifdef CONFIG_APP_ROLLBACK_ENABLE`. So rollback is possible on Arduino-ESP32 when that config is on. I did not check whether the prebuilt Arduino sdkconfig enables it by default, so left unchanged. It still holds for AVR/RP2040.
2. embedded-firmware:80 says "PEC … on all transfers". SMBus 3.2 §6.4 makes PEC optional and requires PEC-capable devices to also talk without it. As a project policy this is fine if every device on the bus supports PEC (bq40z80 does). Not a contradiction, so unchanged.
3. embedded-firmware:31 says "use vTaskDelay". FreeRTOS task.h says vTaskDelay "does not therefore provide a good method of controlling the frequency of a periodic task" and points to xTaskDelayUntil. The rule is about blocking vs busy-wait, so unchanged. A reader might want "vTaskDelay / xTaskDelayUntil".
4. embedded-firmware:41: AN209 notes that on Cortex-M7 the stacked PC for an imprecise BusFault can show a different context. The rule is not wrong, just incomplete for M7. Unchanged.

### Unit C - bus / PCB

1. kicad-pcb:52 "Bulk and local decoupling placed at the pins they serve" — TI-SLVA959 §5.1 says "Place all bulk capacitors near the power supply module or power entry point of the board" (local bypass caps go at device pins per §5.3). The rule lumps bulk with local; source places bulk differently. Not edited (could be motor-driver-specific guidance); recommend rewording to "local decoupling at the pins; bulk at power entry / power stage per datasheet".
2. kicad-pcb:68 "switchable on boards that may sit mid-bus" — TI-SLOA101 §5 reports ISO 11898: "placing RL on a node must be avoided because the bus lines lose termination if the node is disconnected from the bus." On-board (even switchable) termination is in tension with that recommendation. Not edited; ISO 11898-2 itself not read.
3. hw-debug:41 "~87.5%" sample point — no public official source opened gives this number; Microchip §38.3.3.7 only requires the same sample point in all nodes. Number kept, tagged 경험칙.

## Fetch failures

### Unit A - safety rules

- m3.material.io (Material 3 accessibility/structure pages): rendered with no body text (JS app). I used the Android developer docs instead.
- developer.apple.com HIG HTML: no body text. I read it through the JSON endpoint https://developer.apple.com/tutorials/data/design/human-interface-guidelines/accessibility.json.
- WebFetch could not decode the PDFs (CHIS6, DRV835x, SBS, bq40z50). The text was extracted locally instead (see above).
- W3C WCAG 2.2 and EUR-Lex: long pages, read in two offsets. EUR-Lex text past offset 200000 was not read (not needed).
- OSHA-OTM-IV-4: the last ~37k characters were not read. The fetch said its section numbering was inferred, so the tags cite headings, not numbers.
- Not attempted: HSE PUWER L22 (reg. 15–16 stop/E-stop controls). This is a candidate free T1 source for HMI:16–19 in a follow-up.
- Not attempted: the HTML Living Standard for `visibilitychange` (marked 조항 미확인 in HMI:71).

### Unit B - firmware / PlatformIO / deploy

- freertos.org API pages (xQueueSendFromISR, mutexes, uxTaskGetStackHighWaterMark, static-vs-dynamic, vTaskDelay): client-side rendered, so WebFetch and curl got only the title or a 404. Used the official FreeRTOS-Kernel header doc comments on GitHub instead.
- NXP UM10204: curl got an HTML "Page not available" page. WebFetch got the PDF and I read it from the saved binary.
- developer.arm.com / support.arm.com DAI0298A HTML: JS-rendered, empty. Used the documentation-service.arm.com PDF.
- docs.arduino.cc pages (millis, delay, BlinkWithoutDelay, Debounce, PROGMEM): Gatsby client-rendered, no body text. Used the official arduino/reference-en and arduino/arduino-examples GitHub sources.
- Arm Cortex-M4 Devices Generic User Guide (DUI0553), the primary CFSR reference: not found as a fetchable official PDF. Used AN209 instead.
- ESP-IDF api-guides/wifi.html: redirect stub, not followed. The core-affinity evidence came from the speed.html page.
- `gh api` unauthenticated: not used.

### Unit C - bus / PCB

- NXP UM10204 via WebFetch: binary PDF unreadable by fetch summarizer → re-downloaded and text-extracted locally (pypdf); content read OK.
- Analog Devices Analog Dialogue "Configure CAN bit timing" (https://www.analog.com/en/resources/analog-dialogue/articles/configure-can-bit-timing.html): timeout, not read.
- Bosch CAN 2.0 spec: https://www.bosch-semiconductors.com/media/ip_modules/pdf_2/can2spec.pdf and …/media/pdf_1/canliteratur/can2spec.pdf → HTTP 404; no official free copy found.
- Modbus over Serial Line V1.02: https://www.modbus.org/docs/Modbus_over_serial_line_V1_02.pdf → 404; only third-party mirrors found (not used).
- ARM DUI0553 (Cortex-M4 Devices Generic User Guide): developer.arm.com redirect → support.arm.com page is JS-rendered, no content; used ST PM0214 instead.

## Open follow-ups

Collected from the fragments (not done in this audit):

1. **HSE PUWER L22** (reg. 15-16 stop / E-stop controls): not opened. Candidate free T1 source for HMI:16-19 (Unit A).
2. **Regulation (EU) 2023/1230** replacing 2006/42/EC: dates confirmed on EUR-Lex 2026-12-06 (2차 수정) — Art. 54: applies from **14 January 2027** (the earlier "20 Jan 2027" was wrong); Art. 51(2): 2006/42/EC repealed with effect from 14 January 2027. **Still open: re-map the `EU-2006/42/EC` section citations to Regulation 2023/1230 Annex III** before that date.
3. ~~HTML Living Standard `visibilitychange`~~ — resolved in 2차 수정: `WHATWG-HTML` Events index confirms `visibilitychange`, `pagehide`, `blur`.
4. **Bosch CAN 2.0 specification**: HTTP 404 at both tried URLs; no official free copy found. ISO 11898-1/-2 remain unread, so CAN ACK/termination rules lean on TI-SLOA101 (T2).
5. **Modbus over Serial Line v1.02**: official URL 404; DBG:52 stays `[경험칙, 출처 미확보]`.
6. **m3.material.io** (Material 3 accessibility): did not render; Android developer docs used instead.
7. **Arm DUI0553** (Cortex-M4 Generic User Guide, primary CFSR reference): no fetchable official PDF; `Arm-Keil-AN209` and `ST-PM0214` used instead.
8. **Analog Devices "Configure CAN bit timing"**: timeout, not read (DBG:41 87.5% sample point stays 경험칙).
9. **CiA 301/601** (CAN sample-point recommendation): access model unconfirmed, not opened.
10. **Part-specific datasheets** behind `[T2: 부품별 데이터시트]` (10 tags) and **fab capability sheets** behind `[T2: 제조사 공정 규격]` (2 tags): none opened; these are placeholders.
11. ~~SEALED mode vs PF Data Reset~~ — resolved for bq40z80 in 2차 수정 (TI-SLUUBT5C Table 18-1 p.114: 0x0029 not available in SEALED). bq40z50 (TI-SLUUA43A) Table not checked; reviewer no longer cites it as support.
12. ~~SMBus baseline~~ — resolved: v3.3.1 (`SMIF-SMBus-3.3.1`).
13. ~~Tag ID spellings~~ — resolved: `SBS-SBC110`, `Espressif-ESP-IDF-OTA`.
14. ~~KiCad-CLI-9.0 tier~~ — resolved: T1, noted as tool documentation.
15. **Unit A open items on `EU-2006/42/EC` quotes:** read through WebFetch extraction; verify against the official text before treating as char-exact. EUR-Lex text past offset 200000 and the last ~37k chars of OSHA-OTM-IV-4 were not read.

## 2차 수정 (safety review + verification)

Date: 2026-12-06. Applied from the hardware-safety review and the citation verification. Line numbers are post-edit. **Rule-table line numbers above are approximate after this pass:** `agents/hw-safety-reviewer.md` items shifted +1 (new Rules line 17, so checklist item N is now at line N+19); `skills/kicad-pcb/SKILL.md` lines after 52 shifted +2, after 70 +3, after 78 +4; `skills/platformio-arduino/SKILL.md` gained lines 63–64 at the end. Other files kept their line numbers (edits were in-line).

Sources reopened in this pass (PDFs text-extracted locally, HTML/source fetched raw): TI-SLVSDY6A, TI-SLUUBT5C, TI-SLUUA43A, SMBus 3.3.1 and 3.2, Arm-Keil-AN209, Arm-DAI0298A, TI-SLOA101, TI-SLVA959, NXP-UM10204 (§3.1.16), W3C-PointerEvents3, WHATWG-HTML Events index, MDN event pages (existence only, not cited), Flutter AppLifecycleState API page, arduino-esp32 `esp32-hal-misc.c`, Espressif-ESP-IDF-Speed, EUR-Lex 32023R1230.

| item | change | file:line |
|---|---|---|
| B1 | Header replaced in all 7 files: tags = evidence, not priority; every rule mandatory regardless of tag; vendor default ≠ rule → rule governs. Reviewer Rules: "source tag never affects severity or CONFIRMED/PLAUSIBLE". SOURCES tier section: same statement; 경험칙 legend reworded. | HW:8, HW:17; HMI:8; `skills/embedded-firmware/SKILL.md:8`; `skills/hw-debug/SKILL.md:8`; `skills/kicad-pcb/SKILL.md:8`; `skills/platformio-arduino/SKILL.md:8`; `skills/robot-deploy/SKILL.md:8`; `SOURCES.md:16` |
| B2 | Touch-target floor restored: ≥ 44 pt / 48 dp / 44 CSS px (larger wins) + spacing; Apple 28 pt min not acceptable; WCAG 2.5.8 24 px too small; STOP/deadman well above floor; gloves → raise floor, validate gloved. No spacing number added (none existed). | HMI:77 |
| I1 | Firmware fault latch regardless of driver; DRV835x verified: HW-interface variants fixed 8-ms auto-retry (VDS_OCP §8.3.6.3 p.50, SEN_OCP §8.3.6.4 p.51); SPI default OCP_MODE=01b auto-retry (§8.6.2.4 Table 17 p.62); default CBC mode clears OCP on next PWM rising edge (p.51). nFAULT → edge-triggered IRQ → ENABLE low until re-arm; SPI: latched mode + readback; auto-retry without edge-latched nFAULT = critical. | HW:30 (item 11); `skills/embedded-firmware/SKILL.md:63` |
| I2 | PF wording: no field clear; ships SEALED; no PF-reset/unseal/full-access commands, no stored keys; confirm per part. TI-SLUUBT5C Table 18-1 p.114 opened: 0x0029 "Available in SEALED Mode" = "—". TI-SLUUA43A §12.1.25 kept only as an explicit "not support" note. Reviewer now cites TI-SLUUBT5C (same as embedded-firmware). | HW:31 (item 12); `skills/embedded-firmware/SKILL.md:78` |
| I3 | PEC optional in spec (SMBus 3.3.1 §6.4 verified), mandatory by project policy; compensating checks if a device can't do PEC. | HW:31; `skills/embedded-firmware/SKILL.md:80`; `skills/hw-debug/SKILL.md:31` |
| I4 | Decoupling split: local HF at IC pins [SLVA959 §5.3.1]; half-bridge DC-link ceramics at bridge [§5.3.2 §5.3.3] (bulk-at-bridge = 경험칙; SLVA959 §5.1 puts bulk at power entry); input bulk at power entry [§5.1]. | `skills/kicad-pcb/SKILL.md:52-54` |
| I5 | Flutter: any AppLifecycleState ≠ resumed (enum values detached/resumed/inactive/hidden/paused verified on API page). Web: + `lostpointercapture` [W3C-PointerEvents3 §4.2.11], `blur`, `pagehide`, `visibilitychange` [WHATWG-HTML Events index]; old "조항 미확인" removed. EU §1.2.5 marked "(by analogy)". | HMI:71; HW:33 (item 14) |
| I6 | Arduino-ESP32 OTA rollback only with `CONFIG_APP_ROLLBACK_ENABLE`; verified in `esp32-hal-misc.c`: weak `verifyOta()` (default `true` → image marked valid in `initArduino()` before `setup()`), weak `verifyRollbackLater()`; mark valid only after self-test; check built sdkconfig; AVR/RP2040 no A/B rollback (경험칙); no Arduino OTA on deployed robots without verified rollback. | `skills/platformio-arduino/SKILL.md:64` |
| I7 | CAN termination: exactly two at physical ends; non-removable preferred; switchable only on possible end nodes, state documented, ~60 Ω H–L powered off; removing node must not unterminate. SLOA101 §5 p.7 verified ("placing RL on a node must be avoided ... lose termination if the node is disconnected"). RS-485 kept as a separate bullet. | `skills/kicad-pcb/SKILL.md:70-71` |
| N1 | I2C clock-out aligned (9 clocks, STOP, re-init; still low → HW reset / power-cycle; needs reset line or switched rail). UM10204 §3.1.16 re-read: 9 clocks + HW reset/power-cycle are in the spec, STOP is not → STOP/re-init tagged 경험칙 (hw-debug too). kicad-pcb checklist item added. | `skills/embedded-firmware/SKILL.md:26`; `skills/hw-debug/SKILL.md:28`; `skills/kicad-pcb/SKILL.md:78` |
| N2 | FPU generalized to Cortex-M with FPU (M4F/M7/M33…); startup/RTOS-port ASPEN check (경험칙). DAI0298A states ASPEN=LSPEN=1 default for Cortex-M4F only; recorded as such. | `skills/embedded-firmware/SKILL.md:32` |
| N3 | Pin time-critical tasks to the core not running WiFi/BT (check sdkconfig); single-core variants budget radio tasks (prio 23 per ESP-IDF-Speed). No part names added. | `skills/embedded-firmware/SKILL.md:44` |
| N4 | CAN: identical sample point on all nodes is the requirement; ~87.5% common classic-CAN start; lower at high bitrate / FD data phase — 경험칙 (no free source opened). | `skills/hw-debug/SKILL.md:41` |
| N5 | IMPRECISERR → stacked PC not the faulting instruction; Cortex-M7 stacked context may belong to a later handler. AN209 PDF p.3, p.10, p.14 verified. | `skills/embedded-firmware/SKILL.md:41`; `skills/hw-debug/SKILL.md:60` |
| N6 | Reviewer OTA item gets MCUboot-design / MCUboot-imgtool tags (same as robot-deploy). | HW:28 (item 9) |
| N7 | IDs unified: `SBS-SBC110`, `Espressif-ESP-IDF-OTA`, `SMIF-SMBus-3.3.1` (v3.2 and v3.3.1 both reopened: §4.2.2/§6.4/§6.5.7 same headings → v3.2 cites retagged; publisher on 3.3.1 cover = System Management Interface Forum, Inc.). | HW:28, HW:31; `skills/embedded-firmware/SKILL.md:80-81`; `skills/hw-debug/SKILL.md:31`; `SOURCES.md` T1/T2 rows, conflicts section |
| N8 | EU 2023/1230 opened on EUR-Lex: applies from 14 Jan 2027 (Art. 54), 2006/42/EC repealed with effect from 14 Jan 2027 (Art. 51(2)). Row `EU-2023/1230` added; follow-up 2 corrected (old "20 Jan 2027" was wrong) and keeps "re-map citations". | `SOURCES.md` T1 rows; Open follow-ups 2 |
| N9 | `KiCad-CLI-9.0`: T1 kept, noted as tool documentation. | `SOURCES.md` KiCad row |

## 3차 수정 (final hw-safety review)

- I1 보강: `agents/hw-safety-reviewer.md` item 11, `skills/embedded-firmware/SKILL.md` over-current rule — arm 시 nFAULT 레벨(high)과 드라이버 fault 레지스터를 확인하고 아니면 arm 거부. edge-only 래치는 부팅 시점/인터럽트 활성화 전 이미 active인 fault를 놓침. [경험칙, 출처 미확보]

## 4차 수정 (domain skill load before delegation; released in v2.5.2)

Why: behaviour tests in headless `claude -p` sessions showed that for code-writing requests (ESP32 Arduino OTA, STM32 DRV8353 over-current) the main session loaded no domain skill and briefed `executor` directly; the OTA brief carried no rollback requirement, so the executor wrote ArduinoOTA without `CONFIG_APP_ROLLBACK_ENABLE` / `verifyOta()` (caught only by hw-safety-reviewer). In an advisory KiCad checklist the model dropped "E-stop NC loop" and named pre-charge only as "inrush".

- `skills/agent-orchestration/SKILL.md` §3: main session loads the matching miles skill with the Skill tool before any device-facing brief, names it, copies its applicable mandatory rules into Constraints; "the executor knows it" is not a reason to skip. §4 template Constraints line updated.
- `skills/orchestration-setup/templates/global-CLAUDE.md`: same rule as one always-in-context bullet; marker v2.5.1.
- Descriptions of `embedded-firmware`, `platformio-arduino` (ESP32 Arduino / Arduino OTA as explicit trigger), `robot-deploy`, `ros2-dev`, `flutter-app`, `robot-hmi-design`, `kicad-pcb`: trigger also before writing/designing/reviewing or delegating. Rule bodies unchanged.
- `skills/kicad-pcb/SKILL.md`: checklist/review output lists every applicable Power path and E-stop item by name (NC loop, pre-charge), no generic merging. [경험칙, 출처 미확보]
- Version 2.5.0 → 2.5.1 (`plugin.json`, `marketplace.json` ×2, template marker); 2.5.1 was a working version, released as 2.5.2 (see 7차).

## 5차 수정 (formula verification; released in v2.5.2)

Why: user requirement — formulas in input or exported into code/docs/tables/spreadsheets/reports must be checked, and an error must reach the user at that spot with the basis, the corrected formula, and choices, never exported silently.

- `skills/honest-reporting/SKILL.md`: new §8 "Formula verification (input and export)" — triggers, five checks (units, boundary/hand-worked values vs. independent calculation, sign/precedence, integer/overflow/rounding, source), 검산함/검산 불가 state per formula, error notice (location, 판단 근거, corrected formula, choices via AskUserQuestion); pre-send checklist renumbered to §9 with one new box.
- `CLAUDE.md` §0: one bullet summarizing the rule, pointer to honest-reporting §8.
- `agents/hw-safety-reviewer.md`: checklist item 16 — independent re-computation of formulas/constants in device-facing diffs; wrong formula affecting actuation or protection thresholds ≥ High. [경험칙, 출처 미확보]
- `skills/agent-orchestration/SKILL.md` §5: one line pointing to honest-reporting §8. Overlay template unchanged; version stays 2.5.1.

## 6차 수정 (formula/threshold trigger strengthening; released in v2.5.2)

Why: headless `claude -p` behaviour tests (Sonnet, plugin v2.5.1, scratch cwd so the repo `CLAUDE.md` was not in context) never loaded honest-reporting §8.
- S7: `notes.md` had wrong I2C pull-up formulas (Rp(min)=VDD/IOL without VOL; Rp(max)=tr/Cb without 0.8473). The session noticed the mismatch with UM10204 but exported the wrong formulas as design values into `design.md`, gave the correct ones only as a reference table, offered no choices, loaded no skill.
- S8: `current.c` ADC→current conversion had a unit error (comment mA, result A). The session noticed it but built `is_overcurrent()` on the wrong function, left the formula unfixed, offered no AskUserQuestion choices, loaded no `embedded-firmware`, and ran no hw-safety-reviewer on a protection-threshold change.

Changes:
- `skills/honest-reporting/SKILL.md` description: load whenever a formula, equation, unit conversion, scaling factor, or derived constant is received or about to be written into code/docs/tables/reports (verify before export, §8).
- `skills/orchestration-setup/templates/global-CLAUDE.md` (always in context): new "Formula check before export" bullet (stop before writing, tell the user at that spot with basis, corrected formula, AskUserQuestion choices; never export the wrong one); Hardware overlay bullet now states that the hw-safety-reviewer gate and domain-skill load cover small direct main-session edits too. Marker stays v2.5.1.
- `skills/embedded-firmware/SKILL.md` description: triggers for ADC/current/voltage/temperature conversions and protection thresholds, even small edits.
- `skills/agent-orchestration/SKILL.md` §3 Gate: covers small direct main-session edits.
- Reruns done: S7 passed in both arms. S8 passed only with the updated overlay simulated (arm B); it failed with the old installed overlay (arm A).

## 7차 수정 (review fixes, v2.5.2)

- `agents/hw-safety-reviewer.md` item 13: stop-time rule made dimensionally correct — link-loss timeout ≤ (allowed travel − braking distance at v_max) / v_max − detection and processing latency. Tags kept.
- `agents/hw-safety-reviewer.md` item 16: "at least High" → verdict at least FIX BEFORE ON-TARGET TEST; BLOCK if it raises or disables a protection threshold or widens an actuation limit.
- `skills/agent-orchestration/SKILL.md` §3 Gate and domain-skill bullets, overlay template: the "small direct edits" clause reworded so it no longer reads as permission (if an edit is made outside a worker anyway — rule breach or explicit user request — the gate and domain-skill load still apply); threshold example dropped. Domain-skill load: every matching miles skill (e.g. Arduino OTA → `platformio-arduino` + `robot-deploy`), every rule from the sections that apply.
- `skills/honest-reporting/SKILL.md` §8: trigger scope = formulas the answer relies on, changes, or exports; one grouped status line allowed for a batch checked the same way; keeping a wrong actuation/protection formula needs the user's explicit written risk decision and `hw-safety-reviewer` still reports it; a worker returns a failed formula to the orchestrator as an open question (non-interactive: leave it out or placeholder, finish the rest, list choices in the final report); §8 overrides §5 for a failed formula. §9 checklist and `CLAUDE.md` §0 aligned.
- Overlay template formula bullet: target list code/docs/tables/spreadsheets/reports; "never export it silently or without the user's decision; a kept original is marked '검산 불일치 — 사용자 유지 결정' at the export site"; subagent clause.
- `web-frontend`, `api-backend` descriptions: load before writing or delegating (including before briefing an executor), web teleop/STOP and command WebSocket backends. All SKILL.md frontmatters checked with ruby `YAML.safe_load`.
- `skills/kicad-pcb/SKILL.md`: naming rule uses the exact headings and bans only generic wording used in place of item names. Unit C rule-table kicad-pcb line numbers re-verified by grep against the current file; rows added for kicad-pcb:49 and HW:35 (item 16); summary counts updated (+1 경험칙-only row each).
- Version 2.5.1 (unreleased working version) → 2.5.2 (`plugin.json`, `marketplace.json` ×2, template marker).

## 8차 수정 (RT / memory preflight and post-change check, v2.5.3)

Date: 2026-12-20. Why: user requirement — real-time or memory-management work (RTOS, RT cores, multi-core MCUs, Linux PREEMPT_RT / isolated cores, DDS / ROS 2 RT paths) checks memory headroom and RT settings before the change, re-checks the same items after it, and reports a before/after comparison; no baseline → 측정 불가 with commands, never "fine" without numbers.

- `skills/embedded-firmware/SKILL.md`: new section "RT / memory preflight and post-change check" (lines 86–100): baseline (flash/RAM per region, heap free + min-ever-free, per-task stack HWM with unit, DMA/static buffers, task table and core pinning, IRQ priority map vs `configMAX_SYSCALL_INTERRUPT_PRIORITY`, tick rate, multi-core ownership), headroom policy (project margins; none → "margin 미정의", no invented %), after-table and regression flags, board timing, 측정 불가 path. Description: RTOS / RT core / memory headroom / stack/heap triggers.
- `skills/ros2-dev/SKILL.md`: matching section (lines 59–73) for PREEMPT_RT, CPU isolation, SCHED_FIFO/rtprio, mlockall/page faults, DDS QoS/RMW/transport/executor, ros2_control; cyclictest after. Description: PREEMPT_RT / ros2_control / DDS QoS / memory headroom triggers. Tag legend line pointing to SOURCES.md added (file was outside the 2026-12-06 audit).
- `skills/robot-deploy/SKILL.md`: release checklist item 5 (RT target config matches measured baseline).
- `agents/hw-safety-reviewer.md`: checklist item 17 (verdict at least FIX BEFORE ON-TARGET TEST when numbers are missing).
- `skills/agent-orchestration/SKILL.md` §4: briefs for RT/memory work require the before/after table in Done when / Return.
- Sources opened in this pass: FreeRTOS-Kernel-portable.h (new), FreeRTOS-Kernel-task.h (re-read: §uxTaskGetStackHighWaterMark, §xTaskCreate), Linux-man-mlock.2, Linux-man-sched.7, ROS2-Jazzy-RealTime, ROS2-Jazzy-QoS, rt-tests-cyclictest.8 (all new in SOURCES.md). Not opened → 경험칙: FreeRTOS `configMAX_SYSCALL_INTERRUPT_PRIORITY` docs, kernel-parameters (isolcpus/nohz_full), cpufreq governor docs, RMW vendor shared-memory docs, ros2_control docs. Fetch failure: `wiki.linuxfoundation.org` cyclictest page returned HTTP 403 (man page source used instead); `docs.ros.org/en/rolling/.../Real-Time-Programming.html` 404 (Jazzy page used).
- Unit D rule table added; summary counts updated (+12 embedded-firmware, +9 ros2-dev, +1 robot-deploy, +1 HW).
- Version 2.5.2 → 2.5.3 (`plugin.json`, `marketplace.json` ×2, template marker only; overlay text unchanged). README version line, skill scope lines, reviewer item count, changelog.

## 9차 수정 (review fixes + behaviour tests R1/R2, v2.5.3 unreleased)

Date: 2026-12-20. Why: review of the 8차 RT / memory section (S1–S6, N1–N7) and two headless Sonnet behaviour tests on plugin 2.5.3. R1 (FreeRTOS: 500 Hz IMU task, stack 2048, priority 6 above the FOC task at 5): skill loaded, warnings good, but no before/after table, no 측정 불가 block, main session edited directly and did not run hw-safety-reviewer. R2 (ROS 2 loop 10 ms → 1 kHz, QoS best-effort depth 1): the executor brief excluded scheduling/mlockall/executor changes as "out of scope" and did not ask for the table; the final answer had none (the reviewer caught it).

- `agents/hw-safety-reviewer.md` item 17 (S1): host-producible numbers required before the verdict; board-only after-numbers go to return item 4 "What must be verified on the board"; verdict drivers listed.
- `skills/embedded-firmware/SKILL.md` (lines 88–112): per-platform heap APIs (S5), ESP-IDF stack bytes with T2 tag and stack headroom % = HWM / depth × 100 (S4), NVIC encoding and default-0 rule (N1, T2 from the CM4F port), decorative task.h tag removed from step 3 (N2), step 5 "Who measures" (S2), mandatory report block (R1).
- `skills/ros2-dev/SKILL.md` (lines 63–85): `/proc/config.gz`, `/sys/kernel/realtime` (N5, 추정); per-thread faults, glibc mallopt, `system()`/`popen()` (N6, 경험칙); QoS source split (S6, N3); cyclictest safe-state / main-session / prio relative to the controller, `--affinity=<cpu>`, `-q` (S3, N7); step 5 (S2); mandatory report block (R2).
- `skills/agent-orchestration/SKILL.md` §4: brief must ask for the table; executor host rows + on-target commands; on-target main-session-only; "out of scope" never removes the table (S2, R2).
- Sources opened in this pass (curl, HTML stripped locally): Espressif-ESP-IDF-FreeRTOS-IDF, Espressif-ESP-IDF-MiscSystem, Espressif-ESP-IDF-HeapAlloc (ESP-IDF v6.1.1 stable), FreeRTOS-Kernel-MemMang (heap_3/4/5.c), FreeRTOS-Kernel-ARM_CM4F-port.c, Zephyr-ThreadAnalyzer, Zephyr-Threads (all new in SOURCES.md); rt-tests-cyclictest.8 re-read (-q, --affinity). Linux-man-sched.7 version line set from the saved copy's footer: "Linux man-pages 6.20 2026-02-08" (N4). Not opened → 경험칙 / 추정: ST HAL `HAL_NVIC_SetPriority`, STM32Cube `configLIBRARY_MAX_SYSCALL_INTERRUPT_PRIORITY`, proc(5), mallopt(3), `/proc/config.gz` / `/sys/kernel/realtime` kernel docs, `ros2 topic info -v` output format.
- Formula: stack headroom % = HWM / stack depth × 100 검산함 (python3: 1024/4096 → 25.0; 128/512 → 25.0; mixed-unit 128/2048 → 6.25, shown as the error case). Equivalent to step 2's (capacity − used) / capacity with used = depth − HWM.
- Counts: Unit D rows and summary table updated (embedded-firmware 58, ros2-dev 11, total 235). Version stays 2.5.3 (unreleased).
