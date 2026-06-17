#!/usr/bin/env bash
#
# run_simulations.sh - Compiles and simulates all testbenches using GHDL.
# Exits non-zero if any testbench fails (suitable for CI).
#
# Requires: GHDL (https://github.com/ghdl/ghdl)
#   Ubuntu/Debian: apt-get install ghdl-mcode
#

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$SCRIPT_DIR/hdl/src"
TB_DIR="$SCRIPT_DIR/hdl/testbench"
WORK_DIR="$SCRIPT_DIR/.sim_work"
STD="--std=08"

mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

echo "============================================================"
echo " FPGA Digital Systems Design — Simulation Runner (GHDL)"
echo "============================================================"

if ! command -v ghdl &> /dev/null; then
    echo "ERROR: ghdl not found. Install with: apt-get install ghdl-mcode"
    exit 1
fi

# Declare module/testbench pairs (module name without .vhd, testbench entity name)
declare -A MODULES=(
    ["mux_4to1"]="tb_mux_4to1"
    ["bcd_to_7seg"]="tb_bcd_to_7seg"
    ["up_down_counter"]="tb_up_down_counter"
    ["traffic_light_fsm"]="tb_traffic_light_fsm"
)

TOTAL=0
FAILED=0

for module in "${!MODULES[@]}"; do
    tb="${MODULES[$module]}"
    TOTAL=$((TOTAL + 1))

    echo ""
    echo "------------------------------------------------------------"
    echo " Module: $module  |  Testbench: $tb"
    echo "------------------------------------------------------------"

    if ! ghdl -a $STD "$SRC_DIR/$module.vhd" 2>&1; then
        echo "  [ANALYZE FAILED] $module.vhd"
        FAILED=$((FAILED + 1))
        continue
    fi

    if ! ghdl -a $STD "$TB_DIR/$tb.vhd" 2>&1; then
        echo "  [ANALYZE FAILED] $tb.vhd"
        FAILED=$((FAILED + 1))
        continue
    fi

    if ! ghdl -e $STD "$tb" 2>&1; then
        echo "  [ELABORATE FAILED] $tb"
        FAILED=$((FAILED + 1))
        continue
    fi

    if ghdl -r $STD "$tb" --stop-time=10us 2>&1; then
        echo "  [SIMULATION OK] $tb"
    else
        echo "  [SIMULATION FAILED] $tb"
        FAILED=$((FAILED + 1))
    fi
done

cd "$SCRIPT_DIR"

echo ""
echo "============================================================"
echo " RESULT: $((TOTAL - FAILED))/$TOTAL testbenches passed"
echo "============================================================"

if [ "$FAILED" -ne 0 ]; then
    exit 1
fi
exit 0
