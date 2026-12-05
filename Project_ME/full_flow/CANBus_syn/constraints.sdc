# ==============================================================================
# SDC Constraints for CAN Bus Random Forest IP Core (top: rf_can_core_top)
# ==============================================================================
# slow.lib time unit = 1 ns:
#   CLK_PERIOD   = 10.0 ns (100 MHz)
#   INPUT_DELAY  = 1.0 ns
#   OUTPUT_DELAY = 1.0 ns
# ==============================================================================

set CLK_PERIOD   10.0
set INPUT_DELAY  1.0
set OUTPUT_DELAY 1.0

create_clock -name clk -period $CLK_PERIOD [get_ports clk]
set_clock_uncertainty 0.2 [get_clocks clk]
set_clock_transition  0.1 [get_clocks clk]

# Asynchronous active-low reset
set_false_path -from [get_ports rst_n]

# Input / Output delays (excluding clock & reset)
set non_clk_inputs [remove_from_collection [all_inputs] [get_ports {clk rst_n}]]
set_input_delay  $INPUT_DELAY  -clock clk $non_clk_inputs
set_output_delay $OUTPUT_DELAY -clock clk [all_outputs]
