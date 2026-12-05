# ==============================================================================
# Floorplan Step 1.6.2: Create PG Stripes across Core & 42 SRAMs (M4 V + M5 H)
# ==============================================================================
# Luu y:
#   - Dung Metal4 doc (khong dung M6) de giu via stack tu M1 len M4 <= 3 via
#     -> tranh loi MaxViaStack (Via4/Via5) cua cong nghe 45nm.
#   - Khong dung block_rings quanh 42 macro vi khe giua macro hep de bi MetSpc.
# ==============================================================================

add_stripes \
    -nets {VDD VSS} \
    -layer Metal4 \
    -direction vertical \
    -width 1.2 \
    -spacing 2.0 \
    -set_to_set_distance 60.0 \
    -start_offset 30.0

add_stripes \
    -nets {VDD VSS} \
    -layer Metal5 \
    -direction horizontal \
    -width 1.6 \
    -spacing 2.5 \
    -set_to_set_distance 80.0 \
    -start_offset 30.0

check_drc -limit 50 -out_file reports/fp_1.6.2_stripes_drc.rpt
write_db outputs/fp_1.6.2_stripes.invs
puts "INFO: Hoan tat Step 1.6.2 (M4 Vertical + M5 Horizontal Stripes)."
