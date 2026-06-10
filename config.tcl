# Design Configuration for MOS 6502 Core
# Target PDK: ASAP7 (7nm Predictive PDK)

set ::env(DESIGN_NAME) "mos6502_core"

# Verilog RTL Sources
set ::env(VERILOG_FILES) [glob $::env(DESIGN_DIR)/mos6502_core.v]

# Clock and Timing Constraints
set ::env(CLOCK_PORT) "clk"
set ::env(CLOCK_PERIOD) "2.000"; # 500 MHz Target Frequency
set ::env(CLOCK_NET) $::env(CLOCK_PORT)

# Floorplanning Configuration
set ::env(FP_SIZING) "relative"
set ::env(FP_CORE_UTIL) 35; # 35% core utilization to allow macro and buffer space
set ::env(FP_ASPECT_RATIO) 1.0
set ::env(FP_PDN_AUTO_SHAPE) 1
set ::env(FP_PIN_ORDER_CFG) $::env(DESIGN_DIR)/pin_order.cfg

# Power Distribution Network (PDN) configuration
set ::env(VDD_NETS) [list "VDD"]
set ::env(GND_NETS) [list "VSS"]

# Placement Configuration
set ::env(PL_TARGET_DENSITY) 0.45; # Targeted standard cell placement density

# CTS Configuration
set ::env(CLOCK_TREE_SYNTH) 1
set ::env(CTS_TARGET_SKEW) 0.05; # 50ps targeted clock skew

# Routing Configuration
set ::env(GLB_RT_MAXLAYER) 7; # ASAP7 metal stack layer limit (M1-M7)
set ::env(RT_MAX_LAYER) "Metal7"

# Signoff & Verification Configuration
set ::env(MAGIC_DRC_USE_GDS) 1
set ::env(LVS_INSERT_POWER_PINS) 1
set ::env(QUIT_ON_LVS_ERROR) 1
set ::env(QUIT_ON_DRC_ERROR) 1
