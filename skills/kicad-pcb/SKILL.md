---
name: kicad-pcb
description: Schematic and PCB design/review in KiCad for robot electronics — motor drivers, BMS, MCU boards, RS-485/CAN interfaces. Runs ERC/DRC with kicad-cli, checks BOM, footprints and symbol-footprint pinout, reviews power path, gate-driver and current-sense layout, and prepares gerber/drill/position fab outputs. Use when working with .kicad_sch/.kicad_pcb/.kicad_pro files or asked to design, review or export a schematic or PCB. Not for bench debugging of an already-built board (use hw-debug). Load before designing, reviewing, or delegating schematic/PCB work (including before briefing an executor).
---

# KiCad Schematic & PCB Review

Source tags record evidence, not priority: [T1] public spec/regulator text opened · [T2] vendor/SDK doc opened · [유료 표준 — 미열람] applicable paid standard, not read · [경험칙] project engineering rule, no public source cited yet. **Every rule here is mandatory regardless of tag** — a 경험칙 or 미열람 tag is never grounds to skip, soften, or downgrade a rule or a review finding; deviating needs an explicit written risk decision by the user. If a vendor default (T2) behaves differently from a rule (e.g. hardware auto-retry), the rule governs and firmware/hardware must enforce it. Index: references/hardware/SOURCES.md (repo root).

Design review on files, not on copper. Every result from this skill is **설계 검토만, 실측 미검증** until the assembled board is measured. Numeric limits (clearance, creepage, current, trace width, thermal) come **per datasheet / per fab capabilities / per the project's design rules** — never from memory. [T2: 부품별 데이터시트] [T2: 제조사 공정 규격] [유료 표준: IPC-2221 / IPC-2152 — 미열람]

## When to use

- Creating or editing a schematic/PCB in KiCad, or reviewing one before a fab order.
- Running ERC/DRC, generating BOM, gerbers, drill and pick-and-place files.
- Reviewing robot boards: motor drivers, BMS, MCU boards, RS-485/CAN interfaces, E-stop circuits.
- Board already built and misbehaving on the bench → `hw-debug` instead.

## First questions

1. KiCad version (`kicad-cli version`)? Flags below are from the KiCad 9.0 CLI docs; confirm with `kicad-cli <cmd> --help` on the installed version. [T1: KiCad-CLI-9.0]
2. Which fab and assembly house? Their capability sheet sets the DRC rules — load it, don't guess. [T2: 제조사 공정 규격]
3. Is the project under git with a clean working tree? If not, ask before any write.

## Review workflow (in order — don't skip ahead)

Write all reports and outputs under a gitignored dir (e.g. `out/`) or a temp dir, never the project root (create it first).

1. **ERC** — schematic first:
   `kicad-cli sch erc --severity-all --format json --exit-code-violations -o out/erc.json board.kicad_sch`
   (exit code 0 = no violations, 5 = violations found). [T1: KiCad-CLI-9.0 §Schematic ERC] Triage every error; a waiver (no-connect flag, exclusion) needs a stated reason, not "to silence ERC".
2. **DRC with schematic parity**:
   `kicad-cli pcb drc --schematic-parity --severity-all --format json --exit-code-violations -o out/drc.json board.kicad_pcb`
   Parity needs the matching schematic/project next to the PCB; if it can't run, report "parity 불가" — never skip silently. [T1: KiCad-CLI-9.0 §PCB DRC] Parity failures (footprint missing, net mismatch) block everything after this step.
3. **BOM / footprint check**:
   `kicad-cli sch export bom -o out/bom.csv board.kicad_sch` (no `--format`; uses `--preset` / `--format-preset`). [T1: KiCad-CLI-9.0 §Schematic bill of materials export]
   For each line: MPN present, footprint matches the datasheet package drawing, symbol pin numbers map to footprint pads (check the datasheet pin table, especially MOSFETs, regulators, transceivers), voltage/current/power ratings checked against the circuit, DNP parts marked. [T2: 부품별 데이터시트]
4. **Fab outputs** — only after 1–3 are clean or every remaining violation is explained:
   - `kicad-cli pcb export gerbers -o out/gerbers/ board.kicad_pcb`
   - `kicad-cli pcb export drill -o out/gerbers/ board.kicad_pcb` (`--format excellon` default)
   - `kicad-cli pcb export pos --side both --format csv --units mm -o out/pos.csv board.kicad_pcb`
   [T1: KiCad-CLI-9.0 §PCB Gerber export: one layer per file, §PCB drill file export, §PCB position file export]
   Open the gerbers in a viewer (KiCad GerbView or the fab's) and check outline, drill, paste and mask layers before calling them ready. [경험칙, 출처 미확보]

Report: ERC/DRC counts by severity, each unresolved item with location and reason, BOM issues, then the robot checklist below.

## Robot-board checklist (phrase findings as pass / fail / 확인 불가)

When producing a checklist or review, list every applicable item from the "Power path & protection" and "E-stop / safety circuit" sections explicitly and by name (e.g. NC loop, pre-charge). Generic wording such as "inrush" or "safety circuit" must not be used in place of an item name. [경험칙, 출처 미확보]

**Power path & protection**
- Reverse-polarity protection present on every external power input; its loss and rating checked per datasheet against the expected load. [T2: TI-SLVA139 p.1] [T2: 부품별 데이터시트]
- Fuse/eFuse or current limit on battery inputs; inrush considered: pre-charge wherever a switch (BMS FET, contactor, E-stop relay, hot-plug connector) closes onto bulk capacitance. [T2: TI-SLVA670 §1] [경험칙, 출처 미확보: pre-charge 요구]
- Local HF decoupling at each IC's power pins, on the same layer, no via between cap and pin, shortest return. [T2: TI-SLVA959 §5.3.1]
- Half-bridge DC-link capacitors (bulk + ceramic) at the bridge: they are part of the high di/dt loop (see the power-stage rule below). [T2: TI-SLVA959 §5.3.2 §5.3.3] (bulk DC-link at the bridge: [경험칙, 출처 미확보])
- Additional input bulk capacitance at the power entry point, per the driver datasheet. [T2: TI-SLVA959 §5.1] [T2: 부품별 데이터시트]
- Regen energy has a hardware sink (clamp / brake chopper) sized for worst-case kinetic energy and working with the battery disconnected — BMS charge acceptance is not enough (the BMS may open its CHG FET at any time). Check the bus can't be pumped above component ratings. [T2: TI-SSZTCH8, 조항 미확인] [경험칙, 출처 미확보: 배터리 분리·BMS CHG FET 개방 시나리오]

**Motor driver / current loops**
- High di/dt loop (bus caps → high-side FET → low-side FET → return) is physically small and on adjacent layers. [T2: TI-SLVA959 §6.3.2] [경험칙, 출처 미확보: adjacent layers]
- Current-sense shunts use Kelvin connections; sense traces routed as a pair to the amplifier, away from switch nodes. [T2: TI-SLVA959 §7.6 §7.7 §7.9]
- Gate driver: gate and return traces short and paired, bootstrap cap at the driver pins, gate resistors present, driver ground referenced correctly to the power stage. [T2: TI-SLUA618 §3.1] [T2: TI-SLVA959 §5.2]
- Gate-driver EN and PWM inputs have pulls to the off state, so MCU reset, boot or blank flash keeps the bridge off. [경험칙, 출처 미확보]
- Switch node copper only as large as needed; thermal path (copper pour, vias, heatsink) sized per FET/driver datasheet thermal data. [T2: TI-SLVA959 §2 §6.3.1] [T2: 부품별 데이터시트]
- Thermal sensor (NTC etc.) near the hottest parts if firmware derates on temperature. [경험칙, 출처 미확보]

**BMS**
- Cell sense lines fused/filtered per the BMS IC datasheet; routed away from high-current paths. [T2: 부품별 데이터시트] [경험칙, 출처 미확보: 배선 분리]
- Charge/discharge FET orientation and body-diode direction match the intended current flow. [경험칙, 출처 미확보]

**CAN / RS-485**
- CAN: exactly two terminations, at the two physical bus ends. Prefer termination that can't be removed together with a node (terminator plug or fixed end device). [T2: TI-SLOA101 §5] On-board switchable termination only on nodes that may be a bus end; the switch state is documented per installation and verified as ~60 Ω between H and L with the bus powered off; removing that node must not leave the bus unterminated. [T2: TI-SLOA101 §5] (switch-state documentation: [경험칙, 출처 미확보]) [유료 표준: ISO 11898-2 — 미열람]
- RS-485: termination only at the bus ends; switchable on boards that may sit mid-bus. [T2: TI-SLLA272 §6] [유료 표준: TIA/EIA-485-A — 미열람]
- ESD/TVS protection at the connector, before the transceiver, with a short path to ground. [T2: TI-SLVA680 §2.1 §2.4] [유료 표준: IEC 61000-4-2 — 미열람]
- Transceiver supply decoupled; fail-safe biasing on RS-485 considered; isolation (if specified) keeps the creepage gap free of copper per the isolator datasheet. [T2: TI-SLLA272 §7 §11] [T2: 부품별 데이터시트] [유료 표준: IEC 60664-1 — 미열람]

**Connectors & test**
- Connectors keyed and locking where cables see vibration; no two same-type connectors where swapping them damages the board (or the pinout is safe if swapped). [경험칙, 출처 미확보]
- Pin 1 and polarity marked on silkscreen; connector current per pin checked per datasheet. [T2: 부품별 데이터시트]
- I2C devices that can hang the bus have a reset line or sit on a switched rail, so firmware can recover a stuck bus. [T1: NXP-UM10204 §3.1.16] (board requirement: [경험칙, 출처 미확보])
- Test points on each power rail, ground, key signals (bus lines, gate signals, current-sense outputs), and the debug/programming header reachable with the board in its enclosure. [경험칙, 출처 미확보]

**E-stop / safety circuit**
- E-stop path cuts power or disables gate drive in hardware, not only via MCU firmware. If it removes bus power, the drive side keeps its regen clamp. [유료 표준: ISO 13850 / IEC 60204-1 / ISO 13849-1 — 미열람] [경험칙, 출처 미확보]
- E-stop circuit separated from the noisy power stage; NC loop, so an open wire = stop. [유료 표준: ISO 13850 / IEC 60947-5-5 — 미열람] [경험칙, 출처 미확보]
- Input filtering may delay release freely; any assertion delay (RC or firmware) has a stated maximum counted in the stop-time budget. [경험칙, 출처 미확보]
- Safety signals not shared with general-purpose GPIO or routed through connectors that can be mis-mated. [경험칙, 출처 미확보]
- E-stop / gate-enable / power-path schematic changes also go to `miles-dev-skills:hw-safety-reviewer`.

## KiCAD MCP (optional)

[mixelpixx/KiCAD-MCP-Server](https://github.com/mixelpixx/KiCAD-MCP-Server) — MIT, KiCad 9 and 10, Python + TypeScript MCP server (Node.js 18+, Python 3.11+ per its README). Its tools include `run_erc`, `run_drc`, `get_drc_violations`, `export_bom`, `export_gerber`, `snapshot_project`, plus editing and routing tools. Claude Code registration is `claude mcp add` per its README's "Claude Code" section. Its README also mentions Konnect-EDA (Orchis.ai, closed source), which it says "grew out of this project"; this skill recommends only the MIT server.

Rules when it is connected:
- **Read/analysis first.** ERC, DRC, BOM, component lists and exports are fine.
- **Before any MCP write to `.kicad_sch` / `.kicad_pcb`:** a git commit (or a copied backup when the project has no git) must exist. `snapshot_project` is a checkpoint, not a substitute for git.
- Never pass `force: true` to overwrite a file changed on disk without asking.
- JLCPCB/parts tools: lookup only; API credentials are set by the user, never by Claude.
- After MCP edits, re-run ERC + DRC (and diff the files in git) before trusting the result.

## Never from Claude

- Uploading gerbers to a fab, placing a PCB/assembly order, or ordering parts — including through MCP tools or fab APIs. These are **main-session, user-approved actions**; Claude prepares the files and the checklist, the user submits.
- Claiming a board "works" or "is safe" from ERC/DRC passing — DRC checks rules, not the circuit.
