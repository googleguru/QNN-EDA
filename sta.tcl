# ============================================================================
# OpenSTA Timing Analysis Script for MOS 6502 Microprocessor Core
# Target: SkyWater 130nm PDK (sky130_fd_sc_hd)
# Input:  Synthesized gate-level netlist from Yosys
# ============================================================================

# ----------------------------------------------------------------------------
# Step 1: Read Liberty File
# Load the SkyWater 130nm standard cell library at typical operating
# conditions (TT process, 25°C, 1.80V).
# ----------------------------------------------------------------------------
read_liberty sky130_fd_sc_hd__tt_025C_1v80.lib

# ----------------------------------------------------------------------------
# Step 2: Read Synthesized Gate-Level Netlist
# Load the Yosys-generated gate-level Verilog netlist for analysis.
# ----------------------------------------------------------------------------
read_verilog outputs/synthesis/mos6502_synth.v

# ----------------------------------------------------------------------------
# Step 3: Link Design
# Link the top-level design (mos6502_core) against the loaded libraries.
# This resolves all cell references to their liberty definitions.
# ----------------------------------------------------------------------------
link_design mos6502_core

# ----------------------------------------------------------------------------
# Step 4: Read SDC Timing Constraints
# Apply the clock definitions, I/O delays, and design rule constraints
# from the SDC file.
# ----------------------------------------------------------------------------
read_sdc constraints.sdc

# ----------------------------------------------------------------------------
# Step 5: Setup (Max-Path) Timing Analysis
# Report the worst setup timing paths with full clock network expansion.
# This checks that data arrives before the capturing clock edge minus
# the setup time of the destination register.
# ----------------------------------------------------------------------------
report_checks -path_delay max -format full_clock_expanded > outputs/timing/setup_timing.rpt

# ----------------------------------------------------------------------------
# Step 6: Hold (Min-Path) Timing Analysis
# Report the worst hold timing paths with full clock network expansion.
# This checks that data is stable long enough after the clock edge to
# satisfy the hold time requirement of the destination register.
# ----------------------------------------------------------------------------
report_checks -path_delay min -format full_clock_expanded > outputs/timing/hold_timing.rpt

# ----------------------------------------------------------------------------
# Step 7: Total Negative Slack (TNS)
# Report the sum of all negative slack across all timing endpoints.
# A TNS of 0.0 indicates all paths meet timing.
# ----------------------------------------------------------------------------
report_tns > outputs/timing/tns.rpt

# ----------------------------------------------------------------------------
# Step 8: Worst Negative Slack (WNS)
# Report the single worst slack value across all timing endpoints.
# A positive WNS indicates all paths meet timing with margin.
# ----------------------------------------------------------------------------
report_wns > outputs/timing/wns.rpt

# ----------------------------------------------------------------------------
# Step 9: Power Analysis
# Report estimated power consumption breakdown (switching, internal,
# leakage) based on the mapped standard cells.
# ----------------------------------------------------------------------------
report_power > outputs/timing/power.rpt

# ----------------------------------------------------------------------------
# Step 10: Area Report
# Report the total design area based on standard cell footprints from
# the liberty file.
# ----------------------------------------------------------------------------
report_design_area > outputs/timing/area.rpt

# ----------------------------------------------------------------------------
# Step 11: Print Slack Summary to Console
# Display a quick pass/fail summary of the timing analysis results.
# ----------------------------------------------------------------------------
puts "============================================================================"
puts " MOS 6502 Core - Static Timing Analysis Summary"
puts "============================================================================"
puts ""
puts "Setup (Max-Path) Analysis:"
report_wns
puts ""
puts "Hold (Min-Path) Analysis:"
report_checks -path_delay min -fields {slack}
puts ""
puts "Total Negative Slack (TNS):"
report_tns
puts ""
puts "============================================================================"
puts " Analysis complete. Detailed reports written to outputs/timing/"
puts "============================================================================"

# ----------------------------------------------------------------------------
# Step 12: Clean Exit
# ----------------------------------------------------------------------------
exit
