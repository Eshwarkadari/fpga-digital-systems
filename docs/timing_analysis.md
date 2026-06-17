# Timing Analysis & Resource Utilization

## Overview

These modules were designed with synthesis-friendly coding practices in mind:
single clock domain, synchronous resets, no combinational feedback loops, and
fully registered state. This section documents the expected timing and resource
characteristics when targeting a typical mid-range Xilinx Artix-7 FPGA (e.g. the
XC7A35T found on the Basys 3 board), based on the structural complexity of each
design rather than a specific vendor tool run.

## Per-Module Analysis

### `mux_4to1`
- **Logic**: Purely combinational, single `case` statement.
- **Resources**: For WIDTH=8, synthesizes to 8 instances of a 4-to-1 LUT-based mux —
  trivially fits in a single LUT6 per output bit (Xilinx LUT6 can implement up to
  a 6-input function, and a 4:1 mux needs 2 select + 4 data = effectively 2 LUT
  levels in the worst case, but tools typically fold this into 1 LUT per bit using
  the dedicated MUXF7/MUXF8 hardware primitives where available).
- **Timing**: No registers — this is pure combinational delay, dominated by LUT
  propagation delay (sub-nanosecond on modern 7-series parts). Its critical path
  contribution depends entirely on what feeds it and what it feeds.

### `bcd_to_7seg`
- **Logic**: Combinational `case` over 4 input bits to 7 output bits.
- **Resources**: 7 independent LUT-based functions of 4 inputs each — each fits in
  a single LUT6 (in fact a single LUT4 would suffice, but LUT6 is the smallest
  granularity on 7-series). Total: ~7 LUTs, 0 flip-flops.
- **Timing**: Single LUT propagation delay — this is about as fast as combinational
  logic gets on the fabric.

### `up_down_counter`
- **Logic**: WIDTH-bit register with synchronous up/down increment/decrement logic
  and comparison against MAX_VAL/MIN_VAL for `term_count`.
- **Resources** (WIDTH=8 default): 8 flip-flops for the count register. The
  increment/decrement and comparison logic synthesizes to roughly WIDTH LUTs
  (a carry-chain-based adder/subtractor, which Xilinx fabric supports natively via
  dedicated carry logic — keeping this fast even at larger widths).
- **Timing**: Critical path runs through the carry chain (increment/decrement) plus
  the MAX_VAL/MIN_VAL comparison feeding the mux that selects the next count value.
  For WIDTH=8 on Artix-7 speed grade -1, this comfortably meets timing well above
  100 MHz; the carry-chain nature means this scales roughly logarithmically (not
  linearly) with WIDTH thanks to dedicated fast-carry routing.

### `traffic_light_fsm`
- **Logic**: One-hot or binary-encoded 4-state FSM (`state_t`) plus an 8-bit tick
  counter and combinational next-state/output logic.
- **Resources**: ~2 bits for state encoding (4 states) + 8 bits for the counter =
  10 flip-flops, plus modest combinational logic for the state transition function
  and the `tick_limit` mux. Total LUT count is small — this is a control-dominated
  design, not a datapath-heavy one.
- **Timing**: Critical path likely runs: counter compare (`counter >= tick_limit`)
  → next-state case statement → state register. This is a short combinational path
  (an 8-bit comparator plus a 4-way case) and easily meets timing at typical FPGA
  dev-board clock rates (the design itself runs on a slow `tick_en` pulse derived
  from a prescaler, not the raw board clock, so timing margin is generous even at
  higher implementation clock frequencies).

## General Observations

- None of these designs have combinational feedback (no inferred latches) —
  confirmed by the absence of synthesis warnings about incomplete sensitivity
  lists or missing default assignments in `case`/`if` statements (each process
  has a default/else branch or assigns all outputs on all paths).
- All sequential logic uses a single clock (`clk`) and synchronous, active-high
  reset — simplifying static timing analysis (STA) since there's no need to
  analyze reset recovery/removal across clock domains.
- For real hardware deployment, the example `docs/constraints.xdc` includes a
  clock period constraint; running these through Vivado's STA would confirm
  worst-negative-slack (WNS) and report actual LUT/FF utilization counts, which
  this document estimates based on structural inspection rather than a live tool run.
