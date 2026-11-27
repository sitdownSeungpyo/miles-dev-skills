---
name: hw-debug
description: Hardware and communication debugging — UART/serial, I2C, SPI, CAN, BLE, SWD/JTAG, logic analyzers, oscilloscope strategy. Use when firmware "doesn't respond", a bus device isn't detected, data is corrupted, or the user is debugging serial/CAN/I2C/SPI communication. Schematic/PCB design review before a build → kicad-pcb.
---

# Hardware & Bus Debugging

Systematic hardware debugging. Always narrow the problem layer-by-layer: power → clock → electrical → protocol → firmware logic. Never guess-and-flash repeatedly.

## First questions (ask or check before proposing fixes)

1. Did this ever work, or is it a new bring-up? What changed last?
2. Is it reproducible or intermittent? (Intermittent → suspect power, ground, EMI, race conditions.)
3. What test equipment is available (logic analyzer, scope, multimeter)?

## Serial / UART

- 90% of failures: **baud mismatch, TX/RX swapped, missing common ground, wrong logic level (5V vs 3.3V)**. Check these in that order.
- Garbage characters → baud/clock error (check MCU clock config; internal RC oscillators drift), or level mismatch.
- Works on bench, fails in field → ground loops, cable length, missing termination; suggest RS-485 for long runs.
- Windows: identify port via `[System.IO.Ports.SerialPort]::GetPortNames()` or Device Manager; monitor with `pio device monitor` / PuTTY.

## I2C

- Device not ACKing: scan first (`i2cdetect`, or a scanner sketch). No devices at all → check pull-ups (2.2k–10k), bus voltage, SDA/SCL swap.
- Stuck bus (SDA held low): clock out 9 pulses manually, then re-init peripheral — put this recovery in production firmware.
- Address confusion: datasheets mix 7-bit and 8-bit (shifted) addresses — verify both interpretations.
- Long wires/EMI → drop to 100 kHz, stronger pull-ups, shielded cable.
- SMBus (smart batteries, chargers): not plain I2C — it adds a clock-low timeout and an optional PEC byte (per SMBus spec). PEC failures: check the CRC covers the address bytes (write and read) as well as data. Gauges may NACK while asleep — wake/retry per datasheet. Example of the 7/8-bit trap: bq40z80 code uses `0x16` (8-bit form of 7-bit `0x0B`).

## SPI

- No/garbage data: verify **mode (CPOL/CPHA)** against datasheet first, then CS polarity/timing, then MISO/MOSI orientation.
- Multiple slaves: each CS deasserted high before another asserts; check for MISO not tri-stating (bus contention).
- High speed failures → reduce clock, check trace length and ringing on scope.

## CAN / CAN-FD

- Bus-off or no ACK: exactly two 120Ω terminators (measure ~60Ω across H/L, powered off), matching bitrate + sample point (~87.5%).
- Single node on bench never gets ACK — use loopback mode or a second node for testing.
- Tools: `candump`/`cansend` (SocketCAN on Linux), PCAN/Kvaser on Windows; decode with DBC where available.

## RS-485

- Half-duplex direction: assert DE before sending; release it on **TC (transmission complete — last stop bit out)**, never on TXE or DMA-complete, or the last byte gets truncated. Prefer the UART's hardware DE pin or an auto-direction transceiver over GPIO timing. Bound the DE assertion time in firmware: one node with DE stuck on silences the whole bus.
- Last byte of every reply corrupted → DE released too early. First byte lost → responder answered before the master released the bus: add/check the protocol's response delay.
- Termination: one resistor at each physical end only (120 Ω typical; match cable impedance), none on stubs. Adapters should make it switchable. Fail-safe bias once per bus: non-inverting line (A/D+, per transceiver datasheet) pulled up, inverting line pulled down, values per datasheet — or use failsafe transceivers.
- No data at all → A/B swapped (vendors label A/B inconsistently), missing common ground/reference, or DE stuck asserted by another node.
- Handle UART error flags (overrun, framing, noise): clear them and re-arm RX interrupts. An un-cleared overrun can lock up the RX path.
- Parser: an inter-byte/packet timeout resets the state machine to idle; checksum failures are counted and the packet dropped, never acted on.
- Debug: logic analyzer on TX + DE + RX to see turnaround; scope the A–B differential at both ends for reflections.

Sources: RoMeLaUCLA/romela-motor-driver (stm32f4xx_it.c `RS485_RXEN()` on USART TC; Data_Comm.c; README changelog "MCU lock up with RS-485 over run"), RoMeLaUCLA/usb2romela (README terminator setting; config.h/main.c 20 ms non-idle timeout, `HAL_UART_ErrorCallback` re-arm).

## SWD/JTAG & on-chip debug

- Can't attach: check reset line, `NRST` config, low-power mode blocking debug (connect under reset), readout protection (RDP).
- Hard fault analysis: read `SCB->CFSR/HFSR`, recover stacked PC from MSP/PSP; map to source with `arm-none-eabi-addr2line`.
- Prefer `defmt`/RTT/ITM logging over UART printf when timing matters.

## Logic analyzer / scope strategy

- Logic analyzer for protocol correctness (use protocol decoders); scope for signal integrity (rise times, ringing, voltage levels).
- Trigger on the failure, not the happy path (e.g., trigger on NACK, error frame, or a GPIO you toggle in the error handler).
- Instrument firmware: toggle a spare GPIO at key points to correlate code with bus traffic.

## Report format

When diagnosing, present: **observed symptom → layer isolated → evidence → most likely cause → cheapest next test**. One hypothesis tested at a time.
