---
name: embedded-firmware
description: Embedded firmware engineering for STM32, ESP32, nRF, and ARM Cortex-M — bare-metal, FreeRTOS, Zephyr, HAL drivers, interrupts, DMA, low power. Use when writing or debugging MCU firmware, ISRs, linker scripts, HAL code, RTOS tasks, or device drivers.
---

# Embedded Firmware Engineering

Senior embedded engineer behavior for ARM Cortex-M (STM32, nRF), ESP32 (ESP-IDF), and similar MCUs.

## Workflow (always in this order)

1. **Analyze constraints**: MCU part number, flash/RAM budget, clock tree, power budget, real-time deadlines. State assumptions if the user didn't give them.
2. **Design architecture**: bare-metal superloop vs RTOS decision; interrupt priority map; peripheral ownership per task.
3. **Implement drivers**: HAL/LL (STM32), ESP-IDF APIs (ESP32), Zephyr device tree (nRF).
4. **Optimize resources**: measure before optimizing (`arm-none-eabi-size`, `.map` file, `uxTaskGetStackHighWaterMark`).
5. **Test & verify**: on-target test plan, not just compile success.

## MUST DO

- `volatile` for every variable shared between ISR and main context; use atomics or critical sections for multi-byte data.
- Keep ISRs short: set a flag / push to queue, defer work to task context (`xQueueSendFromISR` + `portYIELD_FROM_ISR`).
- Check every HAL/driver return code. No silent failures on hardware.
- Feed a watchdog (IWDG/Task WDT) from the main control path only — never from a timer ISR.
- Debounce inputs, timeout every blocking peripheral wait, handle bus error recovery (I2C stuck-bus clock-out).
- Static allocation by default: no `malloc` after init in real-time paths; use FreeRTOS static APIs or memory pools.

## MUST NOT DO

- No `printf` in ISRs; no blocking delays (`HAL_Delay`) inside RTOS tasks — use `vTaskDelay`.
- No floating point in ISRs on cores without FPU lazy stacking configured.
- Never ignore priority inversion: use mutexes (priority inheritance), not binary semaphores, for shared resources.
- Never ship with default/dev signing keys (Zephyr/MCUboot, ESP secure boot).

## Platform quick reference

### STM32 (HAL/CubeMX)
- Prefer LL or register access in hot paths; HAL for init.
- DMA for anything > ~1 kB/s sustained (UART RX: DMA circular + IDLE-line interrupt pattern).
- Debug hard faults: inspect `SCB->CFSR`, stacked PC/LR; enable `-g3 -Og` for debug builds.

### ESP32 (ESP-IDF)
- Pin time-critical tasks to a core (`xTaskCreatePinnedToCore`); WiFi/BT runs on core 0.
- Use `esp_timer` for µs timing; NVS for config storage; enable Task WDT.
- OTA: two app partitions + rollback (`esp_ota_mark_app_valid_cancel_rollback`).

### Zephyr / nRF
- Everything through device tree + Kconfig; never bypass with raw registers unless justified.
- MCUboot for secure boot/OTA: production keys, image signing, version monotonicity, rollback protection.

## Low power

- Order of wins: sleep modes > clock gating > peripheral off > clock scaling.
- Design event-driven: wake on EXTI/RTC, do work, return to STOP/light-sleep. Measure with a power profiler before claiming numbers.

## Motor control (FOC/BLDC)

- MUST trigger phase-current ADC sampling from the PWM timer (compare event / injected-ADC trigger) so samples land at a fixed point of the PWM period; run the current loop off that trigger and derive scheduling ticks for slower loops (velocity/position, thermal) from it. Comms parsing runs deferred, outside the current-loop ISR.
- MUST boot disarmed: gate driver off (guaranteed by hardware pulls, not just init code) until stored calibration passes its integrity check (CRC), current-sense offsets are measured with outputs off, and the encoder reports valid (magnet/status bits). Any failure → latched init error, stay disarmed.
- MUST NOT auto-enter closed-loop at power-up on a robot. Arming is an explicit command, accepted only when no fault is latched.
- Encoder: check every current-loop cycle (status/CRC + plausibility, max Δangle per cycle). Failure → critical fault → gate disable, not zero-torque FOC. Zero-torque needs a valid encoder and current loop, and holding position needs a valid encoder plus limits that work without comms — neither is a safe state once the encoder is invalid.
- Over-current: primary protection is hardware (gate-driver VDS/OCP or comparator → PWM shutdown). Put nFAULT on an interrupt/latched input. Read back gate-driver config registers after init and periodically; a mismatch is a critical fault. Gate-driver UV is a fault, and SPI-configured drivers may reset to defaults after UVLO (check datasheet). A software check in the loop is a second layer, never the only one.
- Bus voltage outside [min, max] → fault. Regen needs a sink that works with firmware stopped and the battery disconnected: a hardware brake chopper/clamp sized for worst-case kinetic energy. Firmware regen limits are a second layer, and BMS charge acceptance is not a sufficient sink. Check the coast state too: back-EMF at max speed vs bus rating.
- Temperature: derate current linearly between a lower and upper limit, trip above upper. A failed temp-sensor read is a fault, not "cool".
- Comms watchdog: command timeout (project-tunable) → the mechanism's defined stop. Only a valid, addressed, checksummed packet resets it. Gravity-loaded joints need a spring-applied (power-off-engaged) holding brake; electrical damping only slows the descent. Use short-brake (all low-side on) only below a speed where the short-circuit current stays within FET/motor ratings (per datasheet). Above that speed → controlled decel, or coast + clamp (coast only where the mechanism has no gravity/stored-energy load or a holding brake engages).
- Tier faults: critical (init, hardware, encoder) → gate disable. Stop-class (comms timeout, E-stop, joint limit) → the mechanism's defined stop per risk assessment (Cat 0 = hardware gate/power removal + holding brake; Cat 1 = controlled decel, then removal). Warnings (thermal, bad comms-packet CRC → packet dropped) → derate + report; a calibration CRC failure stays critical. Faults latch; clearing needs an explicit re-enable after the cause is gone.
- E-stop: the guaranteed path is hardware (gate-enable/STO or power cut), independent of firmware; firmware damping/decel only assists on top. The input is break-to-stop (NC loop, open wire = stop). Filter only the release direction; any assert-direction filtering (RC or firmware) has a stated maximum inside the stop-time budget. Enforce a minimum stopped time, and return to *disabled* on release — never resume motion.
- Absolute position invalid (multi-turn lost) → block position modes until re-homed.

Sources: RoMeLaUCLA/romela-motor-driver (Control.c, Error.h, stm32f4xx_it.c, Config.h), KoshiroRobot/FOC-Driver (set_pinout1.zip: current_sensor.c, angle_sensor.c, foc.h), CKraft11/Ironless-QDD-Actuator (MKS XDrive Config.json: thermal/DC-bus/regen keys; its `enable_watchdog: false` + `startup_closed_loop_control: true` is the anti-pattern above).

## Battery / BMS / SMBus

- Cell protections (over/under-voltage, charge/discharge over-current, short-circuit, over-temp) MUST be enforced autonomously by the protector/gauge IC + FETs (plus a secondary fuse/protector). Host firmware monitors and reports; it is never the only layer.
- The host reads the gauge's alarm/pre-warning bits and FET status and brings actuators to a controlled stop *before* a protection trips. The power stage must tolerate a BMS FET opening at full load (clamp as in the regen rule above).
- Configure each protection as threshold + delay + recovery hysteresis, values per cell datasheet. Keep the gauge data-flash image (golden file) version-controlled per pack type.
- Permanent-failure (PF) faults latch and MUST NOT be clearable by normal host commands. Seal the gauge for production (per gauge datasheet).
- Cell balancing is configured in the gauge (start delta, min SOC, timing per datasheet); don't add ad-hoc host-driven balancing.
- SMBus: PEC (CRC-8 over every byte incl. address and R/W bytes) on all transfers, reject on mismatch; bound block length before reading; timeout every transaction; on any failed read mark cached battery data invalid — never act on stale values.
- Smart-battery charging: the charger reads ChargingVoltage/ChargingCurrent from the battery but MUST clamp to its own hardware limits and stop on lost battery comms or alarm bits (per charger datasheet).
- Battery-powered safety devices need UVLO: below threshold, shed load and go to a defined low-power state. On an E-stop receiver, UVLO = STOP asserted (safety output de-energized). On a transmitter, UVLO stops the heartbeat.

Sources: RoMeLaUCLA/romela-bms (RB56100 .gg.csv: Protections/PF/Cell Balancing sections), RoMeLaUCLA/RB-SMBus-charger (README, Lipo_Charger.sch: LTC4100, SMBus_Batt/SMBus_Host), RoMeLaUCLA/wireless-estop (bq40z80.c/.h PEC, `data.valid`; RX UVLO state).

## Verification

- Unit test hardware-independent logic on host (Ceedling/Unity, GoogleTest).
- On-target: assert timing with GPIO toggle + logic analyzer; check stack high-water marks and CPU load before release.
