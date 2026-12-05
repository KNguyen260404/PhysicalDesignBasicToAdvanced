# ==============================================================================
# Floorplan Step 1.3.1: Create / Split Standard Cell Rows
# ==============================================================================
# Luu y:
#   - create_floorplan da sinh row theo CoreSite (0.19 x 1.71 um cua gsclib045).
#   - split_row cat bo cac doan row nam ben duoi macro + place_halo.
#   - Kiem tra so row va dam bao 0 row chong lan duoi bung macro.
# ==============================================================================

split_row

set all_rows [get_db rows]
puts "INFO: Tong so stdcell rows sau split_row = [llength $all_rows]"
if {[llength $all_rows] > 0} {
    set r0 [lindex $all_rows 0]
    puts "INFO: Site = [get_db $r0 .site.name] | Row height = [get_db $r0 .site.size.y] um"
}

set m0 [lindex [get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}] 0]
if {$m0 ne ""} {
    set ov_rows [llength [get_obj_in_area -areas [get_db $m0 .bbox] -obj_type row]]
    puts "INFO: Rows overlapping macro[0] = $ov_rows (phai la 0)"
}

write_db outputs/fp_1.3.1_rows.invs
puts "INFO: Hoan tat Step 1.3.1 (Split & Verify Stdcell Rows)."
