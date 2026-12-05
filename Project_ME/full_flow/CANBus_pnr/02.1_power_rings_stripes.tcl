# ==============================================================================
# Step 02.1: Core Power Rings & Power Stripes (Metal4 V + Metal5 H avoids MaxViaStack)
# ==============================================================================

# 1. Core Power Ring (Metal5 horizontal, Metal6 vertical)
add_rings \
    -nets {VDD VSS} \
    -type core_rings \
    -follow core \
    -layer {top Metal5 bottom Metal5 left Metal6 right Metal6} \
    -width 2.0 \
    -spacing 1.5 \
    -offset 1.5

# 2. Power Stripes across Core (Metal4 vertical + Metal5 horizontal)
#    Using Metal4 vertical keeps via stack from Metal1 <= 3 vias (no MaxViaStack)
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

# ---- Checks after Rings & Stripes ----
check_drc -limit 50 -out_file reports/02.1_rings_stripes_drc.rpt

catch {gui_fit}
write_db outputs/02.1_pg_rings_stripes.invs
puts "INFO: Hoan tat Step 02.1 (Core Rings + M4/M5 Stripes + DRC Check)."
