# JOP on the Digilent Arty S7-25

A port of [JOP, the Java Optimized Processor](https://www.jopdesign.com/) by Martin Schoeberl to the
**Digilent Arty S7-25** (Spartan-7 XC7S25-1CSGA324C), tested on the board: a Java program runs on JOP and
prints over the board's USB-UART.

The port is built on [peteryates1/jop-spinalhdl](https://github.com/peteryates1/jop-spinalhdl), the
SpinalHDL re-implementation of JOP, starting from its Artix-7 BRAM-only preset (`wukongBram`). The original
VHDL JOP ([jop-devel/jop](https://github.com/jop-devel/jop)) needs external SRAM/SDRAM and has no 7-series
port.

## Board result

Captured on `/dev/ttyUSB*` (FT2232H channel B), 115200 8N1, right after loading the bitstream
(full capture: [results/board_uart_capture.txt](results/board_uart_capture.txt)):

```
Small boot
GC init...
GC: classic (no card table - generational disabled)
GC done
CI
OK
M0
Hello World!
Hello World!
...   (one line every 100 ms)
```

LD2 toggles with each line. The same output in simulation: [results/sim_uart_80mhz.log](results/sim_uart_80mhz.log).

| | |
|---|---|
| Device | XC7S25-1CSGA324C |
| System clock | 80 MHz (12 MHz oscillator -> MMCM) |
| Memory | on-chip BRAM only (64 KB, Java image embedded at build time); the board's DDR3 is unused |
| LUTs | 4,702 (32 %) |
| FFs | 4,736 (16 %) |
| BRAM | 21.5 tiles (48 %) |
| DSP | 0 |
| Timing | met at 80 MHz, WNS +0.231 ns, WHS +0.046 ns (Vivado 2025.2.1) |

A 100 MHz build misses by a fraction of a nanosecond in the CPU clock domain, so 80 MHz is used.

## Pins

| Signal | Pin | |
|---|---|---|
| 12 MHz clock | F14 | |
| UART, FPGA TX | R12 | `uart_rxd_out` on the schematic |
| UART, FPGA RX | V12 | `uart_txd_in` |
| BTN0 | G15 | resets the LED/synchroniser logic only; the CPU resets from MMCM lock + power-up counter |
| LD2..LD5 | E18 F13 E13 H15 | LD2 toggles per line, LD5 is a 12 MHz-domain heartbeat |

## What is in this repository

- `patches/0001-arty-s7-25-board.patch`: the changes to jop-spinalhdl (41 added lines): the XC7S25 device,
  the `ArtyS7` board and assembly, its JOP board settings, the `artyS7Bram(mhz)` preset and the
  `artyS7Bram` / `artyS7Bram80` names in `JopTopVerilog`.
- `rtl/arty_s7_top.v`: the board wrapper around the generated `JopBramArtyS7Top`.
- `constraints/arty_s7_25.xdc`: pins, clock, and the 12 MHz / system-clock crossing declared asynchronous.
- `sim/`: Icarus Verilog testbench with a UART receiver, and a stub for the MMCM.
- `build.sh`: Java image, RTL generation and the Vivado build.
- `results/`: board and simulation UART captures, utilisation and timing.

No jop-spinalhdl source and no bitstream are included: jop-spinalhdl has no licence file yet (its README
says "TBD - following original JOP licensing"), so this repository carries only the port's own files and a
patch against a pinned commit.

## Build

Tested with Temurin JDK 8 and 17, sbt 1.9.7, Vivado 2025.2.1 on Linux.

```
git clone https://github.com/peteryates1/jop-spinalhdl.git
cd jop-spinalhdl
git checkout a34b8c5a2ebbf47afb677ecdcd9d112f232c224b
git apply /path/to/jop-arty-s7/patches/0001-arty-s7-25-board.patch
cd /path/to/jop-arty-s7
JOP_SPINAL=/path/to/jop-spinalhdl ./build.sh
```

Load into the FPGA's configuration memory (volatile, the flash is not touched):

```
openFPGALoader -b arty_s7_25 build/arty_s7_top.bit
```

Then open the second FTDI serial port at 115200 baud.

The Java program is `java/apps/Smallest/src/test/HelloWorld.java` in jop-spinalhdl; change it and rerun
`build.sh` to put another program into the BRAM image.

## Simulation

```
cd <jop-spinalhdl>/build/artyS7Bram80-baud115200/rtl
iverilog -o simv /path/to/jop-arty-s7/sim/tb.v /path/to/jop-arty-s7/sim/bram_clk_stub.v \
    /path/to/jop-arty-s7/rtl/arty_s7_top.v JopBramArtyS7Top.v
vvp simv
```

Run it from the RTL directory so the `$readmemb` image files resolve.

## Credits and licence

JOP: Martin Schoeberl ([jopdesign.com](https://www.jopdesign.com/)). SpinalHDL JOP: Peter Yates.
The files in this repository are available under either the MIT licence or the GPL-3.0 (or later), at your
option; see [LICENSE-MIT](LICENSE-MIT) and [LICENSE-GPL](LICENSE-GPL). The GPL option matches the original JOP.
