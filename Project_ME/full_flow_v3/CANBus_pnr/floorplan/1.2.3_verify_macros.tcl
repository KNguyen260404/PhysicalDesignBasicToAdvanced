# ==============================================================================
# Floorplan Step 1.2.3: Verify Macro Placement (Overlap, Fixed, Boundary)
# ==============================================================================

set macros [get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}]
set n_fixed [llength [get_db $macros -if {.place_status == fixed}]]
puts "INFO: Fixed macros = $n_fixed / [llength $macros]"

check_floorplan
check_place
puts "INFO: Hoan tat Step 1.2.3 (Verify Macros)."
