# ==============================================================================
# Master Script: Run Full Placement Flow (Steps 2.1.1 -> 2.6.1)
# Usage inside innovus -stylus (tu thu muc CANBus_pnr):
#   source placement/run_placement_all.tcl
# ==============================================================================

source placement/2.1.1_pre_place_checks.tcl
source placement/2.2.1_global_placement.tcl
source placement/2.3.1_prects_optimization.tcl
source placement/2.4.1_legalize_and_detail_place.tcl
source placement/2.5.1_additional_tie_cells.tcl
source placement/2.6.1_verify_placement.tcl

puts "INFO: === HOAN TAT TOAN BO PLACEMENT FLOW (2.1.1 -> 2.6.1) ==="
