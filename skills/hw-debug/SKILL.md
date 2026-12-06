---
name: hw-debug
description: Hardware and communication debugging — UART/serial, I2C, SPI, CAN, BLE, SWD/JTAG, logic analyzers, oscilloscope strategy. Use when firmware "doesn't respond", a bus device isn't detected, data is corrupted, or the user is debugging serial/CAN/I2C/SPI communication. Schematic/PCB design review before a build → kicad-pcb.
---

# Hardware & Bus Debugging

Source tags record evidence, not priority: [T1] public spec/regulator text opened · [T2] vendor/SDK doc opened · [유료 표준 — 미열람] applicable paid standard, not read · [경험칙] project engineering rule, no public source cited yet. **Every rule here is mandatory regardless of tag** — a 경험칙 or 미열람 tag is never grounds to skip, soften, or downgrade a rule or a review finding; deviating needs an explicit written risk decision by the user. If a vendor default (T2) behaves differently from a rule (e.g. hardware auto-retry), the rule governs and firmware/hardware must enforce it. Index: references/hardware/SOURCES.md (repo root).

Systematic hardware debugging. Always narrow the problem layer-by-layer: power → clock → electrical → protocol → firmware logic. Never guess-and-flash repeatedly.

## First questions (ask or check before proposing fixes)

1. Did this ever work, or is it a new bring-up? What changed last?
2. Is it reproducible or intermittent? (Intermittent → suspect power, ground, EMI, race conditions.) [경험칙, 출처 미확보]
3. What test equipment is available (logic analyzer, scope, multimeter)?

## Serial / UART

- Most common causes: **baud mismatch, TX/RX swapped, missing common ground, wrong logic level (5V vs 3.3V)**. Check these in that order. [경험칙, 출처 미확보]
- Garbage characters → baud/clock error (check MCU clock config; internal RC oscillators drift), or level mismatch. [T2: ST-RM0090 §6.2.2]
- Works on bench, fails in field → ground loops, cable length, missing termination; suggest RS-485 for long runs. [T2: TI-SLLA272 §6 §9 §11]
- Windows: identify port via `[System.IO.Ports.SerialPort]::GetPortNames()` or Device Manager; monitor with `pio device monitor` / PuTTY.

## I2C

- Device not ACKing: scan first (`i2cdetect`, or a scanner sketch). No devices at all → check pull-ups (Rp(min) from VDD and sink current, Rp(max) from rise time and bus capacitance; 2.2k–10k is only a common starting range), bus voltage, SDA/SCL swap. [T1: NXP-UM10204 §7.1] [경험칙, 출처 미확보: 2.2k–10k 범위]
- Stuck bus (SDA held low): clock out 9 pulses manually, send STOP, then re-init peripheral; if SDA is still low (or SCL is stuck low), HW-reset or power-cycle the devices — this needs a reset line or switched rail on the board; put this recovery in production firmware. [T1: NXP-UM10204 §3.1.16] (STOP + re-init: [경험칙, 출처 미확보])
- Address confusion: datasheets mix 7-bit and 8-bit (shifted) addresses — verify both interpretations. [T1: NXP-UM10204 §3.1.10]
- Long wires/EMI → drop to 100 kHz, stronger pull-ups, shielded cable. [T1: NXP-UM10204 §5 §7.1 §7.5]
- SMBus (smart batteries, chargers): not plain I2C — it adds a clock-low timeout and a PEC byte. [T1: SMIF-SMBus-3.3.1 §4.2.2 §6.4] PEC is optional in the SMBus spec; mandatory in this project: pick parts that support PEC, enable it on every transfer, reject mismatches; if a safety-relevant device can't do PEC, flag it in review and add compensating checks (range/plausibility, a repeat read must match, timeout → data invalid). [T1: SMIF-SMBus-3.3.1 §6.4] (mandatory PEC: project policy, [경험칙, 출처 미확보]) PEC failures: check the CRC covers the address bytes (write and read) as well as data. [T1: SMIF-SMBus-3.3.1 §6.4] Gauges may NACK while asleep — wake/retry per datasheet. [T2: 부품별 데이터시트] Example of the 7/8-bit trap: bq40z80 code uses `0x16` (8-bit form of 7-bit `0x0B`). [T1: SMIF-SMBus-3.3.1 App. C Table 17]

## SPI

- No/garbage data: verify **mode (CPOL/CPHA)** against datasheet first, then CS polarity/timing, then MISO/MOSI orientation. [T2: ST-RM0090 §28.3.1] [경험칙, 출처 미확보: 점검 순서]
- Multiple slaves: each CS deasserted high before another asserts; check for MISO not tri-stating (bus contention). [경험칙, 출처 미확보]
- High speed failures → reduce clock, check trace length and ringing on scope. [경험칙, 출처 미확보]

## CAN / CAN-FD

- Bus-off or no ACK: exactly two 120Ω terminators (measure ~60Ω across H/L, powered off), matching bitrate, and an identical sample point on all nodes. [T2: TI-SLOA101 §5] [T2: MCHP-PIC18F-Q84-DS §38.3.3.7] [유료 표준: ISO 11898-2 — 미열람] ~87.5% is a common classic-CAN starting value; lower sample points are common at high bitrates and in the CAN-FD data phase — follow the controller/transceiver guidance. [경험칙, 출처 미확보: 87.5% 수치, high-bitrate/FD 경향]
- Single node on bench never gets ACK — use loopback mode or a second node for testing. [T2: TI-SLOA101 §3.1] [유료 표준: ISO 11898-1 — 미열람]
- Tools: `candump`/`cansend` (SocketCAN on Linux), PCAN/Kvaser on Windows; decode with DBC where available.

## RS-485

- Half-duplex direction: assert DE before sending; release it on **TC (transmission complete — last stop bit out)**, never on TXE or DMA-complete, or the last byte gets truncated. [T2: ST-RM0090 §30.3.2 §30.6.1] Prefer the UART's hardware DE pin or an auto-direction transceiver over GPIO timing. Bound the DE assertion time in firmware: one node with DE stuck on silences the whole bus. [경험칙, 출처 미확보]
- Last byte of every reply corrupted → DE released too early. First byte lost → responder answered before the master released the bus: add/check the protocol's response delay. [경험칙, 출처 미확보]
- Termination: one resistor at each physical end only (120 Ω typical; match cable impedance), none on stubs. Adapters should make it switchable. Fail-safe bias once per bus: non-inverting line (A/D+, per transceiver datasheet) pulled up, inverting line pulled down, values per datasheet — or use failsafe transceivers. [T2: TI-SLLA272 §6 §7] [유료 표준: TIA/EIA-485-A — 미열람]
- No data at all → A/B swapped (vendors label A/B inconsistently), missing common ground/reference, or DE stuck asserted by another node. [T2: TI-SLLA272 §11] [경험칙, 출처 미확보: A/B 표기]
- Handle UART error flags (overrun, framing, noise): clear them and re-arm RX interrupts. An un-cleared overrun can lock up the RX path. [T2: ST-RM0090 §30.6.1]
- Parser: an inter-byte/packet timeout resets the state machine to idle; checksum failures are counted and the packet dropped, never acted on. [경험칙, 출처 미확보]
- Debug: logic analyzer on TX + DE + RX to see turnaround; scope the A–B differential at both ends for reflections. [경험칙, 출처 미확보]

Examples (T4, 사례 — 규칙 근거 아님): RoMeLaUCLA/romela-motor-driver (stm32f4xx_it.c `RS485_RXEN()` on USART TC; Data_Comm.c; README changelog "MCU lock up with RS-485 over run"), RoMeLaUCLA/usb2romela (README terminator setting; config.h/main.c 20 ms non-idle timeout, `HAL_UART_ErrorCallback` re-arm).

## SWD/JTAG & on-chip debug

- Can't attach: check reset line, `NRST` config, low-power mode blocking debug (connect under reset), readout protection (RDP). [T2: ST-RM0090 §38.16.1 §3.7.3]
- Hard fault analysis: read `SCB->CFSR/HFSR`, recover stacked PC from MSP/PSP; map to source with `arm-none-eabi-addr2line`. [T2: ST-PM0214 §2.3.7 §2.4.3 §4.4.10 §4.4.14] If CFSR.IMPRECISERR is set, the stacked PC is not the faulting instruction (asynchronous bus fault; BFAR not written); on Cortex-M7 the stacked context can even belong to a later handler. [T2: Arm-Keil-AN209 p.3, p.10, p.14]
- Prefer `defmt`/RTT/ITM logging over UART printf when timing matters. [경험칙, 출처 미확보]

## Logic analyzer / scope strategy

- Logic analyzer for protocol correctness (use protocol decoders); scope for signal integrity (rise times, ringing, voltage levels). [경험칙, 출처 미확보]
- Trigger on the failure, not the happy path (e.g., trigger on NACK, error frame, or a GPIO you toggle in the error handler). [경험칙, 출처 미확보]
- Instrument firmware: toggle a spare GPIO at key points to correlate code with bus traffic. [경험칙, 출처 미확보]

## Report format

When diagnosing, present: **observed symptom → layer isolated → evidence → most likely cause → cheapest next test**. One hypothesis tested at a time.
