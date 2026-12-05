# ==============================================================================
# Step 01.2: Place 42 Macros, Snap Grid, Halo, Split Row & Macro Checks
# ==============================================================================

set macros [lsort [get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}]]
set n_macros [llength $macros]
puts "INFO: Found $n_macros macros."

if {[file exists outputs/floorplan_manual.fp]} {
    puts "INFO: Loading saved manual macro floorplan: outputs/floorplan_manual.fp"
    read_floorplan outputs/floorplan_manual.fp
} elseif {$n_macros > 0} {
    set m0 [lindex $macros 0]
    set mw [get_db $m0 .base_cell.bbox.dx]
    set mh [get_db $m0 .base_cell.bbox.dy]
    set core_llx [get_db current_design .core_bbox.ll.x]
    set core_lly [get_db current_design .core_bbox.ll.y]
    set core_urx [get_db current_design .core_bbox.ur.x]
    set core_ury [get_db current_design .core_bbox.ur.y]

    set gap_x 18.0
    set gap_y 20.0
    set margin_x 18.0
    set margin_y 20.0

    set core_h [expr {$core_ury - $core_lly}]
    set max_rows [expr {int(($core_h - 2.0*$margin_y + $gap_y) / ($mh + $gap_y))}]
    if {$max_rows < 1} { set max_rows 1 }
    set half_cols [expr {int(ceil(double($n_macros) / (2.0 * $max_rows)))}]

    set idx 0
    foreach m $macros {
        set col [expr {$idx / $max_rows}]
        set row [expr {$idx % $max_rows}]
        if {$col < $half_cols} {
            set x [expr {$core_llx + $margin_x + $col * ($mw + $gap_x)}]
            set orient R0
        } else {
            set rcol [expr {$col - $half_cols}]
            set x [expr {$core_urx - $margin_x - $mw - $rcol * ($mw + $gap_x)}]
            set orient MY
        }
        set y [expr {$core_lly + $margin_y + $row * ($mh + $gap_y)}]
        set_db $m .location [list $x $y]
        set_db $m .orient $orient
        set_db $m .place_status fixed
        incr idx
    }
}

set_db $macros .place_status fixed
snap_floorplan -all
create_place_halo -all_blocks -halo_deltas {6.0 6.0 6.0 6.0} -snap_to_site
create_route_halo -all_blocks -space 2.0 -bottom_layer Metal1 -top_layer Metal4
split_row

# ---- Checks after Macro Placement ----
check_floorplan
check_place
puts "INFO: Fixed macros = [llength [get_db $macros -if {.place_status == fixed}]] / $n_macros"

catch {gui_fit}
write_db outputs/01.2_macros.invs
puts "INFO: Hoan tat Step 01.2 (42 Macros + Halo + Split Row + Checks)."
