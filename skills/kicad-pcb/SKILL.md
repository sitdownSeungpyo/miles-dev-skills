---
name: kicad-pcb
description: Schematic and PCB design/review in KiCad for robot electronics — motor drivers, BMS, MCU boards, RS-485/CAN interfaces. Runs ERC/DRC with kicad-cli, checks BOM, footprints and symbol-footprint pinout, reviews power path, gate-driver and current-sense layout, and prepares gerber/drill/position fab outputs. Use when working with .kicad_sch/.kicad_pcb/.kicad_pro files or asked to design, review or export a schematic or PCB. Not for bench debugging of an already-built board (use hw-debug).
---

# KiCad Schematic & PCB Review

Design review on files, not on copper. Every result from this skill is **설계 검토만, 실측 미검증** until the assembled board is measured. Numeric limits (clearance, creepage, current, trace width, thermal) come **per datasheet / per fab capabilities / per the project's design rules** — never from memory.

## When to use

- Creating or editing a schematic/PCB in KiCad, or reviewing one before a fab order.
- Running ERC/DRC, generating BOM, gerbers, drill and pick-and-place files.
- Reviewing robot boards: motor drivers, BMS, MCU boards, RS-485/CAN interfaces, E-stop circuits.
- Board already built and misbehaving on the bench → `hw-debug` instead.

## First questions

1. KiCad version (`kicad-cli version`)? Flags below are from the KiCad 9.0 CLI docs; confirm with `kicad-cli <cmd> --help` on the installed version.
2. Which fab and assembly house? Their capability sheet sets the DRC rules — load it, don't guess.
3. Is the project under git with a clean working tree? If not, ask before any write.

## Review workflow (in order — don't skip ahead)

Write all reports and outputs under a gitignored dir (e.g. `out/`) or a temp dir, never the project root (create it first).

1. **ERC** — schematic first:
   `kicad-cli sch erc --severity-all --format json --exit-code-violations -o out/erc.json board.kicad_sch`
   (exit code 0 = no violations, 5 = violations found). Triage every error; a waiver (no-connect flag, exclusion) needs a stated reason, not "to silence ERC".
2. **DRC with schematic parity**:
   `kicad-cli pcb drc --schematic-parity --severity-all --format json --exit-code-violations -o out/drc.json board.kicad_pcb`
   Parity needs the matching schematic/project next to the PCB; if it can't run, report "parity 불가" — never skip silently. Parity failures (footprint missing, net mismatch) block everything after this step.
3. **BOM / footprint check**:
   `kicad-cli sch export bom -o out/bom.csv board.kicad_sch` (no `--format`; uses `--preset` / `--format-preset`).
   For each line: MPN present, footprint matches the datasheet package drawing, symbol pin numbers map to footprint pads (check the datasheet pin table, especially MOSFETs, regulators, transceivers), voltage/current/power ratings checked against the circuit, DNP parts marked.
4. **Fab outputs** — only after 1–3 are clean or every remaining violation is explained:
   - `kicad-cli pcb export gerbers -o out/gerbers/ board.kicad_pcb`
   - `kicad-cli pcb export drill -o out/gerbers/ board.kicad_pcb` (`--format excellon` default)
   - `kicad-cli pcb export pos --side both --format csv --units mm -o out/pos.csv board.kicad_pcb`
   Open the gerbers in a viewer (KiCad GerbView or the fab's) and check outline, drill, paste and mask layers before calling them ready.

Report: ERC/DRC counts by severity, each unresolved item with location and reason, BOM issues, then the robot checklist below.

## Robot-board checklist (phrase findings as pass / fail / 확인 불가)

**Power path & protection**
- Reverse-polarity protection present on every external power input; its loss and rating checked per datasheet against the expected load.
- Fuse/eFuse or current limit on battery inputs; inrush considered: pre-charge wherever a switch (BMS FET, contactor, E-stop relay, hot-plug connector) closes onto bulk capacitance.
- Bulk and local decoupling placed at the pins they serve; return paths short.
- Regen energy has a hardware sink (clamp / brake chopper) sized for worst-case kinetic energy and working with the battery disconnected — BMS charge acceptance is not enough (the BMS may open its CHG FET at any time). Check the bus can't be pumped above component ratings.

**Motor driver / current loops**
- High di/dt loop (bus caps → high-side FET → low-side FET → return) is physically small and on adjacent layers.
- Current-sense shunts use Kelvin connections; sense traces routed as a pair to the amplifier, away from switch nodes.
- Gate driver: gate and return traces short and paired, bootstrap cap at the driver pins, gate resistors present, driver ground referenced correctly to the power stage.
- Gate-driver EN and PWM inputs have pulls to the off state, so MCU reset, boot or blank flash keeps the bridge off.
- Switch node copper only as large as needed; thermal path (copper pour, vias, heatsink) sized per FET/driver datasheet thermal data.
- Thermal sensor (NTC etc.) near the hottest parts if firmware derates on temperature.

**BMS**
- Cell sense lines fused/filtered per the BMS IC datasheet; routed away from high-current paths.
- Charge/discharge FET orientation and body-diode direction match the intended current flow.

**CAN / RS-485**
- Termination is defined per bus topology — only at bus ends; switchable on boards that may sit mid-bus.
- ESD/TVS protection at the connector, before the transceiver, with a short path to ground.
- Transceiver supply decoupled; fail-safe biasing on RS-485 considered; isolation (if specified) keeps the creepage gap free of copper per the isolator datasheet.

**Connectors & test**
- Connectors keyed and locking where cables see vibration; no two same-type connectors where swapping them damages the board (or the pinout is safe if swapped).
- Pin 1 and polarity marked on silkscreen; connector current per pin checked per datasheet.
- Test points on each power rail, ground, key signals (bus lines, gate signals, current-sense outputs), and the debug/programming header reachable with the board in its enclosure.

**E-stop / safety circuit**
- E-stop path cuts power or disables gate drive in hardware, not only via MCU firmware. If it removes bus power, the drive side keeps its regen clamp.
- E-stop circuit separated from the noisy power stage; NC loop, so an open wire = stop.
- Input filtering may delay release freely; any assertion delay (RC or firmware) has a stated maximum counted in the stop-time budget.
- Safety signals not shared with general-purpose GPIO or routed through connectors that can be mis-mated.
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
