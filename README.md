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

**J4Plus Holistic Kernel** (`v1.1.1`) is an engineering-focused Linux `3.18.120` kernel tree for the Samsung Galaxy J4+ (`SM-J415F` / `j4primelte`) running **LineageOS 19.1 (Android 12.1)**. Built cleanly on top of `J415-dev/android_kernel_samsung_msm8917`, it resolves real hardware bottlenecks observed on LineageOS 19.1—restricted wall-adapter charging, competing `ZSWAP`/`VNSWAP` swap interception ahead of `ZRAM`, mid-scroll CPU frequency ping-pong, conservative GPU burst thresholds, eMMC queue overhead, and `AnyKernel3` double-compression—while keeping `ramdisk.cpio`, SELinux enforcing mode, and Magisk `30.7` intact.

> **Lossless Packaging Model:** Distributed with a custom lossless Android v0 repacker inside `anykernel3/anykernel.sh`. Rather than letting `magiskboot repack` re-compress an ARM32 `zImage-dtb`, it unpacks the existing Magisk `v30.7` `ramdisk.cpio` untouched (`magiskboot unpack -n -h`), swaps in the exact compiled `zImage-dtb`, updates header sizes and Android v0 SHA-1 digest, and flashes directly with zero re-compression.

---

## Target Platform and Compatibility

| Component | Specification |
| :--- | :--- |
| **Device** | Samsung Galaxy J4+ (`j4primelte`, `SM-J415F`, `SM-J415FN`, `SM-J415G`, `SM-J415GN`, `SM-J415N`) |
| **SoC / Architecture** | Qualcomm Snapdragon 425 (`MSM8917`, ARMv7-A 32-bit, `VMSPLIT_3G`, `-mtune=cortex-a53`) |
| **PMIC / Fuelgauge** | Samsung `S2MU005` Charger and Fuelgauge (`drivers/battery_v2/`) |
| **Board Device Trees** | `msm8917-sec-j4primelte-sea-open-r00..r06` (hardware-verified on `Rev06`) |
| **Target OS / Root** | LineageOS 19.1 (Android 12.1), Magisk `30.7` (Legacy SAR) |
| **Kernel Release String** | `3.18.120-LineageOS` (monolithic build, `0` external `.ko` modules) |

---

## Engineering Changes

### 1. Wall Charging and Power Delivery

The upstream `j4primelte` DTS files omitted an explicit `cable_number` entry for `SEC_BATTERY_CABLE_TA` (`0x3`), falling back to `1000 mA` / `1200 mA` defaults (`~3.1W–5W` observed charging).

- **TA Wall Adapter Limits (`0x3`):** Added `current_group_12` (`1550 mA` input limit, `1700 mA` fast charging current) and raised `default_input_current` / `default_charging_current` across `msm8917-sec-j4primelte-sea-open-r00..r06.dts`.
- **Screen-On SIOP Ceiling:** Raised safely to `1200 mA` input / `1300 mA` charge (`0x4b0` / `0x514`) to keep active-screen charging responsive without raising thermal cutoffs.
- **USB SDP & Bounds Safety:** Mapped cable `0x0` into `current_group_1` (`500 / 500 mA`), guarded `sec_bat_store_attrs()` so restricted/USB SDP cables stay capped at `default_usb_*`, prevented generic `1500` init writes from downgrading the `1550 / 1700 mA` TA profile, fixed Samsung's off-by-one `for (i = 0; i <= len; i++)` DT loop in `sec_bat_parse_dt()`, and added `SEC_BATTERY_CABLE_MAX` bounds checks in `sec_bat_show_attrs()`.
- **Hardware Safety Preserved:** `chg_float_voltage` (`4350 mV`), MIVR, AICL, OVP/OCP, thermal cutoffs, and swelling protections remain stock.

### 2. CPU, GPU, and UI Responsiveness

- **Boot-Safe Initcall Ordering & Static Locking:** Keeps `CONFIG_CPU_FREQ_DEFAULT_GOV_PERFORMANCE=y` during early `subsys_initcall` (`msm_cpufreq_register`) so `interactive` (`fs_initcall`) is never entered uninitialized (`CONFIG_SCHED_DEBUG=y` preserved for Android Power HAL / `init.qcom.post_boot.sh`). Static `DEFINE_SPINLOCK`/`DEFINE_MUTEX` initializers in `cpufreq_interactive.c` harden early governor transitions.
- **`interactive` & `input_booster` Tuning:** Tuned `cpufreq_interactive.c` defaults (`DEFAULT_TARGET_LOAD=70`, `DEFAULT_GO_HISPEED_LOAD=75`, `DEFAULT_MIN_SAMPLE_TIME=60ms`, `io_is_busy=1`, `align_windows=1`, `fast_ramp_down=0` to prevent mid-scroll frequency drop-offs) alongside balanced `input_booster` DTS tables (`KEY` `1248 MHz`, `TOUCH` `1401/1401/1248 MHz`, `MULTITOUCH` `1401/1248 MHz`) across `r00..r06`.
- **Adreno 308 GPU Bursting:** Reduced `CEILING` from `50000` (`50ms`) to `33000` (`33ms`) in `governor_msm_adreno_tz.c` so frame-time spikes trigger faster GPU ramp-up while idle remains `270 MHz`.
- **Pipeline Tuning & Safe Load Map:** Enabled `-mtune=cortex-a53` (`arch/arm/Makefile`), retained `-Os` globally so decompressed `Image` + DTB clears `ramdisk_addr` (`0x82000000`) by over `1.3 MiB`, and applied targeted `-O2` to hot subsystems (`kernel/sched`, `drivers/cpufreq`, `drivers/block/zram`, `block`). Fixed negative bounds checking (`configNr < 0`) in `drivers/usb/gadget/function/rndis.c`.

### 3. Memory Management and Direct ZRAM

Upstream LineageOS 19.1 enabled `CONFIG_ZRAM=y` without disabling Samsung's legacy `CONFIG_ZSWAP=y`, `CONFIG_FRONTSWAP=y`, and `CONFIG_VNSWAP=y`—causing `frontswap_store()` in `mm/page_io.c` to intercept swap pages ahead of `/dev/block/zram0` and halving `vm_swappiness` in `mm/vmscan.c`.

- **Direct Multi-Stream LZ4 ZRAM:** Disabled `FRONTSWAP`, `ZSWAP`, `VNSWAP`, `DIRECT_RECLAIM_FILE_PAGES_ONLY`, and `FIX_INACTIVE_RATIO`; updated `drivers/block/zram/zram_drv.c` to default to `lz4` compression (`CONFIG_ZRAM_LZ4_COMPRESS=y`) and `num_possible_cpus()` (`4`) compression streams on both initialization and reset.
- **`statlmkd` and Swappiness `0..200`:** Guarded `task_statlmkd()` in `fs/proc/task_mmu.c` cleanly (`#ifdef CONFIG_ZSWAP ... #elif defined(CONFIG_ZRAM)`) for Android LMKD reporting, and decoupled `CONFIG_INCREASE_MAXIMUM_SWAPPINESS` from `ZSWAP` (`depends on SWAP`) so userspace init scripts can tune `vm.swappiness` across `0..200`.

### 4. Storage I/O and Networking

- **eMMC Block Scheduler:** Set `deadline` as the default scheduler (`CONFIG_DEFAULT_DEADLINE=y`, `read_expire=HZ/10`, `write_expire=15*HZ/10`, `writes_starved=4`, `front_merges=0`) while keeping `cfq` and `CONFIG_CFQ_GROUP_IOSCHED=y` built-in for ROM cgroup/blkio rules.
- **TCP Congestion Control:** Switched default from `bic` to **`cubic`** (`CONFIG_DEFAULT_CUBIC=y`) with `westwood` and `htcp` built directly into the kernel (`=y`).

### 5. Cache Locality and Log Hygiene

- Disabled `CONFIG_WQ_POWER_EFFICIENT_DEFAULT` on symmetric 4x Cortex-A53 cores to preserve per-CPU L1 cache locality for short UI/binder workqueues.
- Silenced chatty per-touch `set_freq_limit` debug logging in `kernel/power/main.c` and periodic S2MU005 fuelgauge/charger register dumps (`fuelgauge,fg_log_enable = <0x0>`, `EN_TEST_READ 0`).
- Disabled unused debug overhead (`DEBUG_INFO`, `SYSRQ_SCHED_DEBUG`, `DEBUG_PREEMPT`, `CPU_FREQ_SWITCH_PROFILER`, `MSM_SMD_DEBUG`, `MSM_SMP2P_TEST`, `SEC_DEBUG_POWER_LOG`, `SEC_DEBUG_TSP_LOG`, `FB_MSM_MDSS_XLOG_DEBUG`, `USB_DEBUG_DETAILED_LOG`, `MMC_PERF_PROFILING`, `SDFAT_STATISTICS`) while keeping `SEC_DEBUG_SUMMARY`, `SCHED_DEBUG`, `IKCONFIG_PROC`, SELinux, Binder, Ashmem, Netfilter UID firewall, and Magisk hooks intact.

---

## Verification Summary

All kernel builds, RAM load maps, boot image invariants, and live runtime metrics have been verified directly on both host and real `SM-J415F` (`j4primelte` Rev06) hardware:

1. **RAM Load Map & VINTF Matrix Audit:**
   - Verified `phys_end = 0x81d4f9e0`, appended DTB (`1,424,486` bytes), total image end `0x81eab646`, leaving **`1,395,130` bytes** of clear headroom below `ramdisk_addr = 0x82000000`.
   - Verified all Android 12 base VINTF kernel configs (`CONFIG_IKCONFIG_PROC=y`, `CONFIG_ANDROID_BINDER_IPC=y`, `CONFIG_BPF=y`, `CONFIG_CGROUPS=y`, `CONFIG_SECURITY_SELINUX=y`, `CONFIG_ZRAM=y`).
2. **Flashed `/dev/block/by-name/boot` 7-Invariant Byte Check (`ALL_7_INVARIANTS=100%_VERIFIED`):**
   - Verified `ANDROID!` header, `page_size=2048`, `kernel_addr=0x80008000`, `ramdisk_addr=0x82000000`, byte-for-byte `zImage-dtb` match (`11,731,206` bytes), single-layer gzip decompression to `25,485,420`-byte `#7 SMP PREEMPT` `Image`, intact DTB (`0xd00dfeed`), untouched Magisk `30.7` `ramdisk.cpio` (`8607b0e470faf198879ca216d798655e3afadc273f4077e9df44b8e733b0c3ce`), and valid recalculated Android v0 SHA-1 digest.
3. **Live Device Boot & Runtime Verification (`SM-J415F` Rev06, `sys.boot_completed=1`):**
   - Observed `Linux localhost 3.18.120-LineageOS #7 SMP PREEMPT armv7l`, `interactive` (`hispeed_freq=1401000`, `fast_ramp_down=0`), `wq_power_efficient=N`, `zram0` (`lzo [lz4]`, `4` streams), `deadline` (`read_ahead_kb=128`, `front_merges=0`), `cubic`, `SET_FREQ_SPAM_COUNT=0`, and zero `Kernel panic` / `Unable to handle` / `BUG:` errors in `dmesg`.

---

## Building from Source

Compilation requires a **case-sensitive Linux filesystem** (`ext4`) and an ARM32 EABI toolchain (tested with `arm-linux-androideabi-4.9` on Ubuntu WSL2):

```bash
git clone https://github.com/smartworldarafath/J4Plus-Kernel-LOS19.1.git
cd J4Plus-Kernel-LOS19.1
export CROSS_COMPILE=/path/to/arm-linux-androideabi-4.9/bin/arm-linux-androideabi-
./build.sh
```

`build.sh` builds `j4primelte_defconfig` into `out/`, validates RAM headroom below `0x82000000`, copies `zImage-dtb` into `anykernel3/`, and packages `J4Plus-Holistic-Kernel-v1.1.1-NEXTLEVEL-LOS19.1.zip`.

---

## Installation

1. Download `J4Plus-Holistic-Kernel-v1.1.1-NEXTLEVEL-LOS19.1.zip` from the [Releases](https://github.com/smartworldarafath/J4Plus-Kernel-LOS19.1/releases) page.
2. Verify file integrity before flashing:
   ```text
   SHA-256: 3f6bba3113644e309f43d77db0ee9cd55a64fbe20e01e42a0f0fc817e54df7ae
   Size:    13,723,286 bytes
   ```
3. Boot into **TWRP Recovery** on your `SM-J415F`.
4. Back up your existing `Boot` partition (`Backup` -> `Boot`) if you have not already created one.
5. Select **Install** -> `J4Plus-Holistic-Kernel-v1.1.1-NEXTLEVEL-LOS19.1.zip` -> **Swipe to confirm Flash**.
6. Select **Reboot System** (no cache/Dalvik wipe needed; Magisk `30.7` remains intact without re-flashing).

> **Optional Magisk Module (`J4Plus-Fix-Manufacturer-Warning-v1.0.zip`):** Also attached in `v1.1.1` Releases (`3,581` bytes, SHA-256 `06da7d13d130da62e70c23d7369a491280c1bf0ace312d88f6c0e8423bd0654f`) to synchronize partition build fingerprints and bootloader/baseband expectation props at `post-fs-data` on LineageOS 19.1 if your ROM shows the "internal problem with your device" boot dialog. Flash via **Magisk App -> Modules -> Install from storage**.

---

## Rollback and Recovery

1. Reboot into **TWRP Recovery**.
2. Tap **Install** -> **Install Image**.
3. Select your backed-up boot image (e.g., `/sdcard/Custom Rom/boot_current_backup_30.7.img` or `/sdcard/Download/boot_30.7_backup.img`).
4. Select the **Boot** partition -> **Swipe to confirm Flash** -> Reboot.

---

## Credits and License

- Base MSM8917 LineageOS 19.1 kernel source: [J415-dev/android_kernel_samsung_msm8917](https://github.com/J415-dev/android_kernel_samsung_msm8917)
- Flashing framework: [osm0sis/AnyKernel3](https://github.com/osm0sis/AnyKernel3) and [Magisk](https://github.com/topjohnwu/Magisk) `v30.7` (`magiskboot`)
- Maintained by [smartworldarafath](https://github.com/smartworldarafath) under the **GNU General Public License v2.0** ([COPYING](COPYING)).
