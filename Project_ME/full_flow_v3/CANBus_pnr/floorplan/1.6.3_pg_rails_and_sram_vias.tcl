# ==============================================================================
# Floorplan Step 1.6.3: PG Rails (Metal1 Followpins) & SRAM Via Connections
# ==============================================================================
# Luu y quan trong:
#   - Gan lai global net VDD/VSS cho toan bo macro + stdcell.
#   - Chay core_pin voi -core_pin_target {none} de followpin KHONG dam xuyen
#     vao bung macro gay loi Metal1/Metal2 MetSpc.
#   - Dung update_power_vias tha via thang dung tu stripe Metal4 xuong:
#       + Metal1 followpin (stdcell)
#       + Metal1/Metal2 PG bar cua 42 macro MEM1_256X32
# ==============================================================================

connect_global_net VDD -type pg_pin -pin_base_name VDD -inst_base_name *
connect_global_net VSS -type pg_pin -pin_base_name VSS -inst_base_name *

route_special \
    -connect {core_pin} \
    -nets {VDD VSS} \
    -core_pin_target {none} \
    -allow_jogging true \
    -allow_layer_change true

update_power_vias \
    -add_vias 1 \
    -nets {VDD VSS} \
    -bottom_layer Metal1 \
    -top_layer Metal5 \
    -orthogonal_only 1

write_db outputs/fp_1.6.3_rails_vias.invs
puts "INFO: Hoan tat Step 1.6.3 (PG Rails + SRAM Via Staple)."
