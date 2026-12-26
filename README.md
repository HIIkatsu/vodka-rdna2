# VODKA-RDNA2 (`v0.9.2-rdna2.3`)

Optimized AMD RDNA 2 (`RX 6000` / `gfx1032`) fork of **VODKA v0.9.2** (`330ec3044bb28214297d22537148ecd81efd78fd`).
Built and measured on a **Ryzen 5 5600 · Radeon RX 6600 8 GB · 32 GB DDR4 · Windows 11 · Adrenalin 26.12.1 (ReBAR OFF) · 1920x1080**.

> **Just replace the executables and click Play — no `.cmd` or `.ps1` wrapper scripts required.**  
> All 7 verified RDNA 2 defaults are baked directly into `vodka-launcher.exe`, and automatic update overwrites are disabled so your custom build stays intact.

[Русская версия → README.ru.md](README.ru.md) · [Release Notes → RELEASE_NOTES.md](RELEASE_NOTES.md) · [Upstream README → README.upstream.md](README.upstream.md)

---

## Real-World Results (RX 6600 8 GB, 1920x1080)

### 1. Memory Leak & Night-Drop Progression

| Build / Session | Duration | Native FPS (avg / min) | Hitches/min | `card_mb` (max / end) | `at_budget` | `AliasPool` |
|---|---|---:|---:|---:|---:|---:|
| **Stock VODKA v0.9.2** (`S3`) | 71.5 min | `23.4 → 11.2` *(5–12 night VC)* | `322.0` | `8105` | **`91.5%`** | `1514 MB` |
| **Stock v0.9.2** (`S4`) | 22.7 min | `23.6 / 14.5` | `43.9` | `7572 / 7369` | `58.6%` | `1514 MB` |
| **Round 1** (`266cd41`) | 37.3 min | `21.8 / 12.2` | `149.7` | — | — | — |
| **Round 2** (`157e7b3`) | 12.7 min | `19.1 / 10.3` | — | *(rt_unleased 242 → 115 MB)* | — | — |
| **Phase 2** (`S7`, `rt_local_shadows=low`) | 32.1 min | **`26.0 / 15.8`** *(24.6–26.3 night VC)* | `9.1` | `7126 / 6742` | `9.5%` | — |
| **Long Night Session** (`S8`, full textures + med) | 34.4 min | **`26.0 / 18.8`** *(p50 25.7, 51 FG)* | **`3.4`** (`-98.9%`) | `7208 / 7013` | — | `1525 MB` |
| **Baked Launcher `S9`** (`Ultra Quality`, `LARP_ALIAS_TILED=1`) | 6.1 min | **`25.1 / 20.5`** *(0 hitches 3–6m)* | **`2.5`** | **`6466 / 6167`** | **`0.0%`** | **`581 MB (-944 MB)`** |

### 2. Morning & Daylight A/B Matrix (v0.9.2-rdna2.2, `>2000 draws/frame`)

| Run | Setup | Native FPS | Frame ms | `gpu_w` (fence) | Draws | Hitch/m | `card_mb` avg/max | `over_target` | `Geometry` | Visual Verdict |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| **R1** | `FSR 4.1.2` + `XeSS FG 2x` (baked defaults) | **25.92** | `38.80` | `0.79` | `5357` | `1.4` | `5719 / 6060` | **`0.0%`** | `467 / 580` | Clean anchor |
| **R2** | `FSR 3.1.6` + `VSB` + `PRELUDE` | `25.83` | `38.87` | `1.58` | `5157` | `1.5` | `6077 / 6139` | `0.5%` | `583 / 624` | Mushier foliage, shimmer — **keep 4.1.2** |
| **R3 cold** | `4.1.2` + `KGO=all` + `next` (first compile) | `23.82` | `42.29` | `1.33` | `5903` | `4.2` | `6230 / 6452` | `13.9%` | `629 / 814` | **Tree-crown 90° outlines fixed** |
| **R3 warm** | 52 min night VC (`KGO=all` + `lod=0.75`) | `22.22` | `45.80` | `7.54` | `5317` | `10.9` | `6425 / 6787` | `75.6%` | `777 / 916` | Zero leaks; `pipelines=22.7k`, `ram=8 GB` |
| **A** | `no-prelude`, `lod_scale=0.75`, `soft`, `RCAS 0.3` | `23.72` | `42.40` | `3.52` | `7089` | `5.0` | `6363 / 6667` | `31.2%` | `691 / 750` | `lod=0.75` too heavy |
| **B** | **Default `lod_scale`**, `soft`, `RCAS 0.3`, `XeSS FG` | **25.06** | **`40.11`** | **`0.70`** | **`5601`** | `4.7` | **`6116 / 6199`** | **`1.3%`** | **`598 / 652`** | **Best balance (`+1.34 FPS`, `-21% draws`)** |
| **C** | `FG = fsr` (`3.1.6`) instead of `xess` | `24.59` | `40.80` | `3.76` | `4785` | **`19.7`** | `5987 / 6216` | `0.4%` | `489 / 586` | 4× hitches, jagged pacing — **keep XeSS FG** |

---

## What Changed in `v0.9.2-rdna2.3` (Since `v0.9.2-rdna2.1`)

### Verified Live & Baked Into `vodka-launcher.exe` (`RDNA2_DEFAULTS`)
All 7 flags apply automatically on RDNA 2 (`Kind::Play && amd_arch == "rdna2"`) and still respect explicit user env overrides:

- `LARP_ALIAS_TILED=1` — cuts `AliasPool` from `1525 MB` to **`581 MB (-944 MB)`** on AMD.
- `LARP_PRESENT_MAX_INFLIGHT=2` — prevents unbounded XeSS FG queue growth.
- `LARP_RT_SCOPED_BARRIERS=1` — narrows RT UAV barriers without shader recompilation.
- `LARP_COPY_SLAB_BUDGET=1` — gates copy slab growth on live card VRAM budget.
- `LARP_RESIDENCY_IDLE_LOW=1` — lowers residency priority on idle heaps.
- `LARP_ARENA_KEEP=512` — caps retained arena slack.
- `LARP_KILLS_GO_ON=rdna2-exclusions` — **new safe RDNA 2 mode** (`emit/mod.rs`) that fixes the 90° stair-stepped tree-crown outlines (`larp #3027`) **while excluding the 5 known `RDNA_DISCARD_PROGRAMS` hang hashes** (unlike upstream `rdna-exclusions`, which is a silent no-op on RDNA 2!).

### Other Improvements in `v0.9.2-rdna2.3`
- **First-person FOV slider up to `140°`** (previously capped at `120°`, dynamically exposed in launcher `Settings → Game → Camera`). *(Verified in `56f1f9c`.)*
- **`LARP_FSR_VERSION` override hook** (`ffx.rs` + `fsr.rs`, verified live with `runs="3.1.6"`). Default stays **`FSR 4.1.2`** (INT8 ML), which won both quality and FPS vs `3.1.6`.
- **Newly ported fixes from community forks** *(unit-tested & compiled clean; queued for live evening verification)*:
  - **`LARP_D16_BIAS`** (`pipeline/host.rs`, from `vodka-rdna` `c4ef4b58` / Beer): scales `DepthBias ×256` for `D16_S8` shadows hosted as `D24_UNORM_S8_UINT` to eliminate shadow-ring/stripe self-shadowing in dark areas (opt-out `=0`).
  - **`LARP_XELL_SLEEP` default-off** (`xefg.rs`, from `neon-agi/tequila` `6fd0212d`): skips `xellSleep` by default (keeping `xellSetSleepMode` + all 6 markers) to avoid 120–132 ms AMD `libxell.dll` stutter collapses under `XeSS FG 2x` + `cap=40` (opt-in `=1`).
  - **`LARP_RESIDENCY_TITLE_HEAP`** (`host.rs` + `residency.rs`, from `vodka-continued` `d4c75bad` / Darner PR #1180): pins the `174 MB` `FedHeap` at `HIGH` priority so WDDM never evicts it to RAM when an 8 GB card fills up (opt-out `=0`).

### Launcher Update Lock
- Built-in auto-updates remain **disabled** (`UPDATES = false`, `update_mode: "manual"`) so upstream releases cannot overwrite this custom RDNA 2 build.

---

## Install (No `.cmd` Needed)

1. Back up your existing `vodka.exe` and `vodka-launcher.exe`.
2. Extract **`vodka.exe`** and **`vodka-launcher.exe`** from the release ZIP into your VODKA folder, overwriting both.
3. Optional recommended `settings.ini` values: [`scripts/rdna2/settings.ini.recommended`](scripts/rdna2/settings.ini.recommended) (`FSR 4.1.2 Ultra Quality`, `RCAS 0.3`, `texture_sharpness = soft`, `XeSS FG 2x`, default `lod_scale`, `rt_local_shadows = low`, `directional_shadow_quality = medium`, `shadow_soft_shadows = medium`, `heat_haze = off`, `reflex = off`).
4. Launch normally via **`vodka-launcher.exe`** (or your desktop shortcut) and click **Play**.
   - *First launch with `rdna2-exclusions` rebuilds affected shaders once into its own warm manifest.*

### SHA-256 Checksums (`v0.9.2-rdna2.3`)
- `vodka.exe`: `C48B317576DD7D652931AAF5E5AE572A74B5490995D2924131569E76E52DD3B2` (`41,420,800` B)
- `vodka-launcher.exe`: `5B04D1D64EA239789CBDBD228CF878B3ECB9DFDBEC0598292EB3FC1F33009316` (`21,753,344` B)

*(Verify you do NOT run stock upstream auto-updaters over this build. No game files, saves, caches, mods, or proprietary SDK DLLs are included in this repo or release ZIP.)*

---

## Roadmap (Next Waves from Community Forks)
- **Wave A — Shader-guard A/B on RX 6600:** `LARP_AMD_FAST_FP=1` (or `LARP_HOST_FLOAT=0x19` NaN/Inf-safe port from `vodka-rdna`), `LARP_PLAIN_INTS=0`, `LARP_BVH_FENCES=0`, `LARP_COHERENT_VIEWS=0`, `LARP_RT_FAST_TRACE=all`, `VODKA_SCOPED_BARRIERS=1`.
- **Wave B — Dark/shadow noise & RDNA 2 shaders:** `vodka-continued` `e4df26cc`/`fce3f097` (RT lamp-shadow dark tiles & fine grid), `WiWa-RDNA` `52b31a12` (scalarized GI compute HLSL + 4 KiB direct-feed stripes) & `532a4b8e` (demote retired alias heaps), `vodka-rdna` `PR #1` (`LARP_RDNA_OPT`/`LARP_SMH_OPT`), `LARP_LOOP_TAILS`, `LARP_DEFER_FSR`, `LARP_RT_SPAN_CACHE`, `LARP_SMART_TRIM`/`LARP_VIEW_RESIDENCY`.
- **Wave C — CPU & 6-core streaming (Ryzen 5 5600):** `Coroq` `96272a95` (FIFO urgent DirectStorage ordering on ≤6 cores), `clancy-larp` `032c9cd1` (event-driven queue wake), `recompdev/tequila` `a58164b5` (headroom-scaled texture upgrades) & `f8be5fa3` (`LARP_EXPOSURE_UAV_BARRIER`).

## Build from Source
```powershell
$env:VODKA_BUILD_ID = "v0.9.2-rdna2.3"
$env:CARGO_PROFILE_RELEASE_LTO = "thin"
$env:RUSTFLAGS = "-C target-cpu=x86-64-v3"
cargo build --release --locked -p larp --target x86_64-pc-windows-msvc
cargo build --release --locked --manifest-path launcher/src-tauri/Cargo.toml --target x86_64-pc-windows-msvc
```
Output: `target\x86_64-pc-windows-msvc\release\vodka.exe` and `launcher\src-tauri\target\x86_64-pc-windows-msvc\release\larp-launcher.exe` (rename to `vodka-launcher.exe`).
