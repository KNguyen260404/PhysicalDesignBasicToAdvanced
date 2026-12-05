# ==============================================================================
# SDC Constraints for CAN Bus Random Forest IP Core (top: rf_can_core_top) - v2
# ==============================================================================
# slow.lib time unit = 1 ns:
#   CLK_PERIOD   = 6.667 ns (150 MHz)
#   INPUT_DELAY  = 1.3 ns (~20% period)
#   OUTPUT_DELAY = 1.3 ns (~20% period)
# ==============================================================================

set CLK_PERIOD   6.667
set INPUT_DELAY  1.3
set OUTPUT_DELAY 1.3

create_clock -name clk -period $CLK_PERIOD [get_ports clk]
set_clock_uncertainty 0.25 [get_clocks clk]
set_clock_transition  0.10 [get_clocks clk]
set_max_transition    0.25 [current_design]

# Asynchronous active-low reset
set_false_path -from [get_ports rst_n]

# Input / Output delays (excluding clock & reset)
set non_clk_inputs [remove_from_collection [all_inputs] [get_ports {clk rst_n}]]
set_input_delay  $INPUT_DELAY  -clock clk $non_clk_inputs
set_output_delay $OUTPUT_DELAY -clock clk [all_outputs]
