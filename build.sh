#!/bin/bash
# Build JOP for the Digilent Arty S7-25 from a jop-spinalhdl checkout with patches/0001 applied.
# Usage: JOP_SPINAL=/path/to/jop-spinalhdl ./build.sh
# Needs: JDK 8 + JDK 17, sbt, Vivado (tested 2025.2.1) on PATH.
set -e
H=$(cd "$(dirname "$0")" && pwd)
R=${JOP_SPINAL:?set JOP_SPINAL to the jop-spinalhdl checkout}
CFG=${CFG:-artyS7Bram80-baud115200}
(cd "$R/java" && make all JOP_PRESET="artyS7Bram80 baud=115200" BUILDTREE=1)
(cd "$R" && sbt "runMain jop.system.JopTopVerilog artyS7Bram80 baud=115200 buildtree")
export JOP_PROJ=arty_s7_jop JOP_PART=xc7s25csga324-1 JOP_TOP=arty_s7_top
export JOP_BUILD_DIR=$H/build
export JOP_RTL="$R/build/$CFG/rtl/JopBramArtyS7Top.v $H/rtl/arty_s7_top.v"
export JOP_BIN_GLOB="$R/build/$CFG/rtl/JopBramArtyS7Top*.bin"
export JOP_XDC=$H/constraints/arty_s7_25.xdc
export JOP_PLL_TCL="$(ls "$R"/build/$CFG/ip/*.tcl)"
export JOP_GEN_HINT="regenerate RTL (README)"
export JOP_JOBS=${JOP_JOBS:-4} JOP_BIT=arty_s7_top.bit JOP_SUMMARY=$H/build/fit_summary.txt
mkdir -p "$H/build"
vivado -mode batch -source "$R/fpga/scripts/vivado_create_project.tcl" -log "$H/build/create.log" -journal "$H/build/create.jou"
vivado -mode batch -source "$R/fpga/scripts/vivado_build_project.tcl" -log "$H/build/build.log" -journal "$H/build/build.jou"
find "$H/build" -name arty_s7_top.bit -newer "$H/build/create.log" -exec cp {} "$H/build/arty_s7_top.bit" \;
echo "bitstream: $H/build/arty_s7_top.bit"
