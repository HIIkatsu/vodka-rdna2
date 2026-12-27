# VODKA-RDNA2 (`v0.9.2-rdna2.4`)

Optimized AMD RDNA 2 (`RX 6000` / `gfx1032`) fork of **VODKA v0.9.2** (`330ec3044bb28214297d22537148ecd81efd78fd`).  
Built and measured on a **Ryzen 5 5600 · Radeon RX 6600 8 GB · 32 GB DDR4 · Windows 11 · Adrenalin 26.12.1 (ReBAR OFF) · 1920x1080**.

> **Drop-in `vodka.exe` + `vodka-launcher.exe` — zero `.cmd` / `.ps1` wrapper scripts needed.**  
> All **10 verified RDNA 2 defaults** are baked directly into `vodka-launcher.exe`, both executables share the matching build stamp (`v0.9.2-rdna2.4-wave2`, clearing the 9-bit tile warning), and auto-update overwrites are disabled.

[Русская версия → README.ru.md](README.ru.md) · [Release Notes → RELEASE_NOTES.md](RELEASE_NOTES.md) · [Upstream README → README.upstream.md](README.upstream.md)

---

## Real-World Progression (RX 6600 8 GB, 1920x1080, `FSR 4.1.2 Ultra Quality` + `XeSS FG 2x`)

| Build / Session | Duration | Native FPS (`avg` / `p50` / `p01` / `min` / `max`) | Frame ms | Hitches/min | `card_mb` (`avg` / `max`) | `at_budget` | `AliasPool` |
|---|---:|---:|---:|---:|---:|---:|---:|
| **Stock VODKA v0.9.2** (`S3`) | 71.5 min | `23.4 → 11.2` *(5–12 night VC)* | `43–89` | `322.0` | `— / 8105` | **`91.5%`** | `1514 MB` |
| **Phase 2** (`S7`, `rt_local_shadows=low`) | 32.1 min | `26.0 / — / — / 15.8 / —` | — | `9.1` | `— / 7126` | `9.5%` | — |
| **Long Night** (`S8`, full tex + med) | 34.4 min | `26.0 / 25.7 / 20.4 / 18.8 / —` | — | `3.4` | `— / 7208` | — | `1525 MB` |
| **`S9`** (`LARP_ALIAS_TILED=1`) | 6.1 min | `25.1 / — / — / 20.5 / —` | — | `2.5` | `— / 6466` | **`0.00%`** | **`581 MB`** |
| **`v0.9.2-rdna2.3`** (day→eve→night) | 8.2 min | `24.39 / — / — / 20.3 / 29.9` | `41.18` | `3.7` | `6316 / 6653` | **`0.00%`** | **`581 MB`** |
| **Batch 1** (`rdna2.3` + shader flags) | 10.8 min | `28.86 / — / — / 22.0 / 34.4` | `34.96` | `1.8` | `5980 / 6541` | **`0.00%`** | **`581 MB`** |
| **Batch 1 (31.8m continuous)** | 31.8 min | `27.10 / 27.1 / 23.0 / 22.5 / 34.7` | `37.14` | `2.17` | `6255 / 6486` | **`0.00%`** | **`581 MB`** |
| **`v0.9.2-rdna2.4` (Batch 1 + Wave 2)** | 15.5m play (+ pause) | **`28.11 / 28.1 / 23.2 / 22.6 / 32.9`** | **`35.79`** | **`1.29 (-99.6%)`** | **`6083 / 6407`** | **`0.00%`** | **`581 MB`** |
| **`v0.9.2-rdna2.4` + ReBAR ON (short)** | 7.3 min | **`29.10 / 28.9 / 24.6 / 24.6 / 36.0`** | **`34.58`** | **`0.69 (-99.8%)`** | **`5964 / 6303`** | **`0.00%`** | **`581 MB`** |
| **`v0.9.2-rdna2.4` + ReBAR ON (2.2h soak)** | **132.2 min** | **`28.13 / 28.1 / 21.7 / 17.5* / 37.9`** | **`36.03`** | **`2.64`** | **`6063 / 7170`** | `9.45%`† | **`581 MB`** |

*\*Only 4 of 1,379 samples (`0.29%`) dipped below 21 FPS (`17.5` at `7,976` draws/frame). Minutes `120–135` averaged **`31.02 FPS` (`p50 31.3`, `p01 24.6`)** — faster than minutes `0–15` (`30.62 FPS`). Zero errors, zero crashes, zero `Display 4101` TDR, `ram_mb` dropped to `7.35 GB`.*  
*†With ReBAR ON, `Copies` halved **`686 → 327 MB (-359 MB)`** (`slab_live 400 → 60 MB`) while WDDM reduced `budget_mb` `6949 → 6568 MB`. Peak `7170 MB` happened when `Streamed` spiked to `1852 MB` (`streamBudget=2560`) and auto-recovered back to `5973 MB`.*

**Head-to-head Wave 2 delta (same Batch 1 shader flags):**
- `+1.01 FPS` (`27.10 → 28.11`), `-1.35 ms/frame`, **`-41%` hitches (`2.17 → 1.29/m`)**, `-172 MB` avg VRAM — even with **`+16.6%` higher draw count (`5717` vs `4904`)**.
- Zero degradation over 2.2 hours (`0–15m: 30.62`, `45–60m: 28.57`, `75–105m: 24.59–25.39`, **`120–135m: 31.02 FPS`**).
- Warm start with cached manifest: **`~9–35 s`** (`0` errors, `0` `Display 4101` TDR, `0` crashes, `EXIT_CODE=0`).

### Earlier A/B Decisions (Why These Defaults)
- **`FSR 4.1.2` (INT8 ML) vs `3.1.6`:** `25.92` vs `25.83 FPS` (`3.1.6` is mushier with more shimmer) → keep `4.1.2`.
- **Default `lod_scale` vs `0.75`:** **`25.06` vs `23.72 FPS`**, `-21%` draws, `over_target` `31.2% → 1.3%` → keep default.
- **`XeSS FG 2x` vs `FSR FG 3.1.6`:** `4.7` vs **`19.7` hitches/min**, jagged pacing → keep `XeSS FG 2x`.
- **`LARP_PLAIN_INTS=1` vs `0`:** **`28.11` vs `26.38 FPS`**, `1.29` vs `2.66` hitches/min, `p01 23.2` vs `20.5` → **keep `=1`**.
- **ReBAR / SAM ON vs OFF:** **`29.10` vs `28.11 FPS`**, `p01 24.6` vs `23.2`, hitches **`0.69` vs `1.29/m`**, **`Copies 686 → 327 MB (-52%)`** → **enable ReBAR / SAM in BIOS**.

---

## What Is Inside `v0.9.2-rdna2.4`

### 10 Baked RDNA 2 Defaults in `vodka-launcher.exe` (Zero `.cmd` Needed)
Applied automatically on `Kind::Play && amd_arch == "rdna2"` (explicit user env vars always override):
- **VRAM & Pacing:** `LARP_ALIAS_TILED=1`, `LARP_PRESENT_MAX_INFLIGHT=2`, `LARP_RT_SCOPED_BARRIERS=1`, `LARP_COPY_SLAB_BUDGET=1`, `LARP_RESIDENCY_IDLE_LOW=1`, `LARP_ARENA_KEEP=512`.
- **Visual Fix:** `LARP_KILLS_GO_ON=rdna2-exclusions` (fixes 90° tree-crown outlines on RDNA 2 while excluding the 5 `RDNA_DISCARD_PROGRAMS` hang hashes).
- **Batch 1 Shader Wins (NEW in `rdna2.4`):** `LARP_COHERENT_VIEWS=0`, `LARP_BVH_FENCES=0`, `LARP_SHADER_OPT=32767` *(verified clean on RX 6600 — `+4.5 FPS` vs `rdna2.3`, `0` TDR)*.

### Engine Fixes Included
- **Wave 2 RT & Caching (`feat/wave2-rdna2`):**
  - `split_mixed_rt_batches` (`rt.rs`, from `vodka-continued` `0ef6ff13`): splits mixed BLAS→TLAS batches so TLAS builds never read stale BLAS pointers.
  - `LARP_RT_SPAN_CACHE` (default **ON**, from `vodka-rdna` PR #10): 4-entry per-call span cache in `rt.rs`/`shadow.rs`, plus opt-in `LARP_RT_PARALLEL_SIZING`, `LARP_RT_LARGE_BLOCKS`, `LARP_RT_REHYDRATE_FAST_BUILD`.
- **`LARP_RESIDENCY_TITLE_HEAP`** (`host.rs`/`residency.rs`, from `vodka-continued` `d4c75bad` / Darner #1180): pins `FedHeap 174 MB` at `HIGH` priority on full 8 GB cards.
- **`LARP_D16_BIAS`** (`pipeline/host.rs`, from `vodka-rdna` `c4ef4b58`): scales `D16_S8` shadow `DepthBias ×256` against self-shadow rings/stripes.
- **`LARP_XELL_SLEEP` default-off** (`xefg.rs`, from `neon-agi/tequila` `6fd0212d`): avoids AMD `libxell.dll` 120–132 ms stutter collapses under `XeSS FG 2x`.
- **First-person FOV cap raised to `140°`**, **`LARP_FSR_VERSION` hook** (default `4.1.2`), **auto-update lock**, and **matching `VODKA_BUILD_ID = v0.9.2-rdna2.4-wave2`** (clears the launcher's 9-bit tile stamp warning).

---

## Install (No `.cmd` Needed)
1. Back up your current `vodka.exe` and `vodka-launcher.exe`.
2. Extract **`vodka.exe`** and **`vodka-launcher.exe`** from the release ZIP into your VODKA folder.
3. Optional recommended config: [`scripts/rdna2/settings.ini.recommended`](scripts/rdna2/settings.ini.recommended).
4. Launch normally with **`vodka-launcher.exe`** and click **Play**.  
   *(First run with `SHADER_OPT=32767` compiles shaders once into its own warm manifest; later starts take ~9–35 seconds.)*

### SHA-256 Checksums (`v0.9.2-rdna2.4`)
- `vodka.exe`: `702DB232FEE48B573D0DE2C63D9121C03111DADC38E9C3DF6C4DAC71ADADB357` (`41,462,784` B)
- `vodka-launcher.exe`: `8419282E2693701642B4055982D515E18424A27DF03A8B3284BC80A77176B475` (`21,276,160` B)

*(No game files, saves, caches, third-party mods, or proprietary SDK DLLs are included.)*

---

## Remaining Untested / Planned
- `LARP_PLAIN_INTS=0` (isolated RT resolve crash/perf test).
- Reflections quality pass (`reflection_quality = high` / `full_reflections` using the new `+4.5 FPS` headroom).
- Paired `vodka.exe` + `shader-replace/` fix for dark tiles / fine grid in RT lamp shadows (`vodka-continued` `fce3f097` / `e4df26cc`).
- `volumetrics_lighting_quality = high` (backlit tree striping), `VODKA_SCOPED_BARRIERS=1` solo, `LARP_RT_FAST_TRACE=all`, `small_cull_threshold = 0`.
- Next fork wave: `LARP_HOST_FLOAT=0x19` fallback, `LARP_LOOP_TAILS`/`LARP_DEFER_FSR`, `Coroq` 6-core FIFO DirectStorage (`96272a95`), `ReBAR` BIOS A/B.
