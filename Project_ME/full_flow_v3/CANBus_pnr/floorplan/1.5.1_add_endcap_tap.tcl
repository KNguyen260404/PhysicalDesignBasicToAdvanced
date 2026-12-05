# ==============================================================================
# Floorplan Step 1.5.1: Add Physical Cells (Endcap / Tap / Antenna / Filler)
# ==============================================================================
# Ghi chu:
#   - Endcap / WellTap chen o giai doan Floorplan (neu thu vien co).
#   - Antenna cell chen tu dong luc route_design (NanoRoute) neu can.
#   - Filler cell (FILL*) chen o Step 04 SAU KHI placement & routing xong.
# ==============================================================================

set endcap_cells [get_db [get_db base_cells -if {.name == *ENDCAP* || .name == *BOUNDARY*}] .name]
if {[llength $endcap_cells] > 0} {
    set ec [lindex $endcap_cells 0]
    puts "INFO: Chen Endcap cell: $ec"
    set_db add_endcaps_prefix ENDCAP
    add_endcaps -left_edge $ec -right_edge $ec
} else {
    puts "INFO: Thu vien gsclib045 khong co Endcap cell rieng -> bo qua Endcap."
}

set tap_cells [get_db [get_db base_cells -if {.name == *TAP* || .name == *WELLTAP*}] .name]
if {[llength $tap_cells] > 0} {
    set tc [lindex $tap_cells 0]
    puts "INFO: Chen Well-Tap cell: $tc"
    add_well_taps -cell $tc -cell_interval 40.0 -checker_board -prefix WELLTAP
} else {
    puts "INFO: Thu vien gsclib045 da tich hop substrate tap trong stdcell (khong co TAP cell rieng) -> bo qua Tap."
}

set ant_cells [get_db [get_db base_cells -if {.name == *ANTENNA*}] .name]
puts "INFO: Antenna cells trong lib = [llength $ant_cells] ($ant_cells)"
set fill_cells [get_db [get_db base_cells FILL*] .name]
puts "INFO: Filler cells trong lib  = [llength $fill_cells] ($fill_cells) -> se chen o Step 04."

write_db outputs/fp_1.5.1_phys_cells.invs
puts "INFO: Hoan tat Step 1.5.1 (Physical Cells Check/Insert)."
