# ==============================================================================
# Master Script: Run Full Floorplan Flow (Steps 1.1.1 -> 1.7.1)
# Usage inside innovus -stylus (tu thu muc CANBus_pnr):
#   source floorplan/run_floorplan_all.tcl
# ==============================================================================

source floorplan/1.1.1_design_type_and_shape.tcl
source floorplan/1.1.2_check_utilization.tcl

source floorplan/1.2.1_find_macros.tcl
source floorplan/1.2.2_place_macros_grid.tcl
source floorplan/1.2.3_verify_macros.tcl

source floorplan/1.3.1_create_rows.tcl
source floorplan/1.3.2_create_tracks.tcl

source floorplan/1.4.1_place_io_ports.tcl
source floorplan/1.5.1_add_endcap_tap.tcl

source floorplan/1.6.1_pg_rings.tcl
source floorplan/1.6.2_pg_stripes_core_sram.tcl
source floorplan/1.6.3_pg_rails_and_sram_vias.tcl
source floorplan/1.7.1_verify_pg.tcl

puts "INFO: === HOAN TAT TOAN BO FLOORPLAN FLOW (1.1.1 -> 1.7.1) ==="
