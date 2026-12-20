---
name: robot-deploy
description: Deployment and CI/CD for robots and embedded fleets — Docker for ROS 2, cross-compilation, OTA firmware updates, systemd services, GitHub Actions pipelines for firmware and robot software. Use when containerizing robot software, setting up CI for firmware/ROS packages, or planning OTA/fleet updates. Load before writing or delegating OTA, deploy, or CI code (including before briefing an executor).
---

# Robot & Embedded Deployment

Source tags record evidence, not priority: [T1] public spec/regulator text opened · [T2] vendor/SDK doc opened · [유료 표준 — 미열람] applicable paid standard, not read · [경험칙] project engineering rule, no public source cited yet. **Every rule here is mandatory regardless of tag** — a 경험칙 or 미열람 tag is never grounds to skip, soften, or downgrade a rule or a review finding; deviating needs an explicit written risk decision by the user. If a vendor default (T2) behaves differently from a rule (e.g. hardware auto-retry), the rule governs and firmware/hardware must enforce it. Index: references/hardware/SOURCES.md (repo root).

Deployment discipline for software that runs on physical machines: a bad deploy can brick hardware or move a robot unexpectedly. Bias toward staged rollout and rollback paths.

## Docker for ROS 2

- Base on `ros:<distro>-ros-base`; multi-stage build (build stage with colcon, runtime stage copying `install/`).
- `--network=host` + matching `ROS_DOMAIN_ID` for DDS discovery on LAN (or configure CycloneDDS unicast peers instead).
- Device access: map only what's needed (`--device=/dev/ttyUSB0`), add udev rules for stable symlinks (`/dev/robot_lidar`), never run `--privileged` in production.
- `docker compose` per robot: one service per subsystem, `restart: unless-stopped`, healthchecks that actually check topics (e.g., `ros2 topic hz` probe script).

## On-robot services (no Docker)

- systemd units: `After=network-online.target`, `Restart=on-failure` with `RestartSec` backoff, `WatchdogSec` + `sd_notify` for control loops; journald for logs with size caps.
- Environment sourced in the unit (`ExecStart=/bin/bash -c 'source install/setup.bash && ros2 launch ...'`).

## CI (GitHub Actions patterns)

- **Firmware**: build all PlatformIO/IDF/CMake targets on every PR; fail on warnings; attach `.bin`/`.elf` + size report as artifacts; tag-triggered release job signs images. [경험칙, 출처 미확보]
- **ROS packages**: `industrial_ci` or colcon build + test in the target distro container; lint (`ament_lint`) gates merge.
- Host-runnable unit tests always in CI; hardware-in-the-loop tests on a self-hosted runner wired to a bench board — separate required vs nightly jobs. [경험칙, 출처 미확보]

## OTA firmware updates

- Non-negotiables: A/B partitions (or MCUboot slots), image signing with production keys, version check, **self-test after boot with automatic rollback** if the new image doesn't confirm health. [T2: MCUboot-design §Boot swap types, §Downgrade prevention] [T2: MCUboot-imgtool §Incorporating the public key into the code] [T2: Espressif-ESP-IDF-OTA §App Rollback, §Anti-rollback]
- Staged rollout: bench board → one canary robot → fleet. Never fleet-wide in one step. [경험칙, 출처 미확보]
- Track versions server-side; devices report firmware version in every heartbeat. [경험칙, 출처 미확보]

## Cross-compilation

- Prefer building in an ARM container (`docker buildx --platform linux/arm64`) or on-target for small fleets; sysroot cross-compile only when build time forces it.
- Pin toolchain versions in the repo (container tag or `toolchain.cmake`), never "whatever is installed".

## Release checklist

1. Changelog + tagged version; firmware and app protocol versions compatible. [경험칙, 출처 미확보]
2. Rollback path tested (not just present). [경험칙, 출처 미확보]
3. Config/calibration files migrate or are preserved. [경험칙, 출처 미확보]
4. E-stop and safety behavior verified on canary before fleet rollout. [경험칙, 출처 미확보]
5. RT targets: before rollout, each target's RT kernel, `rtprio`/`memlock` limits, CPU isolation/IRQ affinity, RT thread priorities/affinity and memory-locking config match the baseline measured per ros2-dev / embedded-firmware "RT / memory preflight and post-change check"; a mismatch or a missing baseline blocks rollout. [경험칙, 출처 미확보]
