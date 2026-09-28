#!/usr/bin/env bash
# 两份 snapshot（U 态关与开）都生成，各写一份 Flist，清单按 userMode 挑
set -euo pipefail
cd "$(dirname "$0")/.."
. htest/params.sh
export RV_ROOT=$PWD/third_party/cores-veer-el2
for u in 0 1; do
  d=$PWD/build/snapshots/u$u
  rm -rf "$d"
  mkdir -p "$d"
  extra=""
  [ $u = 1 ] && extra=$U
  BUILD_PATH=$d perl "$RV_ROOT/configs/veer.config" -target=default $extra $P > "$d.log" 2>&1
  printf '+incdir+%s\n%s\n' "$d" "$d/common_defines.vh" > "$d/xr.f"
done
