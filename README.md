# cores-veer-el2

CHIPS Alliance's [VeeR EL2](https://github.com/chipsalliance/Cores-VeeR-EL2), a two-stage RV32IMC core with the bit-manipulation extensions, taken as a black box.

![maturity](https://img.shields.io/badge/maturity-planned-lightgrey) ![license](https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0%20OR%20MulanPSL--2.0-blue) ![upstream](https://img.shields.io/badge/upstream-Apache--2.0-lightgrey)

Part of the [Tape-Out](https://github.com/Tape-Out) IP library, wired up by [`xirang`](https://github.com/Tape-Out/xirang). One submodule, not modified: `third_party/cores-veer-el2`. Its own submodules (picolibc, riscv-dv) are not fetched.

## What this repository adds

Upstream configures the core with `configs/veer.config`, a Perl generator that writes a snapshot of defines and a parameter struct; the struct is out of `-G`'s reach. The `snap` setup task generates two snapshots with the options upstream's regression uses (`COMMON_PARAMS` in `.github/scripts/run_regression_test.sh`: every Zb extension, `fpga_optimize=0`), one without and one with U mode and Smepmp, and the `userMode` knob picks one.

The top is the testbench's `veer_wrapper`, which holds the core and its ICCM, DCCM and I-cache memories. `el2_veer_wrapper` passes the memories through a SystemVerilog interface port, which cannot be left unconnected at the top. The ports are AXI4 managers for instruction fetch, load/store and the debugger's system bus, an AXI4 target for DMA, the DMI and JTAG, and the interrupt inputs.

```console
$ ran run cores-veer-el2 snap
$ ran test cores-veer-el2
```

## Testing

Upstream keeps prebuilt programs for its regression in `testbench/hex/user_mode0` and `user_mode1`, and its Makefile falls back to them when there is no RISC-V GCC. The `regress` task uses that path at each point, which avoids building picolibc: it builds the Verilator testbench once with upstream's Makefile and runs every program of upstream's regression list that has a prebuilt image, with `--test-halt` as upstream does, and checks for `TEST_PASSED`.

- Both points: `hello_world`, `cmark` and `dhry` (each with its DCCM and ICCM variants for the first two), `ecc`, `csr_misa`, `irq`, `pmp`, `write_unaligned`, `icache`, `bitmanip`.
- With U mode only, as upstream excludes them otherwise: `csr_access`, `csr_mstatus`, `csr_mseccfg`, `modesw`, `insns`, `perf_counters`.

`ecc_threshold`, `icache_ecc` and `read_after_read` have no prebuilt image, and `pmp_random` is left out as upstream leaves it out of its pull-request runs.

## Limits

Only the two configurations above. The memories are upstream's behavioural models; a tape-out needs macros in their place. The trace port, the halt handshakes, the MPC debug signals, the performance counter outputs and the memory observation ports are not declared as endpoints.

## License

This repository: 任选其一 [MIT](LICENSE-MIT) · [Apache 2.0](LICENSE-APACHE) · [木兰宽松许可证 第2版](LICENSE-MULAN).

`third_party/cores-veer-el2` stays under **Apache-2.0**; see its licence file.
