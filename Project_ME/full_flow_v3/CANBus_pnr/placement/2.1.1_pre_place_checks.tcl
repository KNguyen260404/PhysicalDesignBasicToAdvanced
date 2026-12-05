# ==============================================================================
# Placement Step 2.1.1: Pre-Placement Preparation & Timing Baseline
# (Covers: Step 1.1 Database Check, 1.2 Floorplan Check, 1.3 Phys Cells, 1.4 Baseline)
# ==============================================================================

puts "INFO: --- 1.1 Design Database & Constraints Check ---"
check_design -type place
check_timing -verbose > reports/place_2.1_check_timing.rpt

puts "INFO: --- 1.2 Floorplan & Macro Fixed Check ---"
check_floorplan
set macros [get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}]
puts "INFO: Fixed macros = [llength [get_db $macros -if {.place_status == fixed}]] / [llength $macros]"
puts "INFO: Unplaced IO  = [llength [get_db ports -if {.place_status == unplaced}]]"

puts "INFO: --- 1.4 Pre-Place Timing Baseline ---"
time_design -pre_place -report_prefix place_2.1_preplace -report_dir reports

write_db outputs/place_2.1.1_prep.invs
puts "INFO: Hoan tat Step 2.1.1 (Pre-Placement Preparation)."
