# ==============================================================================
# SDC Constraints for CAN Bus Random Forest IP Core (top: rf_can_core_top) - v3
# ==============================================================================
# slow.lib time unit = 1 ns:
#   CLK_PERIOD   = 4.000 ns (250 MHz)
#   INPUT_DELAY  = 0.8 ns (20% period)
#   OUTPUT_DELAY = 0.8 ns (20% period)
# ==============================================================================

set CLK_PERIOD   4.000
set INPUT_DELAY  0.8
set OUTPUT_DELAY 0.8

create_clock -name clk -period $CLK_PERIOD [get_ports clk]
set_clock_uncertainty 0.20 [get_clocks clk]
set_clock_transition  0.08 [get_clocks clk]
set_max_transition    0.20 [current_design]

# Asynchronous active-low reset
set_false_path -from [get_ports rst_n]

# Input / Output delays (excluding clock & reset)
set non_clk_inputs [remove_from_collection [all_inputs] [get_ports {clk rst_n}]]
set_input_delay  $INPUT_DELAY  -clock clk $non_clk_inputs
set_output_delay $OUTPUT_DELAY -clock clk [all_outputs]
