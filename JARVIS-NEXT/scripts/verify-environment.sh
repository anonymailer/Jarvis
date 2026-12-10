#!/usr/bin/env bash
# JARVIS NEXT - read-only environment check.
# Prints facts about this Mac so the docs can be updated with VERIFIED values.
# It installs nothing, downloads nothing, modifies nothing.
# Status: written during preparation; NOT yet run on the target Mac.

set -u

section() { printf '\n== %s ==\n' "$1"; }

section "Hardware / OS"
sw_vers 2>/dev/null || echo "sw_vers unavailable (not macOS?)"
uname -m
sysctl -n machdep.cpu.brand_string 2>/dev/null || true
printf 'Physical memory (GB): '
sysctl -n hw.memsize 2>/dev/null | awk '{printf "%.1f\n", $1/1073741824}'

section "Toolchain"
xcodebuild -version 2>/dev/null || echo "xcodebuild: not found"
swift --version 2>/dev/null || echo "swift: not found"
xcode-select -p 2>/dev/null || echo "xcode-select: no developer dir"

section "Ollama"
if command -v ollama >/dev/null 2>&1; then
  ollama --version 2>&1
  echo "-- installed models --"
  ollama list 2>&1
  echo "-- currently loaded --"
  ollama ps 2>&1
else
  echo "ollama: not found on PATH"
fi

section "SQLite (system library)"
if command -v sqlite3 >/dev/null 2>&1; then
  sqlite3 --version
  echo "FTS5 available?"
  sqlite3 :memory: "CREATE VIRTUAL TABLE t USING fts5(x); SELECT 'yes';" 2>&1 | tail -1
else
  echo "sqlite3 CLI: not found"
fi

section "Memory pressure snapshot"
memory_pressure 2>/dev/null | head -n 5 || true
vm_stat 2>/dev/null | head -n 6 || true

section "Apple Intelligence / speech assets (informational only)"
echo "Check manually: System Settings > Apple Intelligence & Siri; Settings > Keyboard > Dictation languages."

section "Disk free"
df -h / 2>/dev/null | tail -n 1

echo
echo "Done. Paste this output into the first OpenCode session."
