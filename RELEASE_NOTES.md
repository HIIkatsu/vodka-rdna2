# VODKA-RDNA2 `v0.9.2-rdna2.3` (RX 6600 / RDNA 2)

Drop-in executables — **no `.cmd` or `.ps1` launcher scripts required**. Just replace `vodka.exe` and `vodka-launcher.exe`, then click **Play**.

## Highlights vs `v0.9.2-rdna2.1`
- **All 7 RDNA 2 defaults baked into `vodka-launcher.exe`** (overridable via env):
  `LARP_ALIAS_TILED=1`, `LARP_PRESENT_MAX_INFLIGHT=2`, `LARP_RT_SCOPED_BARRIERS=1`, `LARP_COPY_SLAB_BUDGET=1`, `LARP_RESIDENCY_IDLE_LOW=1`, `LARP_ARENA_KEEP=512`, `LARP_KILLS_GO_ON=rdna2-exclusions`.
  - Proven live: `AliasPool` `1525 MB → 581 MB (-944 MB)`, `at_budget` `91.5% → 0.0%`, hitches `322/m → 2.5–3.4/m`.
- **Safe `LARP_KILLS_GO_ON=rdna2-exclusions`:** fixes the 90° stair-stepped tree-crown outlines (`larp #3027`) on RDNA 2 while still excluding the 5 `RDNA_DISCARD_PROGRAMS` hang hashes (upstream `rdna-exclusions` is a no-op on RX 6600).
- **First-person FOV slider raised to `140°`** (was `120°`).
- **`LARP_FSR_VERSION` hook** (default remains `FSR 4.1.2` INT8 ML, verified cleaner and matching/beating `3.1.6` FPS).
- **Community fork fixes ported** *(unit-tested & build-verified; ready for live validation)*:
  - `LARP_D16_BIAS` (`vodka-rdna` `c4ef4b58`): scales `D16_S8` shadow `DepthBias ×256` (opt-out `=0`).
  - `LARP_XELL_SLEEP` default-off (`neon-agi/tequila` `6fd0212d`): avoids AMD `libxell.dll` 120–132 ms stutter collapses under `XeSS FG 2x` + `cap=40` (opt-in `=1`).
  - `LARP_RESIDENCY_TITLE_HEAP` (`vodka-continued` `d4c75bad` / Darner PR #1180): pins the `174 MB` `FedHeap` at `HIGH` priority on nearly full 8 GB cards (opt-out `=0`).
- **Auto-updates disabled** (`UPDATES = false`, `update_mode: "manual"`).

## Daylight / Night A/B Summary (RX 6600 8 GB, 1920x1080)
- `FSR 4.1.2` vs `3.1.6`: `25.92` vs `25.83 FPS` (`3.1.6` adds mush/shimmer) → **keep `4.1.2`**.
- Default `lod_scale` vs `0.75`: **`25.06` vs `23.72 FPS`**, `draws -21%`, `gpu_w 3.52 → 0.70 ms`, `over_target 31.2% → 1.3%` → **keep default**.
- `XeSS FG 2x` vs `FSR FG 3.1.6`: `4.7` vs **`19.7` hitches/min**, `gpu_w 0.70` vs `3.76 ms` → **keep `XeSS FG 2x`**.

## Checksums
- `vodka.exe`: `C48B317576DD7D652931AAF5E5AE572A74B5490995D2924131569E76E52DD3B2` (`41,420,800` B)
- `vodka-launcher.exe`: `5B04D1D64EA239789CBDBD228CF878B3ECB9DFDBEC0598292EB3FC1F33009316` (`21,753,344` B)

*No game files, saves, caches, third-party mods, or proprietary SDK DLLs are included.*
