# ============================================================================
# SDC Timing Constraints for MOS 6502 Microprocessor Core
# Target: SkyWater 130nm PDK (sky130_fd_sc_hd)
# Clock Frequency: 500 MHz (2.0 ns period)
# ============================================================================

# ----------------------------------------------------------------------------
# Clock Definition
# Define the primary system clock at 500 MHz (2.0 ns period) on the clk port.
# The clock is a 50% duty cycle square wave.
# ----------------------------------------------------------------------------
create_clock -period 2.0 -name sys_clk [get_ports clk]

# ----------------------------------------------------------------------------
# Clock Uncertainty
# Account for jitter, skew, and PLL uncertainty on the system clock.
# A 0.1 ns uncertainty is applied for both setup and hold analysis.
# ----------------------------------------------------------------------------
set_clock_uncertainty 0.1 [get_clocks sys_clk]

# ----------------------------------------------------------------------------
# Clock Transition (Slew)
# Set the clock edge transition time (rise/fall slew) to 0.05 ns.
# This models the clock buffer driving characteristics at the register
# clock pins.
# ----------------------------------------------------------------------------
set_clock_transition 0.05 [get_clocks sys_clk]

# ----------------------------------------------------------------------------
# Input Delays
# Specify the input arrival time relative to the clock edge.
# The reset signal arrives 0.2 ns after the active clock edge, modeling
# the delay from the external reset source through board-level routing
# and input pad buffers.
# ----------------------------------------------------------------------------
set_input_delay -clock sys_clk 0.2 [get_ports reset]

# ----------------------------------------------------------------------------
# Output Delays
# Specify the required output data valid time relative to the clock edge.
# All output ports must be stable 0.3 ns before the next capturing clock
# edge in the downstream device.
# ----------------------------------------------------------------------------
set_output_delay -clock sys_clk 0.3 [all_outputs]

# ----------------------------------------------------------------------------
# Design Rule Constraints
# ----------------------------------------------------------------------------

# Maximum transition time (slew) constraint for all nets in the design.
# Limits signal slew to 0.3 ns to prevent excessive delay and crosstalk.
set_max_transition 0.3 [current_design]

# Maximum fanout constraint for all nets in the design.
# Limits fanout to 10 loads to ensure adequate drive strength and signal
# integrity without excessive buffer insertion.
set_max_fanout 10 [current_design]
