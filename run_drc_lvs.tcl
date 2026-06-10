#!/usr/bin/env wish
#===============================================================================
#
#  run_drc_lvs.tcl
#
#  Comprehensive Magic VLSI DRC and Netgen LVS Script
#  Target: MOS 6502 Processor Core — SkyWater SKY130 (130 nm) PDK
#
#  Usage:
#    magic -dnull -noconsole -T sky130A run_drc_lvs.tcl
#
#  Description:
#    Part 1 — Runs Design Rule Check (DRC) inside Magic, exports a report.
#    Part 2 — Extracts a SPICE netlist and launches Netgen for LVS comparison
#             against the synthesized gate-level Verilog netlist.
#
#  Author : Auto-generated for physical-verification flow
#  Date   : 2026-06-11
#
#===============================================================================

puts "========================================================================"
puts "  MOS 6502 — SkyWater SKY130 Physical Verification Flow"
puts "  DRC  +  Layout Extraction  +  LVS"
puts "========================================================================"
puts ""

#-------------------------------------------------------------------------------
#  Helper: create output directories if they do not exist
#-------------------------------------------------------------------------------
proc ensure_dir {path} {
    if {![file isdirectory $path]} {
        file mkdir $path
        puts "INFO: Created directory — $path"
    }
}

ensure_dir "outputs/drc"
ensure_dir "outputs/lvs"

#===============================================================================
#  PART 1 — MAGIC DRC
#===============================================================================
puts ""
puts "========================================================================"
puts "  PART 1: Design Rule Check (DRC) in Magic"
puts "========================================================================"
puts ""

# ------------------------------------------------------------------
# 1.1  Load the SkyWater 130 nm technology file
# ------------------------------------------------------------------
puts "INFO: Loading SKY130A technology file …"
tech load sky130A

# ------------------------------------------------------------------
# 1.2  Read the GDS-II layout
# ------------------------------------------------------------------
puts "INFO: Reading GDS layout — mos6502_core.gds …"
gds read mos6502_core.gds

# ------------------------------------------------------------------
# 1.3  Flatten the hierarchy for a full-chip DRC
# ------------------------------------------------------------------
puts "INFO: Flattening cell mos6502_core …"
load mos6502_core
flatten mos6502_core_flat
load  mos6502_core_flat

# ------------------------------------------------------------------
# 1.4  Run DRC
# ------------------------------------------------------------------
puts "INFO: Enabling DRC and running full check …"
select top cell
drc on
drc catchup
set drc_count [drc list count total]
puts "INFO: DRC violation count = $drc_count"

# ------------------------------------------------------------------
# 1.5  Export DRC results to a report file
# ------------------------------------------------------------------
puts "INFO: Writing DRC report to outputs/drc/drc_report.txt …"

set drc_fp [open "outputs/drc/drc_report.txt" w]
puts $drc_fp "========================================================================"
puts $drc_fp "  DRC Report — MOS 6502 Core (SkyWater SKY130)"
puts $drc_fp "  Generated: [clock format [clock seconds] -format {%Y-%m-%d %H:%M:%S}]"
puts $drc_fp "========================================================================"
puts $drc_fp ""
puts $drc_fp "Total DRC violations: $drc_count"
puts $drc_fp ""

# Capture per-rule breakdown
puts $drc_fp "--- Per-Rule Breakdown ---"
set drc_why [drc listall why]
foreach {rule_text coords} $drc_why {
    puts $drc_fp "  Rule : $rule_text"
    puts $drc_fp "  Count: [llength $coords]"
    puts $drc_fp "  Locations:"
    foreach coord $coords {
        puts $drc_fp "    $coord"
    }
    puts $drc_fp ""
}

if {$drc_count == 0} {
    puts $drc_fp "RESULT: DRC CLEAN — No violations found."
} else {
    puts $drc_fp "RESULT: DRC FAILED — $drc_count violation(s) found."
}

close $drc_fp
puts "INFO: DRC report written successfully."

#===============================================================================
#  PART 1b — Layout Extraction (SPICE netlist for LVS)
#===============================================================================
puts ""
puts "========================================================================"
puts "  PART 1b: Layout Parasitic / LVS Extraction"
puts "========================================================================"
puts ""

# Switch back to hierarchical cell for extraction
load mos6502_core

puts "INFO: Extracting layout …"
extract all

puts "INFO: Converting .ext to SPICE (LVS mode) …"
ext2spice lvs
ext2spice -o outputs/lvs/mos6502_layout.spice

puts "INFO: Layout SPICE netlist written to outputs/lvs/mos6502_layout.spice"

#===============================================================================
#  PART 2 — NETGEN LVS
#===============================================================================
puts ""
puts "========================================================================"
puts "  PART 2: Layout vs. Schematic (LVS) — Netgen"
puts "========================================================================"
puts ""

# Close Magic's interactive session; we will invoke Netgen externally.
puts "INFO: Launching Netgen LVS comparison …"
puts "       Layout  : outputs/lvs/mos6502_layout.spice  (cell mos6502_core)"
puts "       Schematic: outputs/synthesis/mos6502_synth.v     (cell mos6502_core)"
puts "       Setup   : sky130A_setup.tcl"
puts "       Report  : outputs/lvs/lvs_report.txt"
puts ""

# Build the Netgen command
set netgen_cmd "netgen -batch lvs \
    \"outputs/lvs/mos6502_layout.spice mos6502_core\" \
    \"outputs/synthesis/mos6502_synth.v mos6502_core\" \
    sky130A_setup.tcl \
    outputs/lvs/lvs_report.txt \
    -json"

puts "INFO: Executing — $netgen_cmd"

# Execute Netgen as a sub-process
if {[catch {exec {*}$netgen_cmd} netgen_result]} {
    puts "WARNING: Netgen returned with non-zero exit or error:"
    puts $netgen_result
    set lvs_pass 0
} else {
    puts $netgen_result
    set lvs_pass 1
}

# ------------------------------------------------------------------
# Parse the LVS report for a quick pass/fail summary
# ------------------------------------------------------------------
set lvs_status "UNKNOWN"
if {[file exists "outputs/lvs/lvs_report.txt"]} {
    set lvs_fp [open "outputs/lvs/lvs_report.txt" r]
    set lvs_contents [read $lvs_fp]
    close $lvs_fp

    if {[string match "*Circuits match uniquely*" $lvs_contents]} {
        set lvs_status "PASS"
    } elseif {[string match "*NOT match*" $lvs_contents] ||
              [string match "*mismatch*" $lvs_contents]} {
        set lvs_status "FAIL"
    } else {
        set lvs_status "INCONCLUSIVE"
    }
} else {
    set lvs_status "REPORT_MISSING"
}

#===============================================================================
#  SUMMARY
#===============================================================================
puts ""
puts "========================================================================"
puts "  VERIFICATION SUMMARY"
puts "========================================================================"
puts ""
puts [format "  %-30s : %s" "DRC Violation Count" $drc_count]
if {$drc_count == 0} {
    puts [format "  %-30s : PASS (clean)" "DRC Status"]
} else {
    puts [format "  %-30s : FAIL ($drc_count errors)" "DRC Status"]
}
puts [format "  %-30s : %s" "LVS Status" $lvs_status]
puts ""
puts "  DRC Report : outputs/drc/drc_report.txt"
puts "  LVS Report : outputs/lvs/lvs_report.txt"
puts "  LVS JSON   : outputs/lvs/lvs_report.txt.json"
puts "  Layout SPICE: outputs/lvs/mos6502_layout.spice"
puts ""
puts "========================================================================"
puts "  Physical Verification Complete"
puts "========================================================================"
puts ""

# Exit Magic
quit -noprompt
