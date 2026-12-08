<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="art/hero-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="art/hero-light.svg">
  <img src="art/hero-dark.svg" alt="PrimeLTE Extreme Kernel for Samsung Galaxy J4+ (SM-J415F)" width="100%">
</picture>

<br><br>

<p align="center">
  <a href="https://github.com/J4Plus-Development/PrimeLTE-Extreme-Kernel/releases">Releases</a> &bull;
  <a href="#why-primelte-extreme-is-better-than-stock">Why PrimeLTE Extreme</a> &bull;
  <a href="#features">Features</a> &bull;
  <a href="#target-platform-and-compatibility">Compatibility</a> &bull;
  <a href="#installation">Installation</a> &bull;
  <a href="#building-from-source">Build</a> &bull;
  <a href="#rollback">Rollback</a>
</p>

<br>

<p align="center">
  <a href="#target-platform-and-compatibility"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-device.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-device.svg"><img src="art/badges/dark/pill-device.svg" alt="SM-J415F / j4primelte" height="44"></picture></a>
  <a href="#features"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-kernel.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-kernel.svg"><img src="art/badges/dark/pill-kernel.svg" alt="Linux 3.18.140" height="44"></picture></a>
  <a href="#target-platform-and-compatibility"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-rom.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-rom.svg"><img src="art/badges/dark/pill-rom.svg" alt="LineageOS 19.1" height="44"></picture></a>
  <a href="#installation"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-magisk.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-magisk.svg"><img src="art/badges/dark/pill-magisk.svg" alt="Root Agnostic" height="44"></picture></a>
</p>

<p align="center">
  <a href="#power-charging-and-sensors"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-charging.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-charging.svg"><img src="art/badges/dark/pill-charging.svg" alt="1550 / 1700mA TA" height="44"></picture></a>
  <a href="#memory-and-zram"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-zram.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-zram.svg"><img src="art/badges/dark/pill-zram.svg" alt="4-Stream LZ4 ZRAM" height="44"></picture></a>
  <a href="#networking-and-storage"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-scheduler.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-scheduler.svg"><img src="art/badges/dark/pill-scheduler.svg" alt="Deadline eMMC I/O" height="44"></picture></a>
  <a href="COPYING"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-license.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-license.svg"><img src="art/badges/dark/pill-license.svg" alt="GPL-2.0" height="44"></picture></a>
</p>

</div>

## Overview

**PrimeLTE Extreme Kernel** (`3.18.140-PrimeLTE-Extreme`) is a Linux 3.18.140 kernel built for the Samsung Galaxy J4+ (`SM-J415F` / `j4primelte`) on LineageOS 19.1 (Android 12.1). Stock and minimal MSM8917 builds leave several hardware limits active: `598 MHz` GPU caps, no undervolted `652.8 MHz` idle floor, `1000 / 1200 mA` wall-charging fallback, `ZSWAP` / `VNSWAP` blocking `ZRAM`, slow 8-sample `STK3328` sensor averaging, and `bic` TCP congestion. PrimeLTE Extreme fixes each of those in kernel space and ships as a root-agnostic AnyKernel3 zip (`PrimeLTE-Extreme-Kernel-LOS19.1.zip`) with no bundled Magisk.

## Why PrimeLTE Extreme is better than stock

The stock LineageOS 19.1 kernel leaves several hardware caps, swap conflicts, and driver bugs untouched on the 2 GB Snapdragon 425 J4+. PrimeLTE Extreme fixes those directly in kernel space:

| Area | Stock LineageOS 19.1 kernel | PrimeLTE Extreme Kernel | Practical impact |
| :--- | :--- | :--- | :--- |
| Linux base | 3.18.120 | 3.18.140 upstream patches | Security and stability fixes |
| CPU clock and idle floor | Jumps down to 960 MHz in ROM init, lacks 652.8 MHz UV step | Adds 652.8 MHz Corner-1 undervolted OPP up to 1497.6 MHz peak, `HZ=250`, `-O2` | Lower idle power draw and faster app launch response |
| CPU scheduler (HMP) | Power-aware task placement delays wakeups (`enable_power_aware=1`) | Latency-first placement (`enable_power_aware=0`), `SCHED_HRTICK=y` | Reduced UI jitter when switching apps |
| Adreno 308 GPU | Capped at 598 MHz on `speed_bin 0` chips, starts at lower power level 3 | 650 MHz OPP enabled on all bins, starts at level 2 (`484.8 MHz`), `adreno_idler` off by default | Smoother transitions and scrolling |
| Memory and ZRAM | `ZSWAP`, `FRONTSWAP`, and `VNSWAP` intercept pages ahead of `ZRAM` | Legacy swap layers removed, 4-stream `lz4` ZRAM with `dst_len` fix | Zero failed ZRAM writes and faster multitasking in 2 GB RAM |
| Wall charging (`TA`) | Falls back to 1000 / 1200 mA limits (`~3.1W to 5W`) | Restores `1550 mA` input and `1700 mA` charge limits (screen-on full speed, thermal cutoffs active) | Faster wall charging while keeping stock 4350 mV and thermal cutoffs |
| Light / proximity sensor | `STK3328` averages 8 slow samples (`FIR=8`) and spams I2C gain writes | `STK_FIR_LEN=1`, I2C gain guard, clean initial far state | Faster auto-brightness and call wakeups |
| Networking | `bic` congestion control and client-only TCP Fast Open | Backported Google `TCP BBR` + `fq` pacing + client/server `TFO` | Lower latency and steadiest throughput on Wi-Fi and LTE |
| Storage scheduler | `cfq` default queue with debug logging overhead | `deadline` default (`read_expire=100ms`), `iostats`/`add_random` overhead trimmed | Quicker app reads and cold launches on eMMC |
| Kernel boot speed | Gzip compressed kernel | `LZ4` v1.8 kernel decompression + `JUMP_LABEL` + `FIXMAP` fix | Sub-2-second kernel decompression stage |
| Root compatibility | Standard image replacement | Lossless `zImage-dtb` swap keeping existing `ramdisk.cpio` intact | Works with no root, any Magisk version, or KernelSU |

## Features

<div align="center">

<p align="center">
  <a href="#cpu-and-task-scheduling"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-kernel.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-kernel.svg"><img src="art/badges/dark/pill-kernel.svg" alt="Linux 3.18.140" height="44"></picture></a>
  <a href="#cpu-and-task-scheduling"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-cpu.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-cpu.svg"><img src="art/badges/dark/pill-cpu.svg" alt="652.8MHz UV + 1.5GHz" height="44"></picture></a>
  <a href="#cpu-and-task-scheduling"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-hmp.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-hmp.svg"><img src="art/badges/dark/pill-hmp.svg" alt="Latency-First HMP" height="44"></picture></a>
  <a href="#adreno-308-gpu"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-gpu.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-gpu.svg"><img src="art/badges/dark/pill-gpu.svg" alt="650MHz Adreno 308" height="44"></picture></a>
</p>

<p align="center">
  <a href="#memory-and-zram"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-zram.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-zram.svg"><img src="art/badges/dark/pill-zram.svg" alt="4-Stream LZ4 ZRAM" height="44"></picture></a>
  <a href="#power-charging-and-sensors"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-charging.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-charging.svg"><img src="art/badges/dark/pill-charging.svg" alt="1550 / 1700mA TA" height="44"></picture></a>
  <a href="#power-charging-and-sensors"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-sensor.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-sensor.svg"><img src="art/badges/dark/pill-sensor.svg" alt="STK3328 FIR=1 Fix" height="44"></picture></a>
  <a href="#networking-and-storage"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-network.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-network.svg"><img src="art/badges/dark/pill-network.svg" alt="TCP BBR + FQ + TFO" height="44"></picture></a>
</p>

<p align="center">
  <a href="#networking-and-storage"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-scheduler.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-scheduler.svg"><img src="art/badges/dark/pill-scheduler.svg" alt="Deadline eMMC I/O" height="44"></picture></a>
  <a href="#cpu-and-task-scheduling"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-boot.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-boot.svg"><img src="art/badges/dark/pill-boot.svg" alt="LZ4 + FIXMAP Boot" height="44"></picture></a>
  <a href="#security-and-cleanliness"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-security.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-security.svg"><img src="art/badges/dark/pill-security.svg" alt="KNOX / FIVE Stripped" height="44"></picture></a>
  <a href="#installation"><picture><source media="(prefers-color-scheme: dark)" srcset="art/badges/dark/pill-magisk.svg"><source media="(prefers-color-scheme: light)" srcset="art/badges/light/pill-magisk.svg"><img src="art/badges/dark/pill-magisk.svg" alt="Root Agnostic" height="44"></picture></a>
</p>

</div>

### CPU and task scheduling

- Linux 3.18.140 upstream kernel patches applied on top of 3.18.120 (`drivers`, `mm`, `net`, `fs`, `security`).
- Added 652.8 MHz Corner-1 undervolted OPP alongside the 1497.6 MHz top step across `r00` through `r06` device trees.
- Tuned `interactive` governor defaults (`target_load=70`, `go_hispeed_load=75`, `min_sample_time=60ms`, `io_is_busy=1`, `align_windows=1`, `fast_ramp_down=0`) and `input_booster` touch tables (`1248 MHz` to `1401 MHz`).
- Enabled `CONFIG_HZ=250`, `SCHED_HRTICK=y`, `CONFIG_JUMP_LABEL=y` (with `L_PTE_DIRTY | L_PTE_SHARED` added to `FIXMAP_PAGE_NORMAL` in `arch/arm/include/asm/fixmap.h` so `DEBUG_RODATA` works cleanly), and `-mtune=cortex-a53` with targeted `-O2` optimization.
- Configured latency-first HMP scheduling (`sched_enable_power_aware=0`, `sched_latency=8ms`, `sched_min_granularity=1.5ms`, `sched_wakeup_granularity=1.5ms`) and disabled `WQ_POWER_EFFICIENT_DEFAULT` to keep short binder/UI tasks on local L1 caches.

### Adreno 308 GPU

- Enabled the 650 MHz (`0x26be3680`) high OPP and bus level 8 across all MSM8917 silicon bins in `drivers/clk/msm/clock-gcc-8952.c` and device trees (`r00` to `r06`).
- Raised `qcom,initial-pwrlevel` from `3` to `2` (`484.8 MHz`) and lowered `governor_msm_adreno_tz.c` burst ceiling from `50000` to `33000` for quicker frame-time recovery.
- Included `adreno_idler` in kernel sysfs with `adreno_idler_active=N` by default so UI animations never stutter; power users can enable it anytime via sysfs.

### Memory and ZRAM

- Removed `CONFIG_ZSWAP`, `CONFIG_FRONTSWAP`, and `CONFIG_VNSWAP` so swap goes directly to 4-stream `/dev/block/zram0` compressed with `lz4` (`CONFIG_ZRAM_LZ4_COMPRESS=y`).
- Fixed `*dst_len = 2 * PAGE_SIZE` initialization in `drivers/block/zram/zcomp_lz4.c` for Linux 3.18.140 `lz4_compress` compatibility (`failed_writes = 0`).
- Adjusted default VM writeback and swap parameters (`vm_swappiness=50` with `0..200` range enabled, `dirty_ratio=15`, `dirty_background_ratio=5`, `dirty_writeback_interval=1500` cs, `stat_interval=10` s).

### Power, charging, and sensors

- Restored TA wall-adapter (`0x3`) current limits in `drivers/battery_v2/` and device trees to `1550 mA` input / `1700 mA` fast charging (`current_group_12`), raised screen-on SIOP to `1550 / 1700 mA` (throttling only on thermal limits), added a 100 ms `s2mu005` IVR debounce to avoid transient AICL latches, and mapped cable `0x0` cleanly to `500 / 500 mA`.
- Fixed Samsung's off-by-one `sec_bat_parse_dt()` loop and added `SEC_BATTERY_CABLE_MAX` bounds guards while leaving stock `4350 mV` float voltage, MIVR, AICL, and thermal cutoffs unchanged.
- Fixed `drivers/sensors/stk3328.c` ambient light and proximity driver: lowered `STK_FIR_LEN` from `8` to `1`, cleared FIR buffer on disable, prevented redundant gain I2C writes (`gain != 4` / `64`), and ensured clean initial `far` reporting.

### Networking and storage

- Backported Google `TCP BBR` (`tcp_bbr.c`, `tcp_rate.c`, `win_minmax.c`) and `sch_fq` pacing as kernel defaults, alongside `cubic`, `westwood`, and `htcp`.
- Enabled both client and server TCP Fast Open by default (`TFO_CLIENT_ENABLE | TFO_SERVER_ENABLE`).
- Switched default block I/O scheduler to `deadline` (`read_expire=100ms`, `write_expire=1500ms`, `writes_starved=4`, `front_merges=0`) and silenced redundant S2MU005, charger, and per-touch `set_freq_limit` log spam.

### Security and cleanliness

- Stripped Samsung KNOX/FIVE/DEFEX/ICD kernel drivers and heavyweight debug options (`DEBUG_INFO`, `DEBUG_PREEMPT`, `SEC_DEBUG_TSP_LOG`, `FB_MSM_MDSS_XLOG_DEBUG`) while keeping SELinux Enforcing, `STRICT_DEVMEM=y`, Binder, Ashmem, Netfilter UID filtering, and `IKCONFIG_PROC=y` active.
- Monolithic build with zero external `.ko` modules.

### User-tunable controls

- `adreno_idler` is built in and exposed in sysfs (`adreno_idler_active=N` by default for smooth transitions; switch to `Y` for tighter idle battery saving).
- Extended `vm.swappiness` range (`0` to `200`, default `50`) lets you tune 4-stream `lz4` ZRAM paging for 2 GB RAM multitasking.
- Built-in TCP congestion options include `bbr` (default with `fq` pacing), `cubic`, `westwood`, and `htcp`.
- Block I/O schedulers include `deadline` (default, `read_expire=100ms`) and `cfq` for eMMC queue tuning.
- Live kernel config stays readable at `/proc/config.gz` (`CONFIG_IKCONFIG_PROC=y`).

## Target platform and compatibility

| Component | Specification |
| :--- | :--- |
| Device | Samsung Galaxy J4+ (`j4primelte`, `SM-J415F`, `SM-J415FN`, `SM-J415G`, `SM-J415GN`, `SM-J415N`) |
| SoC and ISA | Qualcomm Snapdragon 425 (`MSM8917`), ARMv7-A 32-bit, `-mtune=cortex-a53` |
| Board device trees | `msm8917-sec-j4primelte-sea-open-r00..r06` (verified on `Rev06`) |
| Target ROM | LineageOS 19.1 (Android 12.1) |
| Root compatibility | Universal: no root required, works with any Magisk version or KernelSU |
| Release string | `3.18.140-PrimeLTE-Extreme` |

## Installation

PrimeLTE Extreme Kernel does not include or modify Magisk. `anykernel3/anykernel.sh` dumps the device's current `boot` partition, unpacks only the header and `ramdisk.cpio` untouched (`magiskboot unpack -n -h`), inserts the compiled `zImage-dtb`, recalculates Android v0 header sizes and SHA-1 digest, and flashes cleanly back without recompressing the ARM32 kernel.

1. Download `PrimeLTE-Extreme-Kernel-LOS19.1.zip` from [Releases](https://github.com/J4Plus-Development/PrimeLTE-Extreme-Kernel/releases) or GitHub Actions artifacts (`primelte-extreme-kernel`).
2. Reboot to TWRP Recovery on your Galaxy J4+.
3. Back up your current `Boot` partition (`Backup` -> `Boot`) if you do not already have one.
4. Select `Install`, choose `PrimeLTE-Extreme-Kernel-LOS19.1.zip`, and swipe to flash.
5. Reboot System. Existing root (if installed) stays intact with no extra flashing needed.

## Building from source

Compilation requires a case-sensitive Linux filesystem (`ext4`) and an ARM32 EABI GCC toolchain (built in CI with `arm-linux-gnueabi-` on Ubuntu 22.04):

```bash
git clone https://github.com/J4Plus-Development/PrimeLTE-Extreme-Kernel.git -b v2-dev
cd PrimeLTE-Extreme-Kernel
export CROSS_COMPILE=arm-linux-gnueabi-
./build.sh
```

`build.sh` compiles `j4primelte_defconfig` into `out/`, asserts at least `0x80000` bytes of RAM headroom between `_end` + appended DTB and `ramdisk_addr` (`0x82000000`), and packages `PrimeLTE-Extreme-Kernel-LOS19.1.zip`.

## Rollback

1. Boot into TWRP Recovery.
2. Tap `Install` -> `Install Image`.
3. Select your backup boot image and flash it to the `Boot` partition, then reboot.

## Credits and license

- Base MSM8917 LineageOS 19.1 kernel tree: [J415-dev/android_kernel_samsung_msm8917](https://github.com/J415-dev/android_kernel_samsung_msm8917)
- Flashing template: [osm0sis/AnyKernel3](https://github.com/osm0sis/AnyKernel3) and [topjohnwu/Magisk](https://github.com/topjohnwu/Magisk) (`magiskboot`)
- Maintained by [Tawhidul Islam (@FhDBro)](https://github.com/FhDBro) and [smartworldarafath](https://github.com/smartworldarafath)
- Licensed under the GNU General Public License v2.0 ([COPYING](COPYING))
