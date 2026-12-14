# TV525

Convert a progressive RGB888 stream to a 27 MHz, 525-line interlaced
signal at 59.94 fields/s. The source keeps its own clock and frame rate.
The latest complete frame supplies both fields. If no new frame is ready,
the previous frame repeats. Late lines go black.

## Geometry

Specify active pixels only. The 4:3 picture has a logical 640 x 480 grid.
Inputs from 1 x 1 through 640 x 480 are centered without scaling. Odd
padding puts the extra black pixel on the right or bottom. For 641 to 719
columns, the reader maps the full row directly onto the same 1422 active
27 MHz samples. Every column gets at least one sample. There is no
interpolation or intermediate 640-column buffer.

At exactly 720 columns, each input pixel occupies two consecutive 27 MHz
clocks (13.5 MHz pixel rate). The active window expands from [253, 1675)
to [244, 1684) within each 1716-clock line. The picture center, sync and
field timing stay fixed. Width follows the displayed frame for both fields.
Use the direct analog path at full clock rate. CRT overscan can hide the
edges and limited video bandwidth can blur adjacent dots.

For example, the Lisa H ROM supplies 720 x 364 active pixels in lines
of 896 dots. Exclude the 176 blank dots. All 720 columns span the picture
and 58 black rows appear above and below. The 608 x 431 XL Screen Kit
mode has 16 black columns on each side and 24/25 rows above/below.

## Integration

Add exactly one QIP to the consuming Quartus project. Instantiate
`tv525_pipeline` and supply clocks, reset synchronizers, memory service,
constraints and output wiring. Leave the MiSTer framework unchanged.

| QIP | Filter edges | Mode 3 |
| --- | --- | --- |
| `tv525.qip` | Replicate first and last row | Strong |
| `tv525_adaptive.qip` | Black beyond the picture | Adaptive |

The adaptive variant uses a 1:4:1 kernel on horizontal strokes and
1:2:1 elsewhere. Both variants offer Off, Mild and Strong in modes 0-2.
Strong rounds in the default variant and truncates in the adaptive one.

Source inputs are sampled on `source_ce`. Assert `source_line` on each row's
first active pixel and `source_frame` on the frame's first active pixel.
Hold width/height throughout the frame. Supply at least one qualified blank
sample after its final pixel. Dimensions may change at the next frame marker.
Malformed frames, overflow and source reset invalidate capture.

`SOURCE_WIDTH` and `SOURCE_HEIGHT` default to zero (runtime inputs). Set either
parameter to fix that dimension at compile time. `FILTER_ENABLE=0` removes
the de-flicker RAM and arithmetic. The filter samples `filter_mode` on the frame marker. All modes delay
one row. After the final pixel, allow at least width+3 qualified blank samples
for the standard filter or width+4 for the pipelined adaptive filter.
RGB outside DE is zero. HS, VS and composite sync are
active low; composite sync includes equalizing and serration pulses.
`field_id` is spatial row parity. Consume every TV clock, including held pixels.

The memory port uses Avalon burst semantics: 64-bit words, word addresses,
1..128 beats, `waitrequest`, and in-order `readdatavalid` responses starting
at least one memory clock after read acceptance. Hold accepted bursts through
completion. `BASE_WORD` counts **16-byte** words; reserve 4 MiB starting there
(default byte address 0x21800000). The caller owns arbitration and clocks.

Synchronize resets in their domains. `reset_tv` restarts the electrical raster;
`source_reset` only aborts capture. `inhibit` stops new memory commands while
presented bursts drain; assert source reset with it to abandon capture.
FIFO/mailbox state uses FPGA configuration initialization and is never reset
on just one side. Integrators must constrain Gray-pointer crossings, held
line-request/descriptor payloads, synchronizers and dual-clock RAM for their
clock periods. No LC wiring, PLL or board-specific output logic is included.

## Checks

Run from this directory with GNU Make, Verilator and a C++17 compiler.
The Tcl check verifies file selection without Quartus.

```sh
tclsh tests/check_qip.tcl
make check
make check TV_FILTER_ENABLE=1 TV_SOURCE_WIDTH=720 TV_SOURCE_HEIGHT=480 TV_BASE_HEX=2300000
make check PROFILE=adaptive TV_FILTER_ENABLE=1 TV_SOURCE_WIDTH=720 TV_SOURCE_HEIGHT=364
```

The simulation checks both fields against a software pixel model, with
DDR stalls, source reset and sync checks. Confirm timing, memory bandwidth,
OSD, aspect ratio and analog sync on each target.

## Sources

The pipeline and testbench come from MacLC_MiSTer at `77682054`.
The adaptive filter comes from MacPlus_MiSTer at `8048c5c`. This package
extends capture, storage, filtering and scanout to 720 active columns.

## License

Copyright (C) 2026 Elle Ball. Licensed under the GNU General Public License, version 2 or (at your option) any later version; see [LICENSE](LICENSE). Each source file carries an `SPDX-License-Identifier: GPL-2.0-or-later` header.
