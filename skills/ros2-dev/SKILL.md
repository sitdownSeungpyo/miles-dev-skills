---
name: ros2-dev
description: Production-grade ROS 2 development — packages, nodes, launch files, QoS, TF2, Nav2/MoveIt2, micro-ROS, colcon builds. Use when working with ROS 2 code, .launch.py files, package.xml, URDF, or when the user mentions robots, nodes, topics, services, or actions. Also load for real-time ROS 2 work — PREEMPT_RT, ros2_control loops, DDS QoS, RMW/shared-memory transport, executor or thread priorities, memory locking and memory headroom — it requires a before/after RT and memory check. Load before writing or delegating ROS 2 code (including before briefing an executor).
---

# ROS 2 Development

Expert guidance for ROS 2 (Humble/Iron/Jazzy) robotics development.

## Workflow

1. **Identify the distro first**: check `ROS_DISTRO` env var or `package.xml` format before writing code. API differences between Humble and Jazzy matter (e.g., `rclcpp` executor APIs).
2. **Package structure**: always generate compliant packages:
   - Python: `ros2 pkg create --build-type ament_python <name>`, entry points in `setup.py`, nodes in `<pkg>/<pkg>/`.
   - C++: `ament_cmake`, targets registered with `rclcpp_components` when composable.
3. **Build & verify**: `colcon build --symlink-install --packages-select <pkg>` then `source install/setup.bash` (or `local_setup.ps1` on Windows). Never skip sourcing after build.

## Node design rules

- Prefer **composable nodes** (`rclcpp_components` / lifecycle nodes) over standalone executables for production.
- Use **lifecycle nodes** for anything managing hardware (configure → activate → deactivate cleanup path).
- Timers and callbacks must be non-blocking; long work goes to a separate callback group + `MultiThreadedExecutor`.
- Declare all parameters with descriptors and defaults; support runtime reconfigure where sensible.

## QoS — get it right

| Use case | Profile |
|---|---|
| Sensor streams (lidar, camera, IMU) | `SensorDataQoS` (best-effort, small depth) |
| Commands (cmd_vel) | reliable, volatile, depth 1–10 |
| Latched state (map, robot_description) | reliable, `transient_local`, depth 1 |

QoS mismatch (best-effort pub → reliable sub) silently drops connections — always check with `ros2 topic info -v` when a subscription receives nothing.

## Debugging checklist

```bash
ros2 node list && ros2 topic list
ros2 topic info -v /topic        # QoS + endpoint check
ros2 topic hz /topic             # rate check
ros2 doctor --report             # environment issues
ros2 run tf2_tools view_frames   # TF tree
```
- Nodes can't see each other → check `ROS_DOMAIN_ID` and DDS (CycloneDDS vs FastDDS) mismatch.
- TF errors → verify `use_sim_time` consistency across all nodes.

## Launch files

- Python launch files; use `DeclareLaunchArgument` + `LaunchConfiguration` for every tunable.
- Group namespaced nodes with `GroupAction` + `PushRosNamespace`.
- Include other launch files via `IncludeLaunchDescription` with `PathJoinSubstitution(FindPackageShare(...))` — never hardcode paths.

## micro-ROS (ESP32/STM32/RP2040)

- Agent on host: `ros2 run micro_ros_agent micro_ros_agent serial --dev <port> -b 115200`.
- On MCU: allocate all entities at init (no dynamic allocation in loop), use `rclc_executor` with fixed handle count, and always check return codes (`RCCHECK`).
- Transport choice: serial for bench, UDP over WiFi for ESP32 in the field.

## RT / memory preflight and post-change check

Tags as in the legend in `references/hardware/SOURCES.md`; every rule is mandatory regardless of tag.

Same steps as embedded-firmware "RT / memory preflight and post-change check" (baseline → headroom policy → re-measure → 측정 불가 path → who measures, then the mandatory report block), applied to Linux RT, ros2_control loops and DDS. Applies to every change touching an RT thread or loop, its priority/affinity, allocation, memory locking, executor/callback groups, QoS, RMW or transport config. [경험칙, 출처 미확보]

1. **Baseline on the target (record command + load scenario for each number):**
   - Kernel: `uname -r`, `uname -v`, and whether the kernel config has `CONFIG_PREEMPT_RT` (e.g. `/boot/config-$(uname -r)`, or `zcat /proc/config.gz` when `CONFIG_IKCONFIG_PROC` is set; `/sys/kernel/realtime` reads 1 on RT kernels). Without an RT kernel a hard deadline is unlikely to hold. [T2: Linux-man-sched.7 §Real-time features in the mainline Linux kernel] [T2: ROS2-Jazzy-RealTime §Latency] (config file paths: [경험칙, 출처 미확보]; `/proc/config.gz`, `/sys/kernel/realtime`: [추정])
   - CPU isolation: `cat /proc/cmdline` (`isolcpus`, `nohz_full`, `rcu_nocbs`), `/proc/irq/*/smp_affinity_list` for the NICs/buses the loop depends on, CPU governor (`/sys/devices/system/cpu/cpu*/cpufreq/scaling_governor`). [경험칙, 출처 미확보]
   - Scheduling: `chrt -p <tid>` and `taskset -cp <tid>` for every RT thread (policy, priority, affinity); `ulimit -r` / `rtprio` in `/etc/security/limits.conf` (don't use 99); RT throttling `/proc/sys/kernel/sched_rt_runtime_us`. [T2: ROS2-Jazzy-RealTime §Setting permissions for the scheduler] [T2: Linux-man-sched.7 §Privileges and resource limits, §Limiting the CPU usage of real-time and deadline processes]
   - Memory: `mlockall(MCL_CURRENT | MCL_FUTURE)` after init, with stack pages prefaulted; no `fork()` after locking; `ulimit -l` / `memlock` limit; RSS and locked size (`/proc/<pid>/status` VmRSS, VmLck); minor/major page faults during the RT phase (e.g. `ps -o min_flt,maj_flt -p <pid>` sampled before/after the run) — expect 0 after init. Per-thread faults: fields 10 (minflt) and 12 (majflt) of `/proc/<pid>/task/<tid>/stat`. glibc: `mallopt(M_TRIM_THRESHOLD, -1)` and `mallopt(M_MMAP_MAX, 0)` before `mlockall` so freed memory isn't returned and large blocks don't come from fresh `mmap`; no `system()`/`popen()` from an RT process (they fork). No allocation in the RT loop after init. [T2: Linux-man-mlock.2 §NOTES] [T2: ROS2-Jazzy-RealTime §Background, §Run the tests, §Adjust permissions for memory locking] (ps/proc commands, stat fields, mallopt, system/popen: [경험칙, 출처 미확보])
   - DDS / ROS 2: `RMW_IMPLEMENTATION`; QoS of every RT topic — reliability, durability and deadline from `ros2 topic info -v`; history kind + depth from the code / QoS override YAML (not assumed from `topic info`); shared-memory / zero-copy transport config (RMW vendor XML), executor type, callback groups and their threads, preallocated or loaned messages. ros2_control: `update_rate` and the controller_manager thread's policy/priority/affinity. [T2: ROS2-Jazzy-QoS §QoS policies] (`ros2 topic info -v` fields, history source, transport/executor/ros2_control items: [경험칙, 출처 미확보]; history not shown by `topic info -v`: [추정])
2. **Headroom policy**: as embedded-firmware step 2 — project margins (RSS vs RAM, memlock limit, deadline/max latency); none defined → raw numbers + "margin 미정의", flag, ask; no invented percentage. [경험칙, 출처 미확보]
3. **After**: re-measure the same items the same way and fill the report table below; flag changed priority/affinity/QoS/RMW, new allocation or page faults in the RT phase, worse max latency. If the RT path changed, measure latency on the target under the same load before and after: the loop's own latency histogram and/or `cyclictest -q -m -p <prio> --affinity=<cpu> -i <interval_us> -h <max_us> -D <duration>`. Run cyclictest only with actuators disabled / the robot in a safe state, from the main session with user approval; choose `<prio>` relative to the controller thread's priority and state it (a cyclictest above the controller can starve it). Report max (and the histogram), not only mean. [T2: rt-tests-cyclictest.8 §OPTIONS] [T2: ROS2-Jazzy-RealTime §Latency] (safe-state, prio choice: [경험칙, 출처 미확보])
4. **No target / no tool → 측정 불가** + reason + exact commands for the user; "호스트 검증만, 보드 미검증" (or "타깃 미검증"); never claim RT config or headroom is fine without numbers; label each number 확인함/추정/모름. [경험칙, 출처 미확보]
5. **Who measures.** The executor returns the host-measurable rows (static priorities, affinity, QoS, executor/thread config and stack sizes read from code/config/launch/YAML) plus the exact on-target commands. On-target measurements are main-session-only, with user approval (CLAUDE.md hardware overlay); the main session runs them or asks the user for the numbers. [경험칙, 출처 미확보]

**Mandatory report block.** The final answer of any change in scope MUST contain this table, even if the change is small or the brief called scheduling/mlockall/executor work "out of scope" — "out of scope" never removes the table: [경험칙, 출처 미확보]

```
item | before | after | Δ | margin | status
```

- Host-derivable rows are filled, not 측정 불가: loop / timer period and `update_rate` before/after, QoS per changed topic (reliability, durability, history + depth, deadline) before/after, thread priority/affinity and executor config as written in code/launch/YAML, RMW and transport config.
- Board-only rows (max latency + histogram, page faults in the RT phase, VmRSS/VmLck, measured `chrt`/`taskset`) are marked 측정 불가 with the exact command.
- status per row: OK / regression / margin 미정의 / 측정 불가.
- Before reporting the change done, run `hw-safety-reviewer` (item 17) on it — also when the main session made the edit.

## Testing

- Python: `pytest` + `launch_testing`; C++: `gtest` + `ament_lint_auto`.
- Integration: `launch_testing` with process I/O assertions; bag-replay regression tests via `ros2 bag play`.
