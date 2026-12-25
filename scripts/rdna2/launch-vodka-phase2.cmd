@echo off
setlocal
set "LARP_ALIAS_TILED=1"
set "LARP_PRESENT_MAX_INFLIGHT=2"
set "LARP_RT_SCOPED_BARRIERS=1"
set "LARP_COPY_SLAB_BUDGET=1"
set "LARP_RESIDENCY_IDLE_LOW=1"
set "LARP_ARENA_KEEP=512"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0launch-vodka-phase2.ps1"
if errorlevel 1 pause
