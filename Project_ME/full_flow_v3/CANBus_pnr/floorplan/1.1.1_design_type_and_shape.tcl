# ==============================================================================
# Floorplan Step 1.1.1: Define Design Type & Die/Core Shape (v3: 1800 x 1550 um)
# ==============================================================================
# Muc dich:
#   - Thiet ke dang Block Design (rf_can_core_top)
#   - Dat kich thuoc Core = 1800 x 1550 um, margin Core-to-Die = 25 um (4 canh)
#   - Gan global power/ground nets (VDD, VSS)
# ==============================================================================

create_floorplan \
    -core_margins_by die \
    -core_size {1800.0 1550.0 25.0 25.0 25.0 25.0}

connect_global_net VDD -type pg_pin -pin_base_name VDD -inst_base_name *
connect_global_net VSS -type pg_pin -pin_base_name VSS -inst_base_name *
connect_global_net VDD -type tiehi -inst_base_name *
connect_global_net VSS -type tielo -inst_base_name *

catch {gui_fit}
write_db outputs/fp_1.1.1_shape.invs
puts "INFO: Hoan tat Step 1.1.1 (Define Shape 1800x1550 + Global Nets)."
