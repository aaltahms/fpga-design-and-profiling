#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
cd "$build"
for unit in arithmetic_unit_1bit arithmetic_unit_4bit control_unit operand_memory simd_core iteration_counter seven_segment_simd simd_top; do
    nvc --std=2008 -a "$root/rtl/$unit.vhd"
done
nvc --std=2008 -a "$root/test/simd_core_tb.vhd"
nvc --std=2008 -e simd_top
nvc --std=2008 -e simd_core_tb
nvc --std=2008 -r simd_core_tb --exit-severity=error
nvc --std=2008 -a "$root/test/alu_exhaustive_tb.vhd"
nvc --std=2008 -e alu_exhaustive_tb
nvc --std=2008 -r alu_exhaustive_tb --exit-severity=error
