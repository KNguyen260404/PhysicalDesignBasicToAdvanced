# ==============================================================================
# Floorplan Step 1.4.1: Place I/O Ports (TOP Metal2 + RIGHT Metal3)
# ==============================================================================
# Nguyen tac:
#   - Gom nhom port theo chuc nang (clk/rst/wt/valid_in o TOP; data/outputs o RIGHT)
#   - Khong de pin cheo goc hoac unplaced
# ==============================================================================

set_db assign_pins_edit_in_batch true

set top_pins [concat \
    [get_db ports clk] \
    [get_db ports rst_n] \
    [get_db ports wt_wr_en] \
    [lsort [get_db ports wt_tree_id*]] \
    [lsort [get_db ports wt_addr*]] \
    [lsort [get_db ports wt_data*]] \
    [get_db ports valid_in] \
    [lsort [get_db ports timestamp_us*]] \
]
edit_pin -pin [get_db $top_pins .name] -side TOP -layer Metal2 -spread_type side -fixed_pin 1

set right_pins [concat \
    [lsort [get_db ports arbitration_id*]] \
    [lsort [get_db ports raw_data_length*]] \
    [lsort [get_db ports data_byte0*]] \
    [lsort [get_db ports data_byte1*]] \
    [lsort [get_db ports data_byte2*]] \
    [lsort [get_db ports data_byte3*]] \
    [lsort [get_db ports data_byte4*]] \
    [lsort [get_db ports data_byte5*]] \
    [lsort [get_db ports data_byte6*]] \
    [lsort [get_db ports data_byte7*]] \
    [get_db ports ready] \
    [get_db ports busy] \
    [get_db ports done] \
    [get_db ports is_attack] \
    [lsort [get_db ports attack_votes*]] \
    [lsort [get_db ports normal_votes*]] \
    [get_db ports error] \
    [lsort [get_db ports *_debug*]] \
]
edit_pin -pin [get_db $right_pins .name] -side RIGHT -layer Metal3 -spread_type side -fixed_pin 1

set_db assign_pins_edit_in_batch false

set rem [get_db ports -if {.place_status == unplaced}]
if {[llength $rem] > 0} {
    assign_io_pins -pins [get_db $rem .name]
}

puts "INFO: Unplaced IO ports = [llength [get_db ports -if {.place_status == unplaced}]]"
check_drc -limit 50 -out_file reports/fp_1.4.1_io_drc.rpt

catch {gui_fit}
write_db outputs/fp_1.4.1_io_pins.invs
puts "INFO: Hoan tat Step 1.4.1 (Place IO Ports on TOP & RIGHT)."
