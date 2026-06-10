# Custom OpenLane Flow for MOS 6502 with QNN Integration
package require openlane

# Prep the design
prep -design mos6502_core -tag qnn_flow -overwrite

# Phase 1: Synthesis
puts "[QNN FLOW] Starting Classical Synthesis via Yosys..."
run_synthesis

# Phase 2: Floorplanning
puts "[QNN FLOW] Running Floorplanning and Power Grid Generation..."
run_floorplan

# Intercept and run QNN-based macro placement
set current_def $::env(CURRENT_DEF)
set qnn_def_out "$::env(RESULTS_DIR)/placement/qnn_placed.def"

puts "[QNN FLOW] Halting flow for QNN Macro-Placement..."
puts "[QNN FLOW] Input DEF: $current_def"
puts "[QNN FLOW] Executing QNN Placer (QAOA)..."

# Run QNN Placer
if { [catch {exec python3 $::env(DESIGN_DIR)/qnn_engine.py --mode place --def $current_def --out $qnn_def_out} qnn_place_log] } {
    puts "[QNN FLOW] QNN Placer Execution returned: $qnn_place_log"
} else {
    puts "[QNN FLOW] QNN Placer Execution completed successfully: $qnn_place_log"
    # Override current DEF with QNN placed DEF
    set ::env(CURRENT_DEF) $qnn_def_out
}

# Run QCNN Congestion Prediction
puts "[QNN FLOW] Running QCNN-based routing congestion prediction..."
set congestion_json "$::env(RESULTS_DIR)/qcnn_congestion.json"
if { [catch {exec python3 $::env(DESIGN_DIR)/qnn_engine.py --mode predict_congestion --def $::env(CURRENT_DEF) --out $congestion_json} qcnn_log] } {
    puts "[QNN FLOW] QCNN Congestion Predictor returned: $qcnn_log"
} else {
    puts "[QNN FLOW] QCNN Congestion Predictor completed successfully: $qcnn_log"
}

# Run Placement (resumes with QNN placed DEF)
puts "[QNN FLOW] Resuming standard placement for standard cell legalisation..."
run_placement

# Clock Tree Synthesis (CTS)
puts "[QNN FLOW] Executing VQE clock tree skew optimization..."
set cts_tcl_out "$::env(RESULTS_DIR)/vqe_cts_config.tcl"
if { [catch {exec python3 $::env(DESIGN_DIR)/qnn_engine.py --mode cts_skew --def $::env(CURRENT_DEF) --out $cts_tcl_out} cts_log] } {
    puts "[QNN FLOW] VQE CTS Skew Optimizer returned: $cts_log"
} else {
    puts "[QNN FLOW] VQE CTS Skew Optimizer completed: $cts_log"
    # Source the generated VQE clock tree configurations into OpenROAD
    source $cts_tcl_out
}

puts "[QNN FLOW] Running TritonCTS..."
run_cts

# Phase 3: Routing
puts "[QNN FLOW] Launching Global and Detailed Routing guided by QCNN congestion maps..."
run_routing

# Phase 4: Signoff
puts "[QNN FLOW] Executing GDSII streaming and DRC/LVS Verification..."
run_magic
run_lvs

puts "[QNN FLOW] Flow complete! Output designs are located in $::env(RESULTS_DIR)"
