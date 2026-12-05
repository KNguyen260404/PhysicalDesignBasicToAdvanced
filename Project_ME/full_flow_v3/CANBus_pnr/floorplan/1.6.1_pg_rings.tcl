# ==============================================================================
# Floorplan Step 1.6.1: Create Core Power Ring (Metal5 H + Metal6 V)
# ==============================================================================

add_rings \
    -nets {VDD VSS} \
    -type core_rings \
    -follow core \
    -layer {top Metal5 bottom Metal5 left Metal6 right Metal6} \
    -width 2.0 \
    -spacing 1.5 \
    -offset 1.5

check_drc -limit 50 -out_file reports/fp_1.6.1_rings_drc.rpt
write_db outputs/fp_1.6.1_rings.invs
puts "INFO: Hoan tat Step 1.6.1 (Core Power Ring)."
