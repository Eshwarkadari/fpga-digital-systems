# FPGA-Based Digital Systems Design

VHDL implementations of finite state machines (FSMs), counters, and multiplexers, targeting Xilinx FPGAs. Includes self-checking testbenches for simulation-based verification, synthesis-friendly coding style, and notes on timing/resource analysis.

## Modules

| Module | Description |
|---|---|
| `traffic_light_fsm.vhd` | Moore FSM controlling a 3-state traffic light (Red → Green → Yellow → Red) with a pedestrian-request input |
| `up_down_counter.vhd` | Parameterizable up/down counter with synchronous reset, enable, and terminal-count output |
| `mux_4to1.vhd` | Behavioral 4-to-1 multiplexer, generic-width, used as a building block in the datapath |
| `bcd_to_7seg.vhd` | Combinational BCD-to-7-segment decoder (bonus: demonstrates `case` statement synthesis) |

## Project Structure

```
fpga-digital-systems/
├── hdl/
│   ├── src/
│   │   ├── traffic_light_fsm.vhd
│   │   ├── up_down_counter.vhd
│   │   ├── mux_4to1.vhd
│   │   └── bcd_to_7seg.vhd
│   └── testbench/
│       ├── tb_traffic_light_fsm.vhd
│       ├── tb_up_down_counter.vhd
│       ├── tb_mux_4to1.vhd
│       └── tb_bcd_to_7seg.vhd
├── docs/
│   ├── fsm_state_diagram.md
│   ├── timing_analysis.md
│   └── constraints.xdc          # Example Xilinx timing/pin constraints
└── run_simulations.sh            # GHDL-based simulation runner
```

## Simulation (GHDL + Open Source Toolchain)

This project uses [GHDL](https://github.com/ghdl/ghdl) for simulation, which is free
and scriptable (useful for CI), in addition to Xilinx Vivado/ISE for synthesis on
real hardware.

```bash
chmod +x run_simulations.sh
./run_simulations.sh
```

Each testbench is self-checking: it asserts expected vs. actual outputs and reports
`PASS`/`FAIL` per test case, with a final summary — no manual waveform inspection
required to confirm correctness (though waveforms can still be dumped for debugging).

## Synthesis (Xilinx Vivado)

1. Create a new RTL project in Vivado targeting your board (e.g. Basys 3, Artix-7)
2. Add all files under `hdl/src/` as design sources
3. Add `docs/constraints.xdc` as a constraints file (edit pin assignments for your board)
4. Run Synthesis → Implementation → Generate Bitstream

## Skills Demonstrated

- VHDL RTL design: FSMs (Moore/Mealy), counters, multiplexers, combinational decoders
- Synthesizable coding style (avoiding latches, proper clocking/reset discipline)
- Self-checking testbenches and simulation-based verification (GHDL)
- Timing analysis and resource utilization awareness
- BSP/hardware abstraction understanding — how RTL maps to FPGA fabric (LUTs, FFs, BRAM)
- System-level constraints (pin assignment, clock domains) via XDC constraints
