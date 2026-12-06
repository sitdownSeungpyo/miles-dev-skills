---
name: platformio-arduino
description: PlatformIO and Arduino-framework rapid prototyping — platformio.ini configuration, multi-environment builds, library management, non-blocking patterns for AVR/ESP32/RP2040/STM32. Use when the project contains platformio.ini, .ino files, or the user mentions Arduino or PlatformIO, including ESP32 Arduino sketches and Arduino OTA (ArduinoOTA / HTTP update). Load before writing or delegating such code (including before briefing an executor).
---

# PlatformIO / Arduino Prototyping

Source tags record evidence, not priority: [T1] public spec/regulator text opened · [T2] vendor/SDK doc opened · [유료 표준 — 미열람] applicable paid standard, not read · [경험칙] project engineering rule, no public source cited yet. **Every rule here is mandatory regardless of tag** — a 경험칙 or 미열람 tag is never grounds to skip, soften, or downgrade a rule or a review finding; deviating needs an explicit written risk decision by the user. If a vendor default (T2) behaves differently from a rule (e.g. hardware auto-retry), the rule governs and firmware/hardware must enforce it. Index: references/hardware/SOURCES.md (repo root).

Fast, correct prototyping on the Arduino framework via PlatformIO (preferred) or Arduino CLI.

## platformio.ini patterns

```ini
[env]                      ; shared base
framework = arduino
monitor_speed = 115200
lib_deps =
    bblanchon/ArduinoJson@^7

[env:esp32dev]
platform = espressif32
board = esp32dev

[env:pico]
platform = raspberrypi
board = pico
```

- One `[env:...]` per target board; share settings in `[env]`. [T2: PlatformIO-env §Common env, §Working env:NAME]
- Pin library versions (`@^x.y`) — unpinned deps break builds months later. [T2: PlatformIO-pkg-install §Options -l/--library (Tip)]
- `build_flags = -DDEBUG_LEVEL=3` for compile-time config; `monitor_filters = esp32_exception_decoder` on ESP32. [T2: PlatformIO-device-monitor §Built-in Filters]

## Commands

```bash
pio run -e esp32dev             # build
pio run -e esp32dev -t upload   # flash
pio device monitor              # serial monitor
pio test -e native              # host-side unit tests
```

## Code rules (prototyping ≠ sloppy)

- **Never `delay()` in loop** for multitasking sketches — use `millis()` non-blocking timers or a tiny scheduler: [T2: Arduino-ref-delay §Notes and Warnings] [T2: Arduino-ref-millis §Description] [T2: Arduino-ex-BlinkWithoutDelay]
  ```cpp
  if (millis() - lastRun >= interval) { lastRun = millis(); doWork(); }
  ```
- Model behavior as a **state machine** (enum + switch) once a sketch has more than two modes. [경험칙, 출처 미확보]
- Debounce buttons (25–50 ms), rate-limit serial prints. [T2: Arduino-ex-Debounce (50 ms)] [경험칙, 출처 미확보]
- `F()` macro for string literals on AVR to save RAM. [T2: Arduino-ref-PROGMEM §The F() macro]
- Sensor code: always handle the "sensor not found / NaN reading" path. [경험칙, 출처 미확보]

## Common recipes

- **ESP32 WiFi + MQTT telemetry**: `WiFi.onEvent` reconnect logic + `PubSubClient` with backoff; never block on `WiFi.begin`. [경험칙, 출처 미확보]
- **EEPROM/Preferences config**: version-tag the struct; on mismatch, load defaults. [경험칙, 출처 미확보]
- **SD/flash logging**: buffer writes, flush periodically; handle card-removed errors. [경험칙, 출처 미확보]

## When to graduate off Arduino

Recommend moving to ESP-IDF / STM32 HAL / Zephyr when the user needs: precise ISR timing, DMA, OTA with rollback, secure boot, or RTOS task design. Say so explicitly instead of stretching the Arduino layer. [경험칙, 출처 미확보]

**Arduino OTA on robots.** Arduino-ESP32 has OTA rollback only when the core was built with `CONFIG_APP_ROLLBACK_ENABLE`: then `initArduino()` checks a pending image and calls the weak hook `verifyOta()` — whose default returns `true`, marking the image valid before `setup()` runs. So either override `verifyOta()` with a real self-test, or override `verifyRollbackLater()` to return `true` and call `esp_ota_mark_app_valid_cancel_rollback()` only after the self-test passes (`esp_ota_mark_app_invalid_rollback_and_reboot()` on failure). [T2: Espressif-arduino-esp32-hal-misc §verifyOta, §verifyRollbackLater, §initArduino] Verify `CONFIG_APP_ROLLBACK_ENABLE` in the sdkconfig actually built into the firmware, not assumed. [경험칙, 출처 미확보] AVR / RP2040 on the Arduino framework: no A/B rollback — treat as none. [경험칙, 출처 미확보] Without verified rollback, no Arduino OTA on deployed robots (same non-negotiables as `robot-deploy` OTA). [경험칙, 출처 미확보]
