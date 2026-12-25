<div align="center">

# VODKA-RDNA2 (`v0.9.2-rdna2.1`)

**VRAM/RAM leak fixes, tighter ray-tracing slab pooling, and RDNA 2 / 8 GB stability tuning on top of VODKA v0.9.2 (`330ec304`).**

[English](README.md) | [Русский](README.ru.md) | [Release Notes](RELEASE_NOTES.md)

![Base](https://img.shields.io/badge/base-VODKA%20v0.9.2%20(330ec304)-2563eb)
![Target](https://img.shields.io/badge/GPU-AMD%20RDNA%202%20%2F%20RX%206600%208%20GB-ed1c24)
![Platform](https://img.shields.io/badge/OS-Windows%2011%20x64-0078d4)
![Rust](https://img.shields.io/badge/rustc-1.98.1%20(LTO%20thin)-dea584)
![License](https://img.shields.io/badge/license-GPL--3.0-16a34a)

</div>

> **Modified fork notice (GPLv3):** This repository contains a modified fork of VODKA v0.9.2 (`330ec3044bb28214297d22537148ecd81efd78fd`). No game assets, saves, shader/dstorage caches, third-party mods, or proprietary SDK DLLs (`xess/`, `fsr/`, `D3D12/`) are distributed here.

---

## Measured Results (RX 6600 8 GB, Real Gameplay Sessions)

All numbers below come from live `launcher.log` telemetry on the same PC (Ryzen 5 5600, RX 6600 8 GB, ReBAR OFF / `BAR0 = 256 MiB`, 1080p FSR Quality, XeSS FG 2x, Real Brands VI `mods/` 1.04 GiB):

- **Night Vice City native FPS:** `5-12` -> **`24.6-26.3 FPS`** (**`49-53 FPS` with XeSS FG 2x**)
- **Hitches:** `23,050` -> **`292`** (**`322/min` -> `9.1/min`**, **-93.9%/min vs R1**, **-79.3% vs S4**)
- **Time at/over VRAM budget:** `91.5%` -> **`9.5%`** (**-83.8% vs S4**)
- **Peak `card_mb`:** `8,105 MB` -> **`7,126 MB`** (**-979 MB vs S3**, **-646 MB vs R1**)
- **`RayTracing` pool end:** `859 MB` -> **`419 MB`** (**-51% vs S3**); **`Textures` max:** `1,173 MB` -> **`933 MB`** (**-240 MB**)
- **`rt_unleased` peak:** `242 MB (74.2%)` -> **`115 MB (38.8%)`** (R2 S6; `121 MB` in S7)
- **`compact_unread%`:** `47.8%` -> **`21.3%`** (**-55.4%**); **`unread_zero_or_bad`:** `1,133` -> **`89`** (**-92.1%**)
- **Stability:** zero `ERROR`, zero `freeze`, zero `refused`/`window_refused`, zero visual artifacts.

### Session Comparison

| Metric | Stock S3 (71.5m) | Stock S4 (22.7m) | R1 S5 (37.3m) | R2 S6 (12.7m) | Phase 2 S7 (32.1m) | Delta vs S4 / R1 |
|---|---:|---:|---:|---:|---:|---:|
| Avg FPS / Min FPS | 23.4 -> 11.2 -> 12.8 | 23.6 / 14.5 | 21.8 / 12.2 | 19.1 / 10.3 | **26.0 / 15.8** | **+10.2% / +19.3%** |
| Controlled `6k-7.5k` draws FPS | 23.4 -> 11.2 | 21.8 (n=57) | 18.7 (n=109) | 18.4 (n=54) | **23.9 (n=88)** | **+9.6% / +27.8%** |
| `gpu_ms` / `prep_ms` (fps line) | 1.8 -> 27.0 / - | 4.2 / 2.6 | 5.1 / 3.2 | 3.4 / 3.9 | **2.8 / 3.1** | gpu **-33% / -45%** |
| Hitches (`n` / per min) | 23,050 (322.5/m) | 999 (43.9/m) | 5,588 (149.7/m) | 3,287 (258.4/m) | **292 (9.1/m)** | **-79.3% / -93.9%/m** |
| Hitch `present_ms` / `gpu_wait_ms` | 51.2 / 18.9 | 28.6 / 10.3 | 43.5 / 13.5 | 56.1 / 4.3 | **28.0 / 6.6** | pres **-35.6%** vs R1 |
| `present >= 50% dt` share | 83.7% | 38.9% | 79.2% | 81.0% | **33.6%** | **-57.6%** vs R1 |
| `card_mb` med / max / end | - / 8,105 / 7,613 | 7,101 / 7,572 / 7,369 | 6,935 / 7,772 / 7,569 | 7,159 / 7,717 / 7,156 | **6,678 / 7,126 / 6,742** | max **-446 / -646 MB** |
| `at_budget%` | 91.5% | 58.6% | 42.9% | 78.4% | **9.5%** | **-83.8% / -77.9%** |
| `AliasPool` (MB) | 1,514 -> 1,351 | 1,514 | 1,514 | 1,514 | **1,433** | -81 MB (see below) |
| `RayTracing` max / end (MB) | 1,052 / 859 | 718 / 628 | 906 / 815 | 835 / 463 | **804 / 419** | end **-33% / -49%** |
| `Textures` max (MB) | 1,173 | 1,149 | 1,172 | 1,141 | **933** | **-216 / -239 MB** |
| `rt_unleased` max / end (MB) | 237 / - | 136 / 50 (47.2%) | 242 / 57 (74.2%) | **115 / 50 (38.8%)** | 121 / 88 (53.8%) | **-50%** max vs R1 |
| `rt_pos_unused` max / end (MB) | 69 / - | 62 / 49 | **37 / 14** | 73 / 11 | 43 / 19 | **-31%** vs S4 |
| `compact_unread%` | 47.4% | 47.7% | 47.8% | 29.0% | **21.3%** | **-55.4%** |
| `unread_zero_or_bad` | n/a | n/a | 1,133 | 657 | **89** | **-92.1%** vs R1 |

```mermaid
xychart-beta
    title "Hitches per Minute (Lower is Better)"
    x-axis ["Stock S3", "Stock S4", "R1 S5", "R2 S6", "Phase 2 S7"]
    y-axis "Hitches / min" 0 --> 350
    bar [322.5, 43.9, 149.7, 258.4, 9.1]
```

```mermaid
xychart-beta
    title "Peak card_mb vs Time At/Over VRAM Budget"
    x-axis ["Stock S3", "Stock S4", "R1 S5", "R2 S6", "Phase 2 S7"]
    y-axis "Peak card_mb (MB)" 6500 --> 8200
    bar [8105, 7572, 7772, 7717, 7126]
```

> **Note on S7 conditions:** R1 S5 and R2 S6 were pure binary A/B tests with `settings.ini` untouched (`rt_local_shadows=medium`, `grass_lod=1`, `tex_lod_scale_*` inflated). S7 applied the recommended `settings.ini` + `streamBudget=2560` + `keptMipsMb=128` on top of R2 (`154306e`).

---

## What Was Not Even Enabled Yet

In Phase 2 S7, PowerShell 5.1 `Start-Process` prevented three optional tuning env vars from reaching `vodka.exe`:

- **`LARP_ALIAS_TILED=1`** did **not** apply (`launcher.log` showed `LARP_ALIAS_OVERLAP_LIMIT on=true` and `AliasPool = 1,433 MB` while the title's actual pages were only **`273 MB`** across 644 members). Properly enabling tiled aliasing on RX 6600 can drop `AliasPool` from `1,433 MB` toward `~350-550 MB`, putting peak `card_mb` below `target_mb` (`6,342 MB`).
- **`LARP_COPY_SLAB_BUDGET=1`** logged `on=false`.
- **`LARP_RESIDENCY_IDLE_LOW=1`** logged `idle_lowered=0 idle_raised=0`.

`launch-vodka-phase2.ps1` fixes env propagation by launching `vodka-launcher.exe` via `System.Diagnostics.ProcessStartInfo` with `UseShellExecute = $false`.

---

## Root Causes & Code Fixes

| Commit | Files | Root Cause | Fix |
|---|---|---|---|
| `5279db0` | `crates/larp-gpu/src/rt.rs`, `regions.rs`, `wcheap.rs` | `SLOTS` / `OFF_SLOTS` never pruned released `regions::owned` staging slot VAs, leaking `Arc<PostBuild>`. | Return released `(start, end)` from `regions::untake` and prune matching ranges in `rt::slots_released()` outside the lock. |
| `5279db0` | `crates/larp-gpu/src/rt.rs`, `heaps.rs` | Tight 2 MiB regular RT slabs shared 4 MiB `CardTilesFixed` heaps with 64 KiB block tiles and 1 MiB position chunks; `POOL_CHUNK` (1 MiB) pinned excess slack. | Isolate tight regular RT slabs from `CardTilesFixed`, shrink `POOL_CHUNK` to 256 KiB on tight VRAM (`rt_pos_unused` cut from 62/49 MB to 37/14 MB in R1). |
| `5279db0` | `crates/larp-gpu/src/rt.rs`, `cardmem.rs` | `rt::memory()` reported only prebuilt compaction counters (`0/0` on RDNA 2) and hid why ~47.8% of title compactions fell back to full-size clones. | Export `title_compacted_from`/`to` and split `compact_unread` into `unread_pending`, `unread_writers`, `unread_no_slot`, `unread_zero_or_bad`. Pool `<=64 KiB` `QueryStaging` buffers (max 4 / 256 KiB). |
| `5279db0` | `crates/larp-gpu/src/memory.rs`, `host.rs` | Raw-address RT shader directory pinned up to 1,023 `Arc<Shadow>` copies with no idle sweep and skipped bumping `self.handed` on `give_back()`. | Bump `self.handed`, defer `host::retire` past `MEMORY` lock, add 1 Hz `memory::sweep()` (120 frames under pressure, 300 calm). Fix `SMALL_LISTS` `completed_leases` retaining finished `held: Vec<Arc<Shadow>>`. |
| `5279db0` | `crates/larp-gpu/src/pager.rs`, `staging.rs`, `pieces.rs`, `texture.rs` | Static one-shot category scaling, 4x16 MiB idle staging arenas kept 5 s under pressure, un-trimmed 32 MiB `pieces` upload buffer, orphaned `THROUGH` alias staging buffers. | Add dynamic `pager::rescale_categories()` (64/128 MiB hysteresis), pressure-tight `staging::trim()` (1 arena / 1 s), `pieces::trim_upload()`, and `source` tracking in `texture::THROUGH`. |
| `5279db0` | `apps/larp/src/mips.rs`, `crates/larp-gpu/src/pipeline/make.rs` | `VIEW_IMAGES` pushed duplicate `Box<[u8]>` copies without dedup; `PIPELINE_NAMES` never pruned dead `Weak<str>` entries. | Deduplicate `VIEW_IMAGES` by exact bytes with stable heap addresses (no UAF-risky removal); prune dead `Weak` entries in `PIPELINE_NAMES` at amortized 2x threshold. |
| `154306e` | `crates/larp-gpu/src/rt.rs`, `heaps.rs`, `cardmem.rs` | 5 early `continue` paths skipped `access.release(job.dest)`; 2 MiB tight slabs pinned 242 MB unleased (74.2% empty) in R1; needed exact writer-block classification. | Release writer claims on all 5 paths; shrink tight regular RT slabs to **1 MiB** (`own` > 512 KiB), slashing `rt_unleased` 242 -> 115 MB (38.8%); add `uw_same_list`, `uw_cross_list`, `uw_max_writers`, `slots_pruned`; gate dead `take_stale_tables` behind `#[cfg(test)]`. |
| *(launcher)* | `launcher/src-tauri/src/platform/mod.rs` | Stock Windows launcher auto-checked and offered updates that would overwrite the patched `vodka.exe`. | Set `UPDATES = false`, `update_mode = "manual"`, and reject `authorize_update()` on Windows for this custom build. |

---

## Quick Start

1. Keep your existing VODKA v0.9.2 install folder (do **not** delete `shader-replace/`, `D3D12/`, `fsr/`, `xess/`, or `SDL3.dll`).
2. Back up your original `vodka.exe` and `vodka-launcher.exe`, then replace them with the patched binaries from this release.
3. Copy `settings.ini.recommended` over `%APPDATA%\app.skuza.vodka\data\7952987A\settings.ini` (with the game closed). Key changes:
   - `rt_local_shadows = low` (title builds **33 instance lists** above Low vs **1** at Low; `settings.rs:1705-1709`, restart required)
   - Remove explicit `grass_lod = 1` (so `draw_scale = 50%` actually scales grass)
   - Reset `tex_lod_scale_global` / `tex_lod_scale_mat_*` and `world_height_shadow_quality` to defaults
   - `texture_sharpness = soft`
   - Remove no-op `desired_fps = 60` and `graphics_quality_preset = 1`
   - `reflex = off` (no-op on AMD; XeLL ignores it)
4. In `launcher-config.json` (or launcher UI), set:
   - `streamBudget`: `2560`
   - `keptMipsMb`: `128`
   - `console`: `"series-s"`
   - `rt`: `"hardware"`
5. Launch via `launch-vodka-phase2.cmd` (calls `launch-vodka-phase2.ps1` using `ProcessStartInfo` so tuning env vars propagate cleanly to `vodka.exe`). Verify `AliasPool` size in `%APPDATA%\app.skuza.vodka\logs\launcher.log`.
6. Auto-updates are disabled in the patched `vodka-launcher.exe` so nothing overwrites your patched `vodka.exe`.

> **System tip:** Enabling Resizable BAR / Smart Access Memory (SAM) in BIOS + Adrenalin and closing hardware-accelerated background apps (saving up to ~1.1 GiB VRAM) further reduces WDDM paging risk on 8 GB GPUs.

---

## Safety: Do NOT Blindly Flip These Flags on RDNA 2

Verified directly against `vodka-src` v0.9.2 comments:

| Env Var | Risk | Reason in Source |
|---|---|---|
| `LARP_RT_FULL_TLAS=0` | **HIGH (GPU hang)** | `vendor.rs:292-296`, `rt.rs:5161-5165` (#3699): TLAS refit on Radeon can hang even with a matching source. |
| `LARP_RT_MAX_BATCH=0` | **HIGH (GPU hang)** | `vendor.rs:311-314` (#4910): RDNA 2 hangs on long runs of independent RT builds (default batch cap `4`). |
| `LARP_RT_ORDER_POSITION_COPIES=0` | **HIGH (GPU hang/race)** | `vendor.rs:305-310`, `rt.rs:6628-6632` (#4910): RDNA 2 position-copy race/hang guard. |
| `LARP_RT_COMPACT_PREBUILT=1` | **HIGH (device loss)** | `vendor.rs:297-303` (#4149, #4322): device loss on RX 9000 & RTX 50; untested on RDNA 2. |
| `LARP_RT_STAGE_POST_BUILD=0` | **MED-HIGH (GPU hang)** | `vendor.rs:315-319`, `CHANGELOG.md:148`: RDNA 2 hangs still under investigation. |
| `LARP_AMD_FAST_FP=1` | **Corruption (NaN/Inf)** | `larp-shader/src/emit/mod.rs:320-334`: fast math spreads NaN/Inf through indirect lighting on Radeon. |
| `LARP_COHERENT_VIEWS=0` | **Corruption (WGP cache)** | `lower.rs:3242-3247` (#1119): dual-CU WGP L1 incoherence across compute barriers. |
| `LARP_BVH_FENCES=0` | **Corruption / hang** | `lower.rs:3249-3253,9428-9430`: drops device memory fence before atomics in spilled shaders. |
| `LARP_PLAIN_INTS=0` | **Crash (`amdxc64`)** | `lower.rs:3234-3240`: `amdxc64` crashes compiling RT resolve shaders. |

Also note: `LARP_STREAM_BUDGET` does **not** exist in v0.9.2. Use launcher `streamBudget` (CLI `--stream-budget`).

---

## Test Hardware & Methodology

- **CPU:** AMD Ryzen 5 5600 (6C/12T)
- **GPU:** AMD Radeon RX 6600 8 GB (`0x1002:0x73ff`, `rdna2`), Adrenalin `26.12.1` (`32.0.21045.35002`), ReBAR OFF (`BAR0 = 256 MiB`), HAGS ON (`HwSchMode = 2`)
- **RAM:** 32 GB DDR4 @ 3200 MT/s (3 mixed DIMMs: 8+8+16 GB)
- **OS:** Windows 11 Pro 26H1 (Build `28000.3782`)
- **Display & Settings:** 1920x1080, Xbox Series S profile, FSR Quality (`1280x720 -> 1920x1080`), XeSS FG 2x, `draw_scale = 50%`, `crowd/traffic = 40%`, `texture_detail = 1 level down`, `mods/` 1.04 GiB (Real Brands VI)
- **Logs:** Parsed directly from `%APPDATA%\app.skuza.vodka\logs\launcher.log`, `launcher.log.1`, and `vram-observed.json`. Controlled windows filter `draws = 6,000..7,500`. Note: `HITCH_PRESENT` wraps XeSS FG's proxy `swap_chain.Present()`, so native frame drops under VRAM spill surface primarily in `present_ms`.

---

## Build From Source

Prerequisites: Visual Studio Build Tools (MSVC 14.x), Windows 10/11 SDK (with `dxc.exe`), Rustup (`1.98.1` pinned by `rust-toolchain.toml`), Node.js + `pnpm` (for launcher only).

### Build `vodka.exe`
```powershell
$env:RUSTFLAGS = "-C target-cpu=x86-64-v3"
$env:CARGO_PROFILE_RELEASE_LTO = "thin"
$env:VODKA_BUILD_ID = "330ec3044bb2-rdna21-20261226000000"
cargo build --release --locked -p larp --bin vodka --target x86_64-pc-windows-msvc
```
Output: `target\x86_64-pc-windows-msvc\release\vodka.exe`

### Run Targeted Unit Tests
```powershell
cargo test --locked -p larp-gpu --lib -- rt:: heaps:: memory:: staging:: ownedslab:: cardmem::
cargo test --locked -p larp --bin vodka mips::row_tests
```

### Build `vodka-launcher.exe`
```powershell
cd launcher
pnpm.cmd install --frozen-lockfile
pnpm.cmd build
cargo build --release --locked --manifest-path src-tauri/Cargo.toml --target x86_64-pc-windows-msvc
```
Output: `launcher\src-tauri\target\x86_64-pc-windows-msvc\release\vodka-launcher.exe`

---

## License & Credits

Licensed under **GNU General Public License v3.0** ([LICENSE](LICENSE)).

- Base engine & launcher: VODKA v0.9.2 (`330ec3044bb28214297d22537148ecd81efd78fd`), upstream lineage from `larp` and community contributors listed in upstream credits/licenses.
- Modifications in this fork (`5279db0`, `154306e`, and launcher `update_mode = "manual"` patch) focus on memory/VRAM leak fixes, RDNA 2 8 GB retention controls, diagnostic counters, and disabling automatic update overwrites.
