<div align="center">

# VODKA-RDNA2 (`v0.9.2-rdna2.1`)

**Исправления утечек VRAM/RAM, компактный пул RT-слэбов и настройка стабильности для AMD RDNA 2 / RX 6600 8 GB на базе VODKA v0.9.2 (`330ec304`).**

[English](README.md) | [Русский](README.ru.md) | [Release Notes](RELEASE_NOTES.md)

![Base](https://img.shields.io/badge/base-VODKA%20v0.9.2%20(330ec304)-2563eb)
![Target](https://img.shields.io/badge/GPU-AMD%20RDNA%202%20%2F%20RX%206600%208%20GB-ed1c24)
![License](https://img.shields.io/badge/license-GPL--3.0-16a34a)

</div>

> **Уведомление GPLv3:** Это модифицированный форк VODKA v0.9.2 (`330ec3044bb28214297d22537148ecd81efd78fd`). В репозитории нет игровых файлов, сохранений, кэшей, сторонних модов или проприетарных DLL (`xess/`, `fsr/`, `D3D12/`).

---

## Измеренные результаты (RX 6600 8 GB)

Все цифры взяты из реальных логов `launcher.log` на Ryzen 5 5600 + RX 6600 8 GB (ReBAR OFF / `BAR0 = 256 MiB`, 1080p FSR Quality, XeSS FG 2x, `mods/` 1.04 GiB):

- **Ночной Vice City:** `5-12` -> **`24.6-26.3` нативных FPS** (**`49-53 FPS` с XeSS FG 2x**)
- **Статтеры (hitches):** `23 050` -> **`292`** (**`322/мин` -> `9.1/мин`**, **-93.9%/мин vs R1**, **-79.3% vs S4**)
- **Время на/выше лимита VRAM:** `91.5%` -> **`9.5%`** (**-83.8% vs S4**)
- **Пик `card_mb`:** `8 105` -> **`7 126 MB`** (**-979 MB vs S3**, **-646 MB vs R1**)
- **`RayTracing` в конце сессии:** `859` -> **`419 MB`** (**-51% vs S3**); **пик `Textures`:** `1 173` -> **`933 MB`** (**-240 MB**)
- **Пик `rt_unleased`:** `242 MB (74.2%)` -> **`115 MB (38.8%)`** (R2 S6; `121 MB` в S7)
- **`compact_unread%`:** `47.8%` -> **`21.3%`**; **`unread_zero_or_bad`:** `1 133` -> **`89`**
- **Стабильность:** 0 `ERROR`, 0 `freeze`, 0 `refused`, 0 визуальных артефактов.

| Метрика | Stock S3 (71.5м) | Stock S4 (22.7м) | R1 S5 (37.3м) | R2 S6 (12.7м) | Phase 2 S7 (32.1м) |
|---|---:|---:|---:|---:|---:|
| FPS средний / мин | 23.4 -> 11.2 -> 12.8 | 23.6 / 14.5 | 21.8 / 12.2 | 19.1 / 10.3 | **26.0 / 15.8** |
| FPS (`6k-7.5k` draws) | 23.4 -> 11.2 | 21.8 | 18.7 | 18.4 | **23.9** |
| `gpu_ms` / `prep_ms` | 1.8 -> 27.0 / - | 4.2 / 2.6 | 5.1 / 3.2 | 3.4 / 3.9 | **2.8 / 3.1** |
| Hitches (`n` / в мин) | 23 050 (322.5/м) | 999 (43.9/м) | 5 588 (149.7/м) | 3 287 (258.4/м) | **292 (9.1/м)** |
| `card_mb` макс / конец | 8 105 / 7 613 | 7 572 / 7 369 | 7 772 / 7 569 | 7 717 / 7 156 | **7 126 / 6 742** |
| `at_budget%` | 91.5% | 58.6% | 42.9% | 78.4% | **9.5%** |
| `AliasPool` (MB) | 1 514 -> 1 351 | 1 514 | 1 514 | 1 514 | **1 433** |
| `rt_unleased` макс / конец | 237 / - | 136 / 50 | 242 / 57 | **115 / 50** | 121 / 88 |
| `compact_unread%` | 47.4% | 47.7% | 47.8% | 29.0% | **21.3%** |

## Что еще не успело включиться в S7

Из-за особенностей `Start-Process` в PowerShell 5.1 в сессии S7 не применились три переменные окружения:

- **`LARP_ALIAS_TILED=1`** (`AliasPool` остался `1 433 MB` при реальных `273 MB` страниц игры).
- **`LARP_COPY_SLAB_BUDGET=1`** (в логе `on=false`).
- **`LARP_RESIDENCY_IDLE_LOW=1`** (`idle_lowered=0`).

В `launch-vodka-phase2.ps1` это исправлено через `ProcessStartInfo` с `UseShellExecute = $false`.

## Основные исправления

- **`5279db0`** (`fix(gpu,mips)`): очистка `SLOTS`/`OFF_SLOTS` при освобождении регионов (`rt.rs`, `regions.rs`, `wcheap.rs`); изоляция tight RT-слэбов от `CardTilesFixed`; `POOL_CHUNK` 256 KiB на tight VRAM; пул `QueryStaging` (`<=64 KiB`, макс. 4); 1 Hz `memory::sweep()` + фикс `self.handed` (`memory.rs`); фикс `SMALL_LISTS` `completed_leases` (`host.rs`); динамический `pager::rescale_categories()`, `staging::trim()` под давлением, `pieces::trim_upload()`, очистка `texture::THROUGH`; дедупликация `VIEW_IMAGES` (`apps/larp/src/mips.rs`); очистка мертвых `Weak` в `PIPELINE_NAMES` (`pipeline/make.rs`); диагностика `title_compacted_from/to` и 4 счетчика `compact_unread`.
- **`154306e`** (`fix(rt)`): освобождение `writers` на 5 ранних `continue` в `rt.rs`; уменьшение tight RT-слэбов до **1 MiB** (`own` > 512 KiB); счетчики `uw_same_list`, `uw_cross_list`, `uw_max_writers`, `slots_pruned`; `#[cfg(test)]` на неиспользуемом `take_stale_tables`.
- **Лаунчер** (`launcher/src-tauri/src/platform/mod.rs`): `UPDATES = false` и `update_mode = "manual"` на Windows, чтобы автообновление не перезаписывало пропатченный `vodka.exe`.

## Быстрый старт

1. Сохраните исходную папку VODKA v0.9.2 (`shader-replace/`, `D3D12/`, `fsr/`, `xess/`, `SDL3.dll` не трогать).
2. Сделайте бэкап `vodka.exe` и `vodka-launcher.exe`, затем скопируйте пропатченные бинарники.
3. Примените `settings.ini.recommended` в `%APPDATA%\app.skuza.vodka\data\7952987A\settings.ini` (при закрытой игре). Главное: `rt_local_shadows = low` (вместо 33 списков инстансов будет 1), убрать явный `grass_lod = 1`, сбросить `tex_lod_scale_*` и `world_height_shadow_quality`, поставить `texture_sharpness = soft` и `reflex = off`.
4. В `launcher-config.json` задайте `streamBudget = 2560`, `keptMipsMb = 128`.
5. Запускайте через `launch-vodka-phase2.cmd` (`launch-vodka-phase2.ps1`). Не включайте слепо `LARP_RT_FULL_TLAS=0`, `LARP_RT_MAX_BATCH=0`, `LARP_RT_ORDER_POSITION_COPIES=0`, `LARP_RT_COMPACT_PREBUILT=1`, `LARP_RT_STAGE_POST_BUILD=0`, `LARP_AMD_FAST_FP=1`, `LARP_COHERENT_VIEWS=0`, `LARP_BVH_FENCES=0`, `LARP_PLAIN_INTS=0` (подробные риски в [README.md](README.md)).

## Лицензия

**GPLv3** ([LICENSE](LICENSE)). Сборка из исходников: `rustc 1.98.1`, `RUSTFLAGS="-C target-cpu=x86-64-v3"`, `CARGO_PROFILE_RELEASE_LTO=thin` (подробные команды в [README.md](README.md)).
