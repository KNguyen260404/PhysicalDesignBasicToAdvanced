# ==============================================================================
# Step 02.2: Special Route (Global Nets, Macro Via Staple & Stdcell Followpins)
# ==============================================================================

# 0. Ensure all stdcell & macro PG pins (VDD/VSS) are bound to global nets
connect_global_net VDD -type pg_pin -pin_base_name VDD -inst_base_name *
connect_global_net VSS -type pg_pin -pin_base_name VSS -inst_base_name *

# 1. Connect stdcell core_pins along existing Rows only (do not extend into macros)
route_special \
    -connect {core_pin} \
    -nets {VDD VSS} \
    -core_pin_target {none} \
    -allow_jogging true \
    -allow_layer_change true

# 2. Drop stacked vias at orthogonal crossings from Metal4 stripes down to
#    Metal1 followpins and Metal1/Metal2 MEM1_256X32 PG bars (0 DRC)
update_power_vias \
    -add_vias 1 \
    -nets {VDD VSS} \
    -bottom_layer Metal1 \
    -top_layer Metal4 \
    -orthogonal_only 1

# ---- Checks after Special Route ----
check_drc          -limit 50 -out_file reports/02.2_pg_special_drc.rpt
check_connectivity -nets {VDD VSS} -type special -out_file reports/02.2_pg_special_conn.rpt

catch {gui_fit}
write_db outputs/02.2_pg_special.invs
puts "INFO: Hoan tat Step 02.2 (Special Route + PG DRC & Connectivity Checks)."
