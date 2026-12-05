# ==============================================================================
# Floorplan Step 1.7.1: Verify PG Mesh (DRC + Special Connectivity + Macro Pins)
# ==============================================================================
# Kiem tra:
#   1. check_drc -> phai dat 0 Viols.
#   2. check_connectivity -nets {VDD VSS} -type special -> xem co:
#        - IMPVFC-96 (unconnected terminal: kiem tra macro co bi thieu nguon khong)
#        - IMPVFC-200 (Special Wires opens: co khe hep nao thieu stripe M4 khong)
#        - IMPVFC-94 (dangling Wire: dau mut followpin o mep Core, an toan dien)
# ==============================================================================

check_drc          -limit 50 -out_file reports/02.2_pg_special_drc.rpt
check_connectivity -nets {VDD VSS} -type special -out_file reports/02.2_pg_special_conn.rpt

set fp [open reports/02.2_pg_special_conn.rpt r]
set lines [split [read $fp] "\n"]
close $fp

set unconn [lsearch -all -inline -glob $lines "*has an unconnected terminal*"]
set opens  [lsearch -all -inline -glob $lines "*special routes with opens*"]
puts "INFO: PG Unconnected terminals = [llength $unconn]"
puts "INFO: PG Special Wire opens    = [llength $opens]"
if {[llength $opens] > 0} {
    puts "WARN: Co khe followpin chua cham stripe M4 (xem 5 dong dau):"
    foreach l [lrange $opens 0 4] { puts "  $l" }
}

catch {gui_fit}
write_db outputs/02.2_pg_special.invs
puts "INFO: Hoan tat Step 1.7.1 (Verify PG Mesh). San sang sang 02.3_place_stdcells.tcl!"
