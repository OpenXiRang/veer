#!/usr/bin/env bash
# 照上游 run_regression_test.sh：用它的 Makefile 编一次测试台，逐个跑仓里预编译好的程序，
# 以打出 TEST_PASSED 为过。
# 用法：regress.sh <userMode：True/False> [输出目录]
set -euo pipefail
cd "$(dirname "$0")/.."
. htest/params.sh
export RV_ROOT=$PWD/third_party/cores-veer-el2
O=$(realpath -m "${2:-build/regress}")/run
cp=$P
tests="hello_world hello_world_dccm hello_world_iccm cmark cmark_dccm cmark_iccm dhry ecc
       csr_misa irq pmp write_unaligned icache bitmanip"
# 上游在 U 态关时排除这几个：它们要 U 态
if [ "$1" = True ]; then
  cp="$U $P"
  tests="$tests csr_access csr_mstatus csr_mseccfg modesw insns perf_counters"
fi
mkdir -p "$O"
cd "$O"
n=0; bad=0
for t in $tests; do
  rm -f program.hex
  # 不存在的前缀：工具链找不到时上游的 Makefile 才用预编译的 hex，否则要去编 picolibc
  make -f "$RV_ROOT/tools/Makefile" verilator TEST=$t CONF_PARAMS="$cp" TB_EXTRA_ARGS=--test-halt \
       VERILATOR_SKIP_WARNINGS="-Wno-IMPLICITSTATIC -Wno-ASCRANGE -Wno-CASEINCOMPLETE -Wno-INITIALDLY -Wno-WIDTH -Wno-UNOPTFLAT -Wno-SIDEEFFECT -Wno-LATCH -Wno-UNSUPPORTED" GCC_PREFIX=xr-no-toolchain > $t.log 2>&1 || true
  n=$((n + 1))
  grep -q TEST_PASSED $t.log || { echo "FAIL $t：$(grep -m1 -E 'TEST_FAILED|Error|error' $t.log || tail -1 $t.log)"; bad=$((bad + 1)); }
done
echo "跑 $n 个，$bad 个不过"
[ "$n" -gt 0 ] && [ "$bad" = 0 ]
