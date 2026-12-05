# ==============================================================================
# Placement Step 2.5.1: Additional Operations (Tie-High / Tie-Low Cells)
# (Covers: Step 7.1 Tie Cell Insertion, 7.2 Scan Chain, 7.3 HFNS note)
# ==============================================================================
# Ghi chu:
#   - HFNS (Reset/Enable buffer tree) da duoc opt_design -pre_cts xu ly tu dong.
#   - Scan Chain Reordering ap dung neu netlist co DFT scan chain.
#   - Tie-Hi/Tie-Lo giup noi cac net hang so 1'b1 / 1'b0 an toan thay vi noi thang VDD/VSS.
# ==============================================================================

set tie_cells [get_db [get_db base_cells TIE*] .name]
if {[llength $tie_cells] > 0} {
    puts "INFO: Tim thay Tie cells: $tie_cells"
    set_db add_tieoffs_cells $tie_cells
    set_db add_tieoffs_max_fanout 8
    add_tieoffs -prefix TIE
    place_detail
} else {
    puts "WARN: Khong tim thay cell TIE* trong thu vien, bo qua add_tieoffs."
}

write_db outputs/place_2.5.1_tie.invs
puts "INFO: Hoan tat Step 2.5.1 (Tie Cell Insertion)."
