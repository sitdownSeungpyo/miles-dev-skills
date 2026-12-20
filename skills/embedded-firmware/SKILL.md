---
name: embedded-firmware
description: Embedded firmware engineering for STM32, ESP32, nRF, and ARM Cortex-M — bare-metal, FreeRTOS, Zephyr, HAL drivers, interrupts, DMA, low power. Use when writing or debugging MCU firmware, ISRs, linker scripts, HAL code, RTOS tasks, or device drivers. Also load for RTOS or RT core work (task priorities, core pinning, ESP32 dual core, STM32H7/i.MX RT M-cores), memory headroom, and stack/heap sizes — it requires a before/after RT and memory check. Load before writing or delegating such code (including before briefing an executor). Also load for ADC/current/voltage/temperature conversions and protection thresholds (over-current, over-temperature, under-voltage), even for a small direct edit.
---

# Embedded Firmware Engineering

Source tags record evidence, not priority: [T1] public spec/regulator text opened · [T2] vendor/SDK doc opened · [유료 표준 — 미열람] applicable paid standard, not read · [경험칙] project engineering rule, no public source cited yet. **Every rule here is mandatory regardless of tag** — a 경험칙 or 미열람 tag is never grounds to skip, soften, or downgrade a rule or a review finding; deviating needs an explicit written risk decision by the user. If a vendor default (T2) behaves differently from a rule (e.g. hardware auto-retry), the rule governs and firmware/hardware must enforce it. Index: references/hardware/SOURCES.md (repo root).

Senior embedded engineer behavior for ARM Cortex-M (STM32, nRF), ESP32 (ESP-IDF), and similar MCUs.

## Workflow (always in this order)

1. **Analyze constraints**: MCU part number, flash/RAM budget, clock tree, power budget, real-time deadlines. State assumptions if the user didn't give them.
2. **Design architecture**: bare-metal superloop vs RTOS decision; interrupt priority map; peripheral ownership per task.
3. **Implement drivers**: HAL/LL (STM32), ESP-IDF APIs (ESP32), Zephyr device tree (nRF).
4. **Optimize resources**: measure before optimizing (`arm-none-eabi-size`, `.map` file, `uxTaskGetStackHighWaterMark`). [T2: FreeRTOS-Kernel-task.h §uxTaskGetStackHighWaterMark]
5. **Test & verify**: on-target test plan, not just compile success.

## MUST DO

- `volatile` for every variable shared between ISR and main context; use atomics or critical sections for multi-byte data. [경험칙, 출처 미확보] [유료 표준: ISO/IEC 9899 (C) — 미열람]
- Keep ISRs short: set a flag / push to queue, defer work to task context (`xQueueSendFromISR` + `portYIELD_FROM_ISR`). [T2: FreeRTOS-Kernel-queue.h §xQueueSendFromISR]
- Check every HAL/driver return code. No silent failures on hardware. [경험칙, 출처 미확보] [유료 표준: MISRA C:2012 — 미열람]
- Feed a watchdog (IWDG/Task WDT) from the main control path only — never from a timer ISR. [T2: Espressif-ESP-IDF-WDT §Task Watchdog Timer (TWDT)] [경험칙, 출처 미확보]
- Debounce inputs, timeout every blocking peripheral wait, handle bus error recovery. I2C stuck bus (SDA held low): clock out 9 SCL pulses, send STOP, re-init the peripheral; if SDA is still low (or SCL is stuck low), HW-reset the device or power-cycle it — this needs a reset line or a switched rail in hardware (see kicad-pcb). [T1: NXP-UM10204 §3.1.16] (STOP + re-init, debounce/timeouts, reset-line requirement: [경험칙, 출처 미확보])
- Static allocation by default: no `malloc` after init in real-time paths; use FreeRTOS static APIs or memory pools. [T2: FreeRTOS-Kernel-task.h §xTaskCreate/xTaskCreateStatic] [경험칙, 출처 미확보]

## MUST NOT DO

- No `printf` in ISRs; no blocking delays (`HAL_Delay`) inside RTOS tasks — use `vTaskDelay`. [T2: FreeRTOS-Kernel-task.h §vTaskDelay] [경험칙, 출처 미확보]
- No floating point in ISRs unless automatic FP context saving is enabled (Cortex-M with FPU — M4F/M7/M33…: FPCCR.ASPEN=1; lazy stacking/LSPEN only shortens latency). Verify the startup code / RTOS port doesn't clear ASPEN. [T2: Arm-DAI0298A §4.2, Table 2] (DAI0298A covers Cortex-M4F, where ASPEN and LSPEN are 1 by default; other cores: check their reference manual. Startup/RTOS check: [경험칙, 출처 미확보])
- Never ignore priority inversion: use mutexes (priority inheritance), not binary semaphores, for shared resources. [T2: FreeRTOS-Kernel-semphr.h §xSemaphoreCreateMutex, §xSemaphoreCreateBinary]
- Never ship with default/dev signing keys (Zephyr/MCUboot, ESP secure boot). [T2: MCUboot-imgtool §Incorporating the public key into the code] [T2: Espressif-ESP-IDF-SecureBootV2, 조항 미확인]

## Platform quick reference

### STM32 (HAL/CubeMX)
- Prefer LL or register access in hot paths; HAL for init. [경험칙, 출처 미확보]
- DMA for anything > ~1 kB/s sustained (UART RX: DMA circular + IDLE-line interrupt pattern). [경험칙, 출처 미확보]
- Debug hard faults: inspect `SCB->CFSR`, stacked PC/LR; enable `-g3 -Og` for debug builds. [T2: Arm-Keil-AN209 p.8, p.13] If CFSR.IMPRECISERR is set, the stacked PC is not the faulting instruction (asynchronous bus fault; BFAR not written); on Cortex-M7 even the stacked context can belong to a later handler, because exception entry can start before the write buffer drains. [T2: Arm-Keil-AN209 p.3, p.10, p.14]

### ESP32 (ESP-IDF)
- Pin time-critical tasks to a core (`xTaskCreatePinnedToCore`); WiFi/BT tasks are pinned to core 0 by default (configurable). [T2: Espressif-ESP-IDF-Speed §Built-in Task Priorities] Pin them to the core *not* running WiFi/BT — check the core settings in `sdkconfig`, since they are configurable. On single-core ESP32 variants the radio tasks share the only core: budget their CPU time and priority (Wi-Fi driver and BT controller tasks run at priority 23 per the same page) into the deadline. [T2: Espressif-ESP-IDF-Speed §Built-in Task Priorities] (core choice, single-core budget: [경험칙, 출처 미확보])
- Use `esp_timer` for µs timing; NVS for config storage; enable Task WDT. [T2: Espressif-ESP-IDF-esp_timer, 조항 미확인] [T2: Espressif-ESP-IDF-NVS §Introduction] [T2: Espressif-ESP-IDF-WDT §Task Watchdog Timer (TWDT)]
- OTA: two app partitions + rollback (`esp_ota_mark_app_valid_cancel_rollback`). [T2: Espressif-ESP-IDF-OTA §OTA Process Overview, §App Rollback]

### Zephyr / nRF
- Everything through device tree + Kconfig; never bypass with raw registers unless justified. [T2: Zephyr-dt-vs-kconfig §Devicetree versus Kconfig] [경험칙, 출처 미확보]
- MCUboot for secure boot/OTA: production keys, image signing, version monotonicity, rollback protection. [T2: MCUboot-imgtool §Incorporating the public key into the code] [T2: MCUboot-design §Downgrade prevention, §Boot swap types]

## Low power

- Order of wins: sleep modes > clock gating > peripheral off > clock scaling. [경험칙, 출처 미확보]
- Design event-driven: wake on EXTI/RTC, do work, return to STOP/light-sleep. Measure with a power profiler before claiming numbers. [경험칙, 출처 미확보]

## Motor control (FOC/BLDC)

- MUST trigger phase-current ADC sampling from the PWM timer (compare event / injected-ADC trigger) so samples land at a fixed point of the PWM period; run the current loop off that trigger and derive scheduling ticks for slower loops (velocity/position, thermal) from it. Comms parsing runs deferred, outside the current-loop ISR. [경험칙, 출처 미확보]
- MUST boot disarmed: gate driver off (guaranteed by hardware pulls, not just init code) until stored calibration passes its integrity check (CRC), current-sense offsets are measured with outputs off, and the encoder reports valid (magnet/status bits). Any failure → latched init error, stay disarmed. [경험칙, 출처 미확보]
- MUST NOT auto-enter closed-loop at power-up on a robot. Arming is an explicit command, accepted only when no fault is latched. [경험칙, 출처 미확보] [유료 표준: ISO 14118, IEC 60204-1 — 미열람]
- Encoder: check every current-loop cycle (status/CRC + plausibility, max Δangle per cycle). Failure → critical fault → gate disable, not zero-torque FOC. Zero-torque needs a valid encoder and current loop, and holding position needs a valid encoder plus limits that work without comms — neither is a safe state once the encoder is invalid. [경험칙, 출처 미확보]
- Over-current: primary protection is hardware (gate-driver VDS/OCP or comparator → PWM shutdown). Faults latch in firmware regardless of gate-driver behavior. If the driver auto-retries (e.g. DRV835x: hardware-interface variants fix VDS_OCP and SEN_OCP at 8-ms automatic retry; SPI variants default to OCP_MODE = 01b automatic retry; default cycle-by-cycle mode clears an OCP fault on the next PWM rising edge) [T2: TI-SLVSDY6A §8.3.6.3 p.50–51, §8.3.6.4 p.51, §8.6.2.4 Table 17 p.62], nFAULT goes to an edge-triggered interrupt that drives ENABLE/gate-enable low and holds it until an explicit re-arm; arming also reads nFAULT (level, must be high) and checks the driver fault registers are clear, and refuses to arm otherwise — an edge-only latch misses a fault already active at boot or before the interrupt is enabled (a hardware latch from nFAULT to gate-enable is preferred where ISR latency matters) [경험칙, 출처 미확보]; on SPI variants select latched-shutdown OCP_MODE and verify it by register readback. An auto-retrying driver without an edge-latched nFAULT path is a critical review finding. [경험칙, 출처 미확보] Read back gate-driver config registers after init and periodically; a mismatch is a critical fault. Gate-driver UV is a fault, and SPI-configured drivers may reset to defaults after UVLO (check datasheet). A software check in the loop is a second layer, never the only one. [T2: 부품별 데이터시트] [경험칙, 출처 미확보]
- Bus voltage outside [min, max] → fault. Regen needs a sink that works with firmware stopped and the battery disconnected: a hardware brake chopper/clamp sized for worst-case kinetic energy. Firmware regen limits are a second layer, and BMS charge acceptance is not a sufficient sink. Check the coast state too: back-EMF at max speed vs bus rating. [경험칙, 출처 미확보]
- Temperature: derate current linearly between a lower and upper limit, trip above upper. A failed temp-sensor read is a fault, not "cool". [경험칙, 출처 미확보]
- Comms watchdog: command timeout (project-tunable) → the mechanism's defined stop. Only a valid, addressed, checksummed packet resets it. Gravity-loaded joints need a spring-applied (power-off-engaged) holding brake; electrical damping only slows the descent. Use short-brake (all low-side on) only below a speed where the short-circuit current stays within FET/motor ratings (per datasheet). Above that speed → controlled decel, or coast + clamp (coast only where the mechanism has no gravity/stored-energy load or a holding brake engages). [T2: 부품별 데이터시트] [경험칙, 출처 미확보]
- Tier faults: critical (init, hardware, encoder) → gate disable. Stop-class (comms timeout, E-stop, joint limit) → the mechanism's defined stop per risk assessment (Cat 0 = hardware gate/power removal + holding brake; Cat 1 = controlled decel, then removal). Warnings (thermal, bad comms-packet CRC → packet dropped) → derate + report; a calibration CRC failure stays critical. Faults latch; clearing needs an explicit re-enable after the cause is gone. [경험칙, 출처 미확보] [유료 표준: IEC 60204-1 — 미열람]
- E-stop: the guaranteed path is hardware (gate-enable/STO or power cut), independent of firmware; firmware damping/decel only assists on top. The input is break-to-stop (NC loop, open wire = stop). Filter only the release direction; any assert-direction filtering (RC or firmware) has a stated maximum inside the stop-time budget. Enforce a minimum stopped time, and return to *disabled* on release — never resume motion. [경험칙, 출처 미확보] [유료 표준: ISO 13850, IEC 60204-1, IEC 61800-5-2 — 미열람]
- Absolute position invalid (multi-turn lost) → block position modes until re-homed. [경험칙, 출처 미확보]

Examples (T4, 사례 — 규칙 근거 아님): RoMeLaUCLA/romela-motor-driver (Control.c, Error.h, stm32f4xx_it.c, Config.h), KoshiroRobot/FOC-Driver (set_pinout1.zip: current_sensor.c, angle_sensor.c, foc.h), CKraft11/Ironless-QDD-Actuator (MKS XDrive Config.json: thermal/DC-bus/regen keys; its `enable_watchdog: false` + `startup_closed_loop_control: true` is the anti-pattern above).

## Battery / BMS / SMBus

- Cell protections (over/under-voltage, charge/discharge over-current, short-circuit, over-temp) MUST be enforced autonomously by the protector/gauge IC + FETs (plus a secondary fuse/protector). Host firmware monitors and reports; it is never the only layer. [T2: TI-SLUUBT5C §3.1, §4.1] [유료 표준: IEC 62133-2 — 미열람]
- The host reads the gauge's alarm/pre-warning bits and FET status and brings actuators to a controlled stop *before* a protection trips. The power stage must tolerate a BMS FET opening at full load (clamp as in the regen rule above). [T2: TI-SLUUBT5C §3.1] [경험칙, 출처 미확보]
- Configure each protection as threshold + delay + recovery hysteresis, values per cell datasheet. Keep the gauge data-flash image (golden file) version-controlled per pack type. [T2: TI-SLUUBT5C §3.2] [경험칙, 출처 미확보]
- Permanent-failure (PF) faults latch and MUST NOT be clearable from the field: the gauge ships SEALED; host/robot firmware never sends PF-reset, unseal, or full-access commands and stores no unseal keys. Confirm that SEALED blocks PF reset for the specific gauge part (bq40z80: 0x0029 PermanentFailureData Reset is not available in SEALED mode). [T2: TI-SLUUBT5C §4.1 p.33, §15.4.1 p.100, Table 18-1 p.114] (field policy: [경험칙, 출처 미확보])
- Cell balancing is configured in the gauge (start delta, min SOC, timing per datasheet); don't add ad-hoc host-driven balancing. [T2: TI-SLUUBT5C §8.2] [경험칙, 출처 미확보]
- SMBus PEC is optional in the SMBus spec; mandatory in this project: pick parts that support PEC, enable it on every transfer (CRC-8 over every byte incl. address and R/W bytes), reject mismatches. If a safety-relevant device can't do PEC, flag it in review and add compensating checks (range/plausibility, a repeat read must match, timeout → data invalid). [T1: SMIF-SMBus-3.3.1 §6.4] (mandatory PEC: project policy, [경험칙, 출처 미확보]) Bound block length before reading; timeout every transaction; on any failed read mark cached battery data invalid — never act on stale values. [T1: SMIF-SMBus-3.3.1 §6.5.7, §4.2.2] [경험칙, 출처 미확보]
- Smart-battery charging: the charger reads ChargingVoltage/ChargingCurrent from the battery but MUST clamp to its own hardware limits and stop on lost battery comms or alarm bits (per charger datasheet). [T1: SBS-SBC110 §5, §5.1.1, §6.1.2]
- Battery-powered safety devices need UVLO: below threshold, shed load and go to a defined low-power state. On an E-stop receiver, UVLO = STOP asserted (safety output de-energized). On a transmitter, UVLO stops the heartbeat. [경험칙, 출처 미확보]

Examples (T4, 사례 — 규칙 근거 아님): RoMeLaUCLA/romela-bms (RB56100 .gg.csv: Protections/PF/Cell Balancing sections), RoMeLaUCLA/RB-SMBus-charger (README, Lipo_Charger.sch: LTC4100, SMBus_Batt/SMBus_Host), RoMeLaUCLA/wireless-estop (bq40z80.c/.h PEC, `data.valid`; RX UVLO state).

## RT / memory preflight and post-change check

Applies to every change that touches an RTOS task, ISR, task/interrupt priority, core pinning, stack/heap size, allocation, DMA/static buffer, tick rate, control loop, or linker memory layout on an RTOS, RT core, or multi-core MCU (FreeRTOS, Zephyr, ESP32 dual core, STM32H7 / i.MX RT M-cores). Linux PREEMPT_RT, ros2_control and DDS use the same process: ros2-dev "RT / memory preflight and post-change check". Run steps 1–5 in order and end with the mandatory report block; skipping the baseline is not allowed. [경험칙, 출처 미확보]

1. **Before the change — record a baseline (numbers, not "looks fine").** Write down the command, build config and load scenario for each number so step 3 can repeat it exactly. [경험칙, 출처 미확보]
   - Flash/RAM per region (flash, SRAM banks, DTCM/ITCM, PSRAM): `arm-none-eabi-size -A <elf>` (or the SDK's size target) plus the `.map` file. [경험칙, 출처 미확보]
   - Heap: free and min-ever-free, read after a worst-case run, not only after boot. Per platform: FreeRTOS heap_4/heap_5 — `xPortGetFreeHeapSize()`, `xPortGetMinimumEverFreeHeapSize()`, `vPortGetHeapStats()` (`xMinimumEverFreeBytesRemaining`, `xSizeOfLargestFreeBlockInBytes` for fragmentation); heap_3 wraps the compiler's `malloc()`/`free()` and has no `vPortGetHeapStats()`. [T2: FreeRTOS-Kernel-portable.h §xPortGetMinimumEverFreeHeapSize, §HeapStats_t] [T2: FreeRTOS-Kernel-MemMang heap_3.c, heap_4.c, heap_5.c] ESP-IDF — `esp_get_minimum_free_heap_size()`, `heap_caps_get_info()` / `heap_caps_get_minimum_free_size()` per capability. [T2: Espressif-ESP-IDF-MiscSystem §esp_get_minimum_free_heap_size] [T2: Espressif-ESP-IDF-HeapAlloc §heap_caps_get_info] (worst-case run: [경험칙, 출처 미확보])
   - Stack: high-water mark of every task after worst-case load, in a stated unit. Vanilla FreeRTOS: `uxTaskGetStackHighWaterMark()` and `uxStackDepth` are in words (32-bit: 1 = 4 bytes). [T2: FreeRTOS-Kernel-task.h §uxTaskGetStackHighWaterMark, §xTaskCreate] ESP-IDF: both are in bytes. [T2: Espressif-ESP-IDF-FreeRTOS-IDF §Task Creation, §uxTaskGetStackHighWaterMark] Zephyr: `CONFIG_THREAD_ANALYZER` (unused/usage per thread), or `k_thread_stack_space_get()` (unused bytes; needs `CONFIG_INIT_STACKS` + `CONFIG_THREAD_STACK_INFO`). [T2: Zephyr-ThreadAnalyzer] [T2: Zephyr-Threads §Querying stack usage] Stack headroom % = HWM / stack depth × 100, both in the same unit (ESP-IDF 1024 B / 4096 B = 25 %; vanilla 128 words / 512 words = 25 %, never 128 words / 2048 B). ISR/main stack (MSP): watermark by stack painting. (other ports, MSP painting: [경험칙, 출처 미확보])
   - DMA/static buffers: size and memory region of each (DMA-capable, non-cacheable/cache-maintained on cores with D-cache), from the `.map`. [경험칙, 출처 미확보]
   - Task table: name, priority, core, period/deadline, CPU load if run-time stats exist. ESP32: the core argument of every `xTaskCreatePinnedToCore` and the Wi-Fi/BT core from `sdkconfig`. [T2: Espressif-ESP-IDF-Speed §Built-in Task Priorities] (task table, load: [경험칙, 출처 미확보])
   - Interrupt priority map: every ISR's NVIC priority vs `configMAX_SYSCALL_INTERRUPT_PRIORITY`. An ISR that calls a `...FromISR` API must be numerically equal to or higher than that value (Cortex-M: lower number = more urgent), and must not stay at the default priority 0. [T2: FreeRTOS-Kernel-ARM_CM4F-port.c §vPortValidateInterruptPriority] Compare in one encoding: `configMAX_SYSCALL_INTERRUPT_PRIORITY` is the shifted register value, `HAL_NVIC_SetPriority()` takes the unshifted number — compare it with `configLIBRARY_MAX_SYSCALL_INTERRUPT_PRIORITY` (STM32Cube convention). Tick rate (`configTICK_RATE_HZ`, Zephyr Kconfig, `sdkconfig`). (encoding, HAL, tick: [경험칙, 출처 미확보])
   - Multi-core / heterogeneous parts (STM32H7 dual-core, i.MX RT M7+M4): which core owns which peripheral and IRQ, shared-memory regions and their MPU/cache attributes. [경험칙, 출처 미확보]
2. **Headroom policy.** The project sets the margins (flash, RAM, heap min-ever-free, per-task stack high-water mark, CPU load, deadline); name the file where they are defined. If none are defined: report the raw numbers, write "margin 미정의", flag every item that is small for its size or that dropped, and ask the user to set margins. Never invent a universal percentage. Headroom % = (capacity − used) / capacity × 100, with capacity and used in the same unit (capacity = region size from the linker script, configured heap size, or task stack depth). [경험칙, 출처 미확보]
3. **After the change — re-measure the same items the same way** (same tool, build config, load scenario and duration) and fill the report table below. Flag as a regression: headroom below margin, or any drop the diff doesn't explain; a changed task priority, core, IRQ priority or tick rate; a new allocation in an RT path (`malloc`/`pvPortMalloc`/`new`/dynamic `xTaskCreate`/`xQueueCreate` after init); a missed deadline or worse jitter. If the change touches an RT path (ISR, control loop, high-priority task), measure timing on the board before and after: GPIO toggle at loop entry/exit + logic analyzer, worst case over a stated duration. [경험칙, 출처 미확보]
4. **No board or tool → 측정 불가.** Say 측정 불가 with the reason, list the exact commands/calls for steps 1 and 3, and report "호스트 검증만, 보드 미검증". Never claim headroom or RT configuration is fine without numbers. Label every number 확인함 (run this session, command named), 추정, or 모름; static size/.map numbers can be 확인함 from a host build, but heap, stack high-water marks and timing need the board. [경험칙, 출처 미확보]
5. **Who measures.** The executor returns the host-measurable rows (size/`.map`, and static priorities, core pinning, stack sizes and heap budget read from code/config) plus the exact on-target commands. On-target measurements are main-session-only, with user approval (CLAUDE.md hardware overlay); the main session runs them or asks the user for the numbers. [경험칙, 출처 미확보]

**Mandatory report block.** The final answer of any change in scope MUST contain this table, even if the change is small or the brief called RT work "out of scope" — "out of scope" never removes the table: [경험칙, 출처 미확보]

```
item | before | after | Δ | margin | status
```

- Host-derivable rows are filled, not 측정 불가: each changed task's stack size with unit (words → bytes: × 4 on 32-bit vanilla FreeRTOS; bytes on ESP-IDF), static heap budget (sum of task stacks + TCBs + queues created at init) vs `configTOTAL_HEAP_SIZE`, task priority/core map before/after, IRQ priority map, timer/loop period, flash/RAM from the size tool.
- Board-only rows (heap min-ever-free, stack HWM, timing/jitter, CPU load) are marked 측정 불가 with the exact command or call that produces them.
- status per row: OK / regression / margin 미정의 / 측정 불가.
- Before reporting the change done, run `hw-safety-reviewer` (item 17) on it — also when the main session made the edit.

## Verification

- Unit test hardware-independent logic on host (Ceedling/Unity, GoogleTest). [경험칙, 출처 미확보]
- On-target: assert timing with GPIO toggle + logic analyzer; check stack high-water marks and CPU load before release. [T2: FreeRTOS-Kernel-task.h §uxTaskGetStackHighWaterMark] [경험칙, 출처 미확보]
