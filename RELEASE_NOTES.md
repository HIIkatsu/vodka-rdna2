# VODKA-RDNA2 `v0.9.2-rdna2.1`

Modified fork of VODKA v0.9.2 (`330ec3044bb28214297d22537148ecd81efd78fd`, GPLv3) with VRAM/RAM leak fixes, tighter ray-tracing slab pooling, compaction diagnostics, disabled launcher auto-updates, and verified RX 6600 8 GB tuning.

## Highlights (RX 6600 8 GB, 1080p FSR Quality, XeSS FG 2x)

| Metric | Stock S3 | Stock S4 | R1 S5 | R2 S6 | Phase 2 S7 |
|---|---:|---:|---:|---:|---:|
| Night Vice City native FPS | 5-12 | - | 12.2 | 10.3-15.8 | **24.6-26.3** (49-53 w/ XeSS 2x) |
| Avg FPS / Controlled `6k-7.5k` | 23.4 -> 11.2 | 23.6 / 21.8 | 21.8 / 18.7 | 19.1 / 18.4 | **26.0 / 23.9** |
| Hitches (`n` / per min) | 23,050 (322.5/m) | 999 (43.9/m) | 5,588 (149.7/m) | 3,287 (258.4/m) | **292 (9.1/m)** |
| `present_ms` / `gpu_wait_ms` (hitches) | 51.2 / 18.9 | 28.6 / 10.3 | 43.5 / 13.5 | 56.1 / 4.3 | **28.0 / 6.6** |
| Time at/over VRAM budget | 91.5% | 58.6% | 42.9% | 78.4% | **9.5%** |
| Peak `card_mb` / end `RayTracing` | 8,105 / 859 MB | 7,572 / 628 MB | 7,772 / 815 MB | 7,717 / 463 MB | **7,126 / 419 MB** |
| `Textures` max | 1,173 MB | 1,149 MB | 1,172 MB | 1,141 MB | **933 MB** |
| `rt_unleased` peak | 237 MB | 136 MB (47.2%) | 242 MB (74.2%) | **115 MB (38.8%)** | 121 MB (53.8%) |
| `compact_unread%` / `unread_zero_or_bad` | 47.4% / n/a | 47.7% / n/a | 47.8% / 1,133 | 29.0% / 657 | **21.3% / 89** |

Zero `ERROR`, zero `freeze`, zero `refused`/`window_refused`, and zero visual artifacts in S7.

## Changes Included

- **`5279db0` (`fix(gpu,mips)`):**
  - Prune `SLOTS` / `OFF_SLOTS` when `regions::untake` releases staging slot VAs (`rt.rs`, `regions.rs`, `wcheap.rs`).
  - Isolate tight regular RT slabs from 4 MiB `CardTilesFixed` heaps; shrink tight `POOL_CHUNK` from 1 MiB to 256 KiB.
  - Pool `<= 64 KiB` `QueryStaging` buffers (max 4 / 256 KiB), report `title_compacted_from`/`to`, split `compact_unread` into 4 diagnostic counters.
  - Fix `memory::give_back()` (`self.handed` bump + deferred `host::retire`) and add 1 Hz `memory::sweep()`.
  - Clear finished `held: Vec<Arc<Shadow>>` on `SMALL_LISTS` `completed_leases` (`host.rs`).
  - Add dynamic `pager::rescale_categories()`, pressure-tight `staging::trim()`, `pieces::trim_upload()`, and `source` tracking in `texture::THROUGH`.
  - Deduplicate `VIEW_IMAGES` by exact bytes (`apps/larp/src/mips.rs`) and prune dead `Weak` entries in `PIPELINE_NAMES` (`pipeline/make.rs`).
- **`154306e` (`fix(rt)`):**
  - Call `access.release(job.dest)` on 5 early `continue` paths in `rt.rs`.
  - Shrink tight regular RT slabs to **1 MiB** (`own` cutoff `> 512 KiB`), cutting `rt_unleased` from 242 MB (74.2%) to 115 MB (38.8%).
  - Add `uw_same_list`, `uw_cross_list`, `uw_max_writers`, and `slots_pruned` counters; gate dead `take_stale_tables` behind `#[cfg(test)]`.
- **Launcher (`launcher/src-tauri/src/platform/mod.rs`):**
  - Set `UPDATES = false` and `update_mode = "manual"` on Windows so launcher update checks/installs cannot overwrite the patched `vodka.exe`.

## Still Available (Not Applied in S7)

In S7, PowerShell 5.1 `Start-Process` dropped three env vars before reaching `vodka.exe`: `LARP_ALIAS_TILED=1` (`AliasPool` stayed `1,433 MB` vs `273 MB` title pages), `LARP_COPY_SLAB_BUDGET=1` (`on=false`), and `LARP_RESIDENCY_IDLE_LOW=1` (`idle_lowered=0`). Use the bundled `launch-vodka-phase2.cmd` / `launch-vodka-phase2.ps1` (`ProcessStartInfo`, `UseShellExecute = $false`) to pass them cleanly.

## Upgrade Notes

- Keep your existing v0.9.2 `shader-replace/`, `D3D12/`, `fsr/`, `xess/`, and `SDL3.dll` (not included here).
- Back up your original `vodka.exe` and `vodka-launcher.exe`, replace with the patched binaries, apply `settings.ini.recommended` (`rt_local_shadows=low`, no explicit `grass_lod=1`, default `tex_lod_scale_*`, `texture_sharpness=soft`, `reflex=off`), and set `streamBudget=2560`, `keptMipsMb=128`.
- Do not flip hang/crash-risky RDNA 2 flags (`LARP_RT_FULL_TLAS=0`, `LARP_RT_MAX_BATCH=0`, `LARP_RT_ORDER_POSITION_COPIES=0`, `LARP_RT_COMPACT_PREBUILT=1`, `LARP_RT_STAGE_POST_BUILD=0`, `LARP_AMD_FAST_FP=1`, `LARP_COHERENT_VIEWS=0`, `LARP_BVH_FENCES=0`, `LARP_PLAIN_INTS=0`).
- **License:** GPLv3. Source matches this tag (`v0.9.2-rdna2.1`).
