# ==============================================================================
# Floorplan Step 1.1.2: Compute & Verify Core Utilization
# ==============================================================================
# Cong thuc:
#   Utilization = StdCell Area / (Core Area - Macro Area) * 100%
#   (Hoac Total Cell+Macro Utilization = (StdCell + Macro) / Core Area * 100%)
# ==============================================================================

set core_dx [get_db current_design .core_bbox.dx]
set core_dy [get_db current_design .core_bbox.dy]
set core_area [expr {$core_dx * $core_dy}]

set macro_area 0.0
foreach m [get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}] {
    set macro_area [expr {$macro_area + [get_db $m .area]}]
}

set std_area 0.0
foreach c [get_db insts -if {.base_cell.class != block && .base_cell.name != MEM1_256X32}] {
    set std_area [expr {$std_area + [get_db $c .area]}]
}

set avail_area [expr {$core_area - $macro_area}]
set std_util   [expr {($avail_area > 0) ? (100.0 * $std_area / $avail_area) : 0.0}]
set total_util [expr {($core_area > 0)  ? (100.0 * ($std_area + $macro_area) / $core_area) : 0.0}]

puts [format "INFO: Core Size        = %.2f x %.2f um (Area = %.1f um^2)" $core_dx $core_dy $core_area]
puts [format "INFO: Macro Area (42x) = %.1f um^2" $macro_area]
puts [format "INFO: StdCell Area     = %.1f um^2" $std_area]
puts [format "INFO: StdCell Util     = %.2f%%  (StdCell / (Core - Macro))" $std_util]
puts [format "INFO: Total Chip Util  = %.2f%%  ((StdCell + Macro) / Core)" $total_util]

if {$total_util < 40.0} {
    puts "WARN: Total Util < 40% -> lang phi silicon, co the thu gon shape."
} elseif {$total_util <= 75.0} {
    puts "INFO: Total Util trong nguong tot (40% - 75%)."
} else {
    puts "WARN: Total Util > 75% -> can theo doi sat congestion, timing va IR drop!"
}
