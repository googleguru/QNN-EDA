#!/usr/bin/env bash
#===============================================================================
#
#  run_verification.sh
#
#  End-to-End Verification Driver for MOS 6502 — SkyWater SKY130 PDK
#
#  Stages:
#    1. Yosys     — RTL synthesis
#    2. Icarus    — Functional simulation
#    3. OpenSTA   — Static timing analysis
#    4. Ngspice   — Analog / clock-buffer simulation
#    5. Magic     — DRC + layout extraction + LVS (via run_drc_lvs.tcl)
#
#  Usage:
#    chmod +x run_verification.sh
#    ./run_verification.sh
#
#===============================================================================
set -euo pipefail

#-------------------------------------------------------------------------------
#  Constants & Colour Codes
#-------------------------------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'   # No Colour

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#-------------------------------------------------------------------------------
#  Status tracking — 0 = pass, non-zero = fail
#-------------------------------------------------------------------------------
STATUS_YOSYS=0
STATUS_SIM=0
STATUS_STA=0
STATUS_NGSPICE=0
STATUS_DRC_LVS=0

#-------------------------------------------------------------------------------
#  Helper: print a section banner
#-------------------------------------------------------------------------------
banner() {
    echo ""
    echo -e "${CYAN}========================================================================${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}========================================================================${NC}"
    echo ""
}

#-------------------------------------------------------------------------------
#  Helper: print pass/fail tag
#-------------------------------------------------------------------------------
tag() {
    if [ "$1" -eq 0 ]; then
        echo -e "  ${GREEN}[PASS]${NC} $2"
    else
        echo -e "  ${RED}[FAIL]${NC} $2"
    fi
}

#===============================================================================
#  Step 0 — Create output directories
#===============================================================================
banner "Step 0: Creating Output Directories"

mkdir -p outputs/synthesis outputs/timing outputs/drc outputs/lvs outputs/sim
echo "  outputs/synthesis/"
echo "  outputs/timing/"
echo "  outputs/drc/"
echo "  outputs/lvs/"
echo "  outputs/sim/"
echo ""
echo "INFO: Directories ready."

#===============================================================================
#  Step 1 — Yosys Synthesis
#===============================================================================
banner "Step 1: Yosys RTL Synthesis"

if command -v yosys &>/dev/null; then
    if yosys -s synth.ys 2>&1 | tee outputs/synthesis/yosys.log; then
        STATUS_YOSYS=0
        echo ""
        echo -e "${GREEN}INFO: Yosys synthesis completed successfully.${NC}"
    else
        STATUS_YOSYS=1
        echo ""
        echo -e "${RED}ERROR: Yosys synthesis failed. See outputs/synthesis/yosys.log${NC}"
    fi
else
    STATUS_YOSYS=1
    echo -e "${YELLOW}WARNING: yosys not found in PATH — skipping synthesis.${NC}"
fi

#===============================================================================
#  Step 2 — Icarus Verilog Functional Simulation
#===============================================================================
banner "Step 2: Icarus Verilog Simulation"

if command -v iverilog &>/dev/null; then
    if iverilog -o outputs/sim/mos6502_sim mos6502_core.v mos6502_tb.v; then
        echo "INFO: Compilation successful — running simulation …"
        if vvp outputs/sim/mos6502_sim 2>&1 | tee outputs/sim/sim.log; then
            STATUS_SIM=0
            echo ""
            echo -e "${GREEN}INFO: Simulation completed successfully.${NC}"
        else
            STATUS_SIM=1
            echo ""
            echo -e "${RED}ERROR: VVP simulation failed. See outputs/sim/sim.log${NC}"
        fi
    else
        STATUS_SIM=1
        echo -e "${RED}ERROR: iverilog compilation failed.${NC}"
    fi
else
    STATUS_SIM=1
    echo -e "${YELLOW}WARNING: iverilog not found in PATH — skipping simulation.${NC}"
fi

#===============================================================================
#  Step 3 — OpenSTA Static Timing Analysis
#===============================================================================
banner "Step 3: OpenSTA Timing Analysis"

if command -v sta &>/dev/null; then
    if sta sta.tcl 2>&1 | tee outputs/timing/sta.log; then
        STATUS_STA=0
        echo ""
        echo -e "${GREEN}INFO: STA completed successfully.${NC}"
    else
        STATUS_STA=1
        echo ""
        echo -e "${RED}ERROR: STA failed. See outputs/timing/sta.log${NC}"
    fi
else
    STATUS_STA=1
    echo -e "${YELLOW}WARNING: sta (OpenSTA) not found in PATH — skipping STA.${NC}"
fi

#===============================================================================
#  Step 4 — Ngspice Analog Simulation
#===============================================================================
banner "Step 4: Ngspice Clock-Buffer Simulation"

if command -v ngspice &>/dev/null; then
    if ngspice -b clk_buffer_sim.sp 2>&1 | tee outputs/sim/ngspice.log; then
        STATUS_NGSPICE=0
        echo ""
        echo -e "${GREEN}INFO: Ngspice simulation completed successfully.${NC}"
    else
        STATUS_NGSPICE=1
        echo ""
        echo -e "${RED}ERROR: Ngspice failed. See outputs/sim/ngspice.log${NC}"
    fi
else
    STATUS_NGSPICE=1
    echo -e "${YELLOW}WARNING: ngspice not found in PATH — skipping Ngspice.${NC}"
fi

#===============================================================================
#  Step 5 — Magic DRC + Layout Extraction + LVS
#===============================================================================
banner "Step 5: Magic DRC / Extraction / LVS"

if command -v magic &>/dev/null; then
    if magic -dnull -noconsole -T sky130A run_drc_lvs.tcl 2>&1 | tee outputs/drc/magic.log; then
        STATUS_DRC_LVS=0
        echo ""
        echo -e "${GREEN}INFO: Magic DRC/LVS flow completed.${NC}"

        # Quick DRC pass/fail parse
        if [ -f "outputs/drc/drc_report.txt" ]; then
            if grep -q "DRC CLEAN" outputs/drc/drc_report.txt; then
                echo -e "  DRC : ${GREEN}CLEAN${NC}"
            else
                echo -e "  DRC : ${RED}VIOLATIONS FOUND${NC}"
                STATUS_DRC_LVS=1
            fi
        fi

        # Quick LVS pass/fail parse
        if [ -f "outputs/lvs/lvs_report.txt" ]; then
            if grep -q "Circuits match uniquely" outputs/lvs/lvs_report.txt; then
                echo -e "  LVS : ${GREEN}MATCH${NC}"
            else
                echo -e "  LVS : ${RED}MISMATCH${NC}"
                STATUS_DRC_LVS=1
            fi
        fi
    else
        STATUS_DRC_LVS=1
        echo ""
        echo -e "${RED}ERROR: Magic DRC/LVS failed. See outputs/drc/magic.log${NC}"
    fi
else
    STATUS_DRC_LVS=1
    echo -e "${YELLOW}WARNING: magic not found in PATH — skipping DRC/LVS.${NC}"
fi

#===============================================================================
#  Final Summary
#===============================================================================
echo ""
echo -e "${BOLD}========================================================================${NC}"
echo -e "${BOLD}  VERIFICATION SUMMARY — MOS 6502 Core (SkyWater SKY130)${NC}"
echo -e "${BOLD}========================================================================${NC}"
echo ""

tag $STATUS_YOSYS   "Yosys Synthesis        → outputs/synthesis/yosys.log"
tag $STATUS_SIM     "Icarus Verilog Sim     → outputs/sim/sim.log"
tag $STATUS_STA     "OpenSTA Timing         → outputs/timing/sta.log"
tag $STATUS_NGSPICE "Ngspice Analog Sim     → outputs/sim/ngspice.log"
tag $STATUS_DRC_LVS "Magic DRC / Netgen LVS → outputs/drc/ & outputs/lvs/"

echo ""

# Compute overall result
OVERALL=$((STATUS_YOSYS + STATUS_SIM + STATUS_STA + STATUS_NGSPICE + STATUS_DRC_LVS))

if [ "$OVERALL" -eq 0 ]; then
    echo -e "  ${GREEN}${BOLD}*** ALL STAGES PASSED ***${NC}"
else
    echo -e "  ${RED}${BOLD}*** $OVERALL STAGE(S) FAILED — review logs above ***${NC}"
fi

echo ""
echo -e "${BOLD}========================================================================${NC}"
echo -e "${BOLD}  Verification Complete — $(date '+%Y-%m-%d %H:%M:%S')${NC}"
echo -e "${BOLD}========================================================================${NC}"
echo ""

exit $OVERALL
