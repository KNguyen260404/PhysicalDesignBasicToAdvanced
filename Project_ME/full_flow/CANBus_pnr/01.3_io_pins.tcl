# ==============================================================================
# Step 01.3: Place All 214 IO Pins on BOTTOM & RIGHT Edges Only (edit_pin)
#            (Matches L-shape Macro Floorplan on TOP & LEFT)
# ==============================================================================

set_db assign_pins_edit_in_batch true

# 1. BOTTOM edge (Metal2 - Vertical): Clock, Reset, Weight Port, valid_in, timestamp_us (114 pins)
set bot_pins [concat \
    [get_db ports clk] \
    [get_db ports rst_n] \
    [get_db ports wt_wr_en] \
    [lsort [get_db ports wt_tree_id*]] \
    [lsort [get_db ports wt_addr*]] \
    [lsort [get_db ports wt_data*]] \
    [get_db ports valid_in] \
    [lsort [get_db ports timestamp_us*]] \
]
edit_pin -pin [get_db $bot_pins .name] -side BOTTOM -layer Metal2 -spread_type side -fixed_pin 1

# 2. RIGHT edge (Metal3 - Horizontal): CAN ID/DLC/Bytes + All Outputs & Debug (100 pins)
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

# Fallback for any remaining unplaced pins (should be 0)
set rem [get_db ports -if {.place_status == unplaced}]
if {[llength $rem] > 0} {
    assign_io_pins -pins [get_db $rem .name]
}

# ---- Checks after IO Pin Placement ----
puts "INFO: Unplaced IO ports = [llength [get_db ports -if {.place_status == unplaced}]]"
check_floorplan
check_drc -limit 50 -out_file reports/01.3_fp_drc.rpt

catch {gui_fit}
write_db outputs/01.3_io_pins.invs
puts "INFO: Hoan tat Step 01.3 (IO Pins on BOTTOM & RIGHT + Checks)."
