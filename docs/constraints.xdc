## constraints.xdc - Example Xilinx timing & pin constraints
## Target board: Digilent Basys 3 (Xilinx Artix-7 XC7A35T-1CPG236C)
## Edit pin LOC assignments to match your actual board's reference manual.

## ---------------------------------------------------------------
## Clock — 100 MHz onboard oscillator
## ---------------------------------------------------------------
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk -waveform {0.000 5.000} [get_ports clk]

## ---------------------------------------------------------------
## Reset — active-high push button (synchronous reset, debounced
## externally or via a simple synchronizer if used directly from a
## mechanical switch)
## ---------------------------------------------------------------
set_property PACKAGE_PIN U18 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

## ---------------------------------------------------------------
## traffic_light_fsm — example pin mapping
## ---------------------------------------------------------------
# set_property PACKAGE_PIN U16 [get_ports red_o]
# set_property PACKAGE_PIN E19 [get_ports yellow_o]
# set_property PACKAGE_PIN U19 [get_ports green_o]
# set_property PACKAGE_PIN V19 [get_ports walk_o]
# set_property PACKAGE_PIN W18 [get_ports ped_req]
# set_property IOSTANDARD LVCMOS33 [get_ports {red_o yellow_o green_o walk_o ped_req}]

## ---------------------------------------------------------------
## bcd_to_7seg — example mapping to Basys 3's onboard 7-segment display
## (single digit shown here; production design would mux all 4 digits)
## ---------------------------------------------------------------
# set_property PACKAGE_PIN W7  [get_ports {seg_o[0]}]
# set_property PACKAGE_PIN W6  [get_ports {seg_o[1]}]
# set_property PACKAGE_PIN U8  [get_ports {seg_o[2]}]
# set_property PACKAGE_PIN V8  [get_ports {seg_o[3]}]
# set_property PACKAGE_PIN U5  [get_ports {seg_o[4]}]
# set_property PACKAGE_PIN V5  [get_ports {seg_o[5]}]
# set_property PACKAGE_PIN U7  [get_ports {seg_o[6]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {seg_o[*]}]

## ---------------------------------------------------------------
## up_down_counter — example mapping to onboard slide switches (input)
## and LEDs (output, lower 8 bits of count_o)
## ---------------------------------------------------------------
# set_property PACKAGE_PIN V17 [get_ports enable]
# set_property PACKAGE_PIN V16 [get_ports up_down]
# set_property IOSTANDARD LVCMOS33 [get_ports {enable up_down}]
# set_property PACKAGE_PIN U16 [get_ports {count_o[0]}]
# set_property PACKAGE_PIN E19 [get_ports {count_o[1]}]
# ... (continue for remaining bits per board reference manual)

## ---------------------------------------------------------------
## Timing exceptions
## ---------------------------------------------------------------
## Reset is asynchronous to the design's perspective only in the sense that
## it's driven by a mechanical switch; treat the switch->FF path as a false
## path for setup/hold purposes since it's resynchronized internally if needed.
# set_false_path -from [get_ports reset]
