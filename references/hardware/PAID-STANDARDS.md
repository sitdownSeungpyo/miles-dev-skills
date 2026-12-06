# PAID-STANDARDS - paywalled standards, NOT read

**The content of every standard listed here was never read.** A `[유료 표준: ... — 미열람]` tag in skills/ or agents/ only marks that the rule touches that standard's domain. It does not claim the standard says what the rule says, and it is not evidence.

Date of audit: 2026-12-06. Free sources already used are in `SOURCES.md`; per-rule evidence is in `AUDIT.md`.

Conventions:
- `HW` = `agents/hw-safety-reviewer.md`, `HMI` = `skills/robot-hmi-design/SKILL.md`, `FW` = `skills/embedded-firmware/SKILL.md`, `DBG` = `skills/hw-debug/SKILL.md`, `PCB` = `skills/kicad-pcb/SKILL.md`.
- Line numbers are the post-edit numbers recorded in the audit fragments; other agents were editing the files, so re-check before relying on them.
- Scope column: **추정** = from memory (no document opened). The audit fragments gave "which rules" and "why paid" only; the scope wording is mine except where stated.

| standard | scope (one line) | rules it would verify (file:line) | free alternative already used | status |
|---|---|---|---|---|
| IEC 60204-1 | 추정: electrical equipment of machines; stop categories 0/1/2, E-stop circuit, enabling device. | HW:29e, HW:31f; HMI:12, HMI:16, HMI:71; FW:61, FW:67, FW:68; PCB:78 | Partial: `EU-2006/42/EC` Annex I §1.2.1, §1.2.4.3, §1.2.6 (machinery directive, not the stop-category definitions) | 미열람 |
| IEC 61800-5-2 | 추정: functional safety of adjustable-speed drives, includes STO (safe torque off). | HW:29f; FW:68 | none | 미열람 |
| ISO 13850 | 추정: emergency stop function, design principles. | HW:31j; HMI:12, HMI:16, HMI:19 (red-on-yellow look); FW:68; PCB:78, PCB:79 | Partial: `EU-2006/42/EC` Annex I §1.2.4.3 (E-stop device requirements) | 미열람 |
| ISO 13849-1 | 추정: safety-related parts of control systems, performance levels. | HW:31j; PCB:78 | none | 미열람 |
| IEC 62745 | 추정: cableless control systems of machinery (wireless E-stop). Added by the auditor as the relevant standard; scope not read. | HW:31j | none (`EU-2006/42/EC` §3.3, §3.3.3 covers remote control in general) | 미열람 |
| ISO 13855 | 추정: positioning of safeguards with respect to approach speeds (stopping distance). Added by the auditor; not read. | HW:31a | none | 미열람 |
| ISO 10218 (-1/-2) | 추정: industrial robot safety (robot and robot-system requirements). | HMI:12, HMI:71 (three-position enabling device on pendants) | `OSHA-OTM-IV-4` (covers the 3-position enabling device point) | 미열람 |
| ISO 14118 | 추정: prevention of unexpected start-up of machinery. | FW:61 | Partial: `EU-2006/42/EC` Annex I §1.2.6 ("the machinery must not start unexpectedly") | 미열람 |
| ANSI/ISA-101.01 | 추정: HMI design for process automation (color use, high-performance HMI). | HMI:12, HMI:44 | none | 미열람 |
| ANSI/ISA-18.2 (IEC 62682) | 추정: alarm management lifecycle (priorities, acknowledge vs clear states, shelving). | HMI:12, HMI:52, HMI:53, HMI:54 | `HSE-CHIS6` (priorities and floods only; does not cover ack-vs-clear states or shelving) | 미열람 |
| EEMUA 191 | 추정: alarm systems guide (cited by HSE-CHIS6 for its numbers). | HMI:52, HMI:55 | `HSE-CHIS6` | 미열람 |
| ISO/IEC 9899 | 추정: C language standard (volatile semantics). | FW:22 | none | 미열람 |
| MISRA C:2012 | 추정: C coding guidelines (return-value checks, dynamic memory). | FW:24, FW:27 | none | 미열람 |
| IEC 62133-2 | 추정: safety of secondary lithium cells and batteries. | FW:75 | none (device capability shown by `TI-SLUUBT5C` §3.1, §4.1 only) | 미열람 |
| ISO 11898-1 | 추정: CAN data link layer (ACK semantics). | DBG:42 | `TI-SLOA101` §3.1 (T2 intro, not the standard) | 미열람 |
| ISO 11898-2 | 추정: CAN high-speed physical layer (termination, stubs). | DBG:41; PCB:68 | `TI-SLOA101` §5 (T2 intro, not the standard) | 미열람 |
| TIA/EIA-485-A | 추정: RS-485 electrical characteristics (termination, fail-safe, unit load). | DBG:49; PCB:68 | `TI-SLLA272` §6, §7 (T2 design guide, not the standard) | 미열람 |
| IPC-2221 / IPC-2152 | 추정: PCB design rules; trace width/current, clearance. | PCB:10 | none (rule defers to datasheet / fab capability sheet) | 미열람 |
| IEC 60664-1 | 추정: insulation coordination, creepage/clearance. | PCB:70 | none (value per isolator datasheet) | 미열람 |
| IEC 61000-4-2 | 추정: ESD immunity test levels. | PCB:69 | `TI-SLVA680` §2.1, §2.4 (layout guide, not the test standard) | 미열람 |
| IEC 60947-5-5 | 추정: E-stop device with mechanical latching / direct opening. | PCB:79 | none | 미열람 |

Row count: 21 standards (IPC-2221 and IPC-2152 share one row).

## Not paid-confirmed, not opened

- CiA 301 / CiA 601 (CAN sample-point recommendation, relevant to DBG:41 "~87.5%"): access model not confirmed, not opened. The 87.5% number stays `[경험칙, 출처 미확보]`.
- Bosch CAN 2.0 specification: official free copy not found (HTTP 404 at the two URLs tried). See `AUDIT.md` fetch failures.
- Modbus over Serial Line v1.02: official URL returned 404; only third-party mirrors found, not used (DBG:52).
