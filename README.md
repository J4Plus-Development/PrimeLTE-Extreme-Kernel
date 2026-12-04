<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="art/hero-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="art/hero-light.svg">
  <img src="art/hero-dark.svg" alt="J4Plus Holistic Kernel for Samsung Galaxy J4+ (SM-J415F)" width="100%">
</picture>

<br><br>

<p align="center">
  <a href="https://github.com/smartworldarafath/J4Plus-Kernel-LOS19.1/releases">Releases</a> &bull;
  <a href="#target-platform-and-compatibility">Compatibility</a> &bull;
  <a href="#engineering-changes">Engineering Changes</a> &bull;
  <a href="#verification-summary">Verification</a> &bull;
  <a href="#building-from-source">Build</a> &bull;
  <a href="#installation">Installation</a> &bull;
  <a href="#rollback-and-recovery">Rollback</a>
</p>

<br>

<p align="center">
  <a href="#target-platform-and-compatibility"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-device.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-device.svg"><img src="art/badges/dark/pill-device.svg" alt="SM-J415F / j4primelte" height="44"></picture></a>
  <a href="#target-platform-and-compatibility"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-kernel.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-kernel.svg"><img src="art/badges/dark/pill-kernel.svg" alt="Linux 3.18.120" height="44"></picture></a>
  <a href="#target-platform-and-compatibility"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-rom.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-rom.svg"><img src="art/badges/dark/pill-rom.svg" alt="LineageOS 19.1" height="44"></picture></a>
  <a href="#installation"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-magisk.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-magisk.svg"><img src="art/badges/dark/pill-magisk.svg" alt="Magisk 30.7 Ready" height="44"></picture></a>
</p>

<p align="center">
  <a href="#1-wall-charging-and-power-delivery"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-charging.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-charging.svg"><img src="art/badges/dark/pill-charging.svg" alt="7.5W-8.5W Safe Charge" height="44"></picture></a>
  <a href="#3-memory-management-and-direct-zram"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-zram.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-zram.svg"><img src="art/badges/dark/pill-zram.svg" alt="4-Stream LZ4 ZRAM" height="44"></picture></a>
  <a href="#4-storage-io-and-networking"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-scheduler.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-scheduler.svg"><img src="art/badges/dark/pill-scheduler.svg" alt="Deadline + Cubic" height="44"></picture></a>
  <a href="COPYING"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-license.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-license.svg"><img src="art/badges/dark/pill-license.svg" alt="GPL-2.0" height="44"></picture></a>
</p>

</div>

---

## Overview

**J4Plus Holistic Kernel** is an engineering-focused Linux `3.18.120` kernel tree for the Samsung Galaxy J4+ (`SM-J415F` / `j4primelte`) running **LineageOS 19.1 (Android 12.1)**. Built cleanly on top of `J415-dev/android_kernel_samsung_msm8917`, it resolves specific bottlenecks observed in stock LineageOS 19.1 builds—artificially limited `3.1W` wall charging, competing `ZSWAP`/`VNSWAP` swap interception ahead of `ZRAM`, suboptimal default CPU/I/O/TCP policies, and excess debug overhead—while preserving `ramdisk.cpio`, SELinux enforcing state, and Magisk `30.7`.

> **Package Model:** Distributed as a kernel-only **AnyKernel3** archive (`Image.gz-dtb`) bundled with Magisk `v30.7` static `magiskboot`. Existing Magisk ramdisk patches remain byte-for-byte intact during installation.

---

## Target Platform and Compatibility

| Component | Specification |
| :--- | :--- |
| **Device** | Samsung Galaxy J4+ (`j4primelte`, `SM-J415F`, `SM-J415FN`, `SM-J415G`, `SM-J415GN`, `SM-J415N`) |
| **SoC / Architecture** | Qualcomm Snapdragon 425 (`MSM8917`, ARMv7-A 32-bit, `VMSPLIT_3G`) |
| **PMIC / Fuelgauge** | Samsung `S2MU005` Charger and Fuelgauge (`drivers/battery_v2/`) |
| **Board Device Trees** | `msm8917-sec-j4primelte-sea-open-r00..r06` (verified against `Rev06`) |
| **Target OS / Root** | LineageOS 19.1 (Android 12.1), Magisk `30.7` (Legacy SAR) |
| **Kernel Release String** | `3.18.120-LineageOS` (`0` external `.ko` modules) |
| **Toolchain Baseline** | `arm-linux-androideabi-4.9` (`-Os`, Python 3 `gcc-wrapper.py` host compatibility) |

---

## Engineering Changes

### 1. Wall Charging and Power Delivery

The upstream `j4primelte` DTS files omitted an explicit `cable_number` entry for `SEC_BATTERY_CABLE_TA` (`0x3`), falling back to `1000 mA` / `1200 mA` defaults (`~3.1W–5W` observed charging).

- **TA Wall Adapter Limits (`0x3`):** Added `current_group_12` (`1550 mA` input limit, `1700 mA` fast charging current) and raised `default_input_current` / `default_charging_current` across `msm8917-sec-j4primelte-sea-open-r00..r06.dts`.
- **Screen-On SIOP Ceiling:** Raised conservatively from `1000 / 1000 mA` to `1100 mA` input / `1200 mA` charge to improve active charging while keeping thermal output controlled.
- **USB SDP & Bounds Safety:** Mapped cable `0x0` into `current_group_1` (`500 / 500 mA`), guarded `sec_bat_store_attrs()` so restricted/USB SDP cables stay capped at `default_usb_*`, prevented generic `1500` init writes from downgrading the `1550 / 1700 mA` TA profile, fixed Samsung's off-by-one `for (i = 0; i <= len; i++)` DT loop in `sec_bat_parse_dt()`, and added `SEC_BATTERY_CABLE_MAX` bounds checks in `sec_bat_show_attrs()`.
- **Hardware Safety Preserved:** `chg_float_voltage` (`4350 mV`), MIVR, AICL, OVP/OCP, thermal cutoffs, and swelling protections remain stock.

### 2. CPU Responsiveness and Touch Boost

- Switched default CPU governor from `performance` to **`interactive`** (`CONFIG_CPU_FREQ_DEFAULT_GOV_INTERACTIVE=y`).
- Tuned `cpufreq_interactive.c` defaults (`DEFAULT_TARGET_LOAD=80`, `DEFAULT_GO_HISPEED_LOAD=85`, `DEFAULT_MIN_SAMPLE_TIME=40ms`, `io_is_busy=1`, `align_windows=1`, `fast_ramp_down=1`) for balanced scaling on Cortex-A53 cores.
- Trimmed excessive `input_booster` hold durations (`head_times` / `tail_times`) in `j4primelte` DTS tables to avoid holding peak frequencies after short touch interactions.

### 3. Memory Management and Direct ZRAM

Upstream LineageOS 19.1 enabled `CONFIG_ZRAM=y` without disabling Samsung's legacy `CONFIG_ZSWAP=y`, `CONFIG_FRONTSWAP=y`, and `CONFIG_VNSWAP=y`—causing `frontswap_store()` in `mm/page_io.c` to intercept swap pages ahead of `/dev/block/zram0` and halving `vm_swappiness` in `mm/vmscan.c`.

- **Direct Multi-Stream LZ4 ZRAM:** Disabled `FRONTSWAP`, `ZSWAP`, `VNSWAP`, `DIRECT_RECLAIM_FILE_PAGES_ONLY`, and `FIX_INACTIVE_RATIO`; updated `drivers/block/zram/zram_drv.c` to default to `lz4` compression (`CONFIG_ZRAM_LZ4_COMPRESS=y`) and `num_possible_cpus()` (`4`) compression streams on both initialization and reset.
- **`statlmkd` and Swappiness `0..200`:** Guarded `task_statlmkd()` in `fs/proc/task_mmu.c` cleanly (`#ifdef CONFIG_ZSWAP ... #elif defined(CONFIG_ZRAM)`) for Android LMKD reporting, and decoupled `CONFIG_INCREASE_MAXIMUM_SWAPPINESS` from `ZSWAP` (`depends on SWAP`) so userspace init scripts can tune `vm.swappiness` across `0..200`.

### 4. Storage I/O and Networking

- **eMMC Block Scheduler:** Set `deadline` as the default scheduler (`CONFIG_DEFAULT_DEADLINE=y`, `read_expire=HZ/5`, `write_expire=2*HZ`, `writes_starved=4`) while keeping `cfq` and `CONFIG_CFQ_GROUP_IOSCHED=y` built-in for ROM cgroup/blkio rules.
- **TCP Congestion Control:** Switched default from `bic` to **`cubic`** (`CONFIG_DEFAULT_CUBIC=y`) with `westwood` and `htcp` built directly into the kernel (`=y`).

### 5. Power Efficiency and Debug Hygiene

- Enabled **`CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y`** to batch deferrable workqueues onto active cores during idle periods.
- Silenced periodic bit-banged S2MU005 fuelgauge/charger register dump logs (`fuelgauge,fg_log_enable = <0x0>`, `EN_TEST_READ 0`).
- Disabled unused debug overhead (`DEBUG_INFO`, `SCHED_DEBUG`, `SYSRQ_SCHED_DEBUG`, `DEBUG_PREEMPT`, `CPU_FREQ_SWITCH_PROFILER`, `MSM_SMD_DEBUG`, `MSM_SMP2P_TEST`, `SEC_DEBUG_POWER_LOG`, `SEC_DEBUG_TSP_LOG`, `FB_MSM_MDSS_XLOG_DEBUG`, `USB_DEBUG_DETAILED_LOG`, `MMC_PERF_PROFILING`, `SDFAT_STATISTICS`) while keeping `SEC_DEBUG_SUMMARY`, SELinux, Binder, Ashmem, Netfilter UID firewall, and Magisk hooks intact.

---

## Verification Summary

All verification runs below were performed off-device on the host prior to release:

1. **ARM32 AnyKernel3 Installer Verification (`update-binary` Chroot + Loop Block Device):**
   - Executed `META-INF/com/google/android/update-binary` under `qemu-arm` inside an isolated ARM32 BusyBox chroot against a `33,554,432`-byte `/dev/loop0` copy of the device's Magisk `30.7` boot partition (with `/system/build.prop` intentionally absent to verify SAR mount safety).
   - **Observed Result:** Exit code `0`, `ramdisk.cpio` SHA-256 preserved byte-for-byte (`4ff21cf23d82f185ffcc2ce5f321ca2908a1415619a939e4d21ab6e97c5fdd4a`), `want_initramfs` patch verified (`skip_initramfs=0`), `zImage` (`10,310,448` bytes) + DTB (`1,424,486` bytes) cleanly packed within partition headroom.
2. **QEMU ARM32 Early Boot of Repacked `j4primelte Rev06` Image:**
   - Booted the unpacked `zImage` + `msm8917-sec-j4primelte-sea-open-r06.dtb` in `qemu-system-arm -M virt,highmem=off` and captured guest `__log_buf` (`0x41858834`) via QMP: confirmed `zImage` decompression, MMU bring-up, `Linux version 3.18.120-LineageOS`, and `Machine model: Samsung J4PRIMELTE SEA OPEN PROJECT Rev06` initialization. *(Full SoC peripheral drivers require MSM8917 hardware.)*
3. **Live Linux `3.18.120-LineageOS` Userspace ZRAM and Subsystem Stress Test (QEMU ARMv7 VM):**
   - Compiled this modified `3.18.120` tree for `ARCH_VIRT` and booted BusyBox `/init` with a static ARM32 `zram_stress` binary in `128 MB` RAM backed by `256 MiB` `/dev/zram0`.
   - **Observed Output:** `io scheduler deadline registered (default)`, `ZRAM_COMP=lzo [lz4]`, `ZRAM_STREAMS=4`, `WQ_PE=Y`, `TCP_DEFAULT=cubic` (with `westwood`/`htcp`), `SWAPPINESS_160_TEST=160`, `STATLMKD: 32803 24629 4053`, `ZRAM_MEM_VERIFY=PASS_32768_PAGES_ZERO_ERRORS`, and `VIRTUAL_STRESS_RESULT=100%_PASSED`.

---

## Building from Source

Compilation requires a **case-sensitive Linux filesystem** (`ext4`) and an ARM32 EABI toolchain (tested with `arm-linux-androideabi-4.9` on Ubuntu WSL2):

```bash
git clone https://github.com/smartworldarafath/J4Plus-Kernel-LOS19.1.git
cd J4Plus-Kernel-LOS19.1
export CROSS_COMPILE=/path/to/arm-linux-androideabi-4.9/bin/arm-linux-androideabi-
./build.sh
```

`build.sh` builds `j4primelte_defconfig` into `out/`, appends all `j4primelte` DTBs onto `Image.gz` (`Image.gz-dtb`), and packages `AnyKernel3-J4Plus-LOS19.1-Upgrade.zip`.

---

## Installation

1. Download `AnyKernel3-J4Plus-LOS19.1-Upgrade.zip` from the [Releases](https://github.com/smartworldarafath/J4Plus-Kernel-LOS19.1/releases) page.
2. Verify file integrity before flashing:
   ```text
   SHA-256: b236f4f8cec1996343df77f61af508e0a5bdd8a8c32487922ad7f6cb2f44b762
   Size:    13,653,732 bytes
   ```
3. Boot into **TWRP Recovery** on your `SM-J415F`.
4. Back up your existing `Boot` partition (`Backup` -> `Boot`) if you have not already created one.
5. Select **Install** -> `AnyKernel3-J4Plus-LOS19.1-Upgrade.zip` -> **Swipe to confirm Flash**.
6. Select **Reboot System** (no cache/Dalvik wipe needed; Magisk `30.7` remains intact without re-flashing).

---

## Rollback and Recovery

1. Reboot into **TWRP Recovery**.
2. Tap **Install** -> **Install Image**.
3. Select your backed-up boot image (e.g., `/sdcard/Download/boot_30.7_backup.img`).
4. Select the **Boot** partition -> **Swipe to confirm Flash** -> Reboot.

---

## Credits and License

- Base MSM8917 LineageOS 19.1 kernel source: [J415-dev/android_kernel_samsung_msm8917](https://github.com/J415-dev/android_kernel_samsung_msm8917)
- Flashing framework: [osm0sis/AnyKernel3](https://github.com/osm0sis/AnyKernel3) and [Magisk](https://github.com/topjohnwu/Magisk) `v30.7` (`magiskboot`)
- Maintained by [smartworldarafath](https://github.com/smartworldarafath) under the **GNU General Public License v2.0** ([COPYING](COPYING)).
