# VODKA-RDNA2 `v0.9.2-rdna2.4` (RX 6600 / RDNA 2)

Drop-in **`vodka.exe` + `vodka-launcher.exe`** — no `.cmd` or `.ps1` wrapper scripts needed. Matching build stamp (`v0.9.2-rdna2.4-wave2`) clears the launcher's 9-bit tile stamp warning.

## Key Results (RX 6600 8 GB, 1920x1080, `FSR 4.1.2 Ultra Quality` + `XeSS FG 2x`)
- **Stock VODKA v0.9.2 (`S3`, 71.5m):** `23.4 → 11.2 FPS` (`5–12` night VC), **`322` hitches/min**, `at_budget=91.5%`, `AliasPool=1514 MB`.
- **`v0.9.2-rdna2.3` (8.2m):** `24.39 FPS` (`min 20.3`), `3.7` hitches/min, `at_budget=0.00%`, `AliasPool=581 MB`.
- **`v0.9.2-rdna2.4` (Batch 1 + Wave 2):** **`28.11 FPS` avg** (`p50 28.1`, `p01 23.2`, `min 22.6`, `max 32.9`), **`35.79 ms`**, **`1.29` hitches/min (`-99.6%` vs stock, `-41%` vs Batch 1 alone)**, `card_mb max=6407 MB`, `over_target=1.7%`, **`at_budget=0.00%` (`0/289,800`)**, `0` errors / `0` TDR / `EXIT_CODE=0`.
- **Wave 2 head-to-head vs `rdna2.3` (same Batch 1 flags):** **`+1.01 FPS`**, `-1.35 ms`, `-41%` hitches, `-172 MB` avg VRAM even at `+16.6%` higher draw count (`5717` vs `4904`).
- **Warm start:** ~9–35 seconds.

## What Changed vs `v0.9.2-rdna2.3`
- **Baked Batch 1 shader flags into `vodka-launcher.exe`** (now **10** RDNA 2 defaults total): `LARP_COHERENT_VIEWS=0`, `LARP_BVH_FENCES=0`, `LARP_SHADER_OPT=32767` (overridable via env).
- **Merged Wave 2 (`rt.rs` / `shadow.rs`):** `split_mixed_rt_batches` (`vodka-continued` `0ef6ff13`) + `LARP_RT_SPAN_CACHE` default ON (`vodka-rdna` PR #10) + opt-in `LARP_RT_PARALLEL_SIZING`, `LARP_RT_LARGE_BLOCKS`, `LARP_RT_REHYDRATE_FAST_BUILD`.
- **Unified `VODKA_BUILD_ID = v0.9.2-rdna2.4-wave2`** across both executables.

## Checksums
- `vodka.exe`: `702DB232FEE48B573D0DE2C63D9121C03111DADC38E9C3DF6C4DAC71ADADB357` (`41,462,784` B)
- `vodka-launcher.exe`: `8419282E2693701642B4055982D515E18424A27DF03A8B3284BC80A77176B475` (`21,276,160` B)

*No game files, saves, caches, third-party mods, or proprietary SDK DLLs are included.*
