# ==============================================================================
# Floorplan Step 1.2.1: Identify & Inspect Macros (42 x MEM1_256X32)
# ==============================================================================

set macros [lsort [get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}]]
set n_macros [llength $macros]
puts "INFO: Tim thay $n_macros macro trong thiet ke."

if {$n_macros > 0} {
    set m0 [lindex $macros 0]
    set mw [get_db $m0 .base_cell.bbox.dx]
    set mh [get_db $m0 .base_cell.bbox.dy]
    puts [format "INFO: Macro cell = %s | Kich thuoc = %.3f x %.3f um" [get_db $m0 .base_cell.name] $mw $mh]
    puts "INFO: PG pin layers = [get_db $m0 .base_cell.pg_base_pins.physical_pins.layer_shapes.layer.name -unique]"
}
