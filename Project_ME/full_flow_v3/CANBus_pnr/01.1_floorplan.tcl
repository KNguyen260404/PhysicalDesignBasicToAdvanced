# ==============================================================================
# Step 01.1: Create Floorplan & Global Power Nets (Innovus Stylus Common UI)
# ==============================================================================

create_floorplan \
    -core_margins_by die \
    -core_size {1800.0 1550.0 25.0 25.0 25.0 25.0}

connect_global_net VDD -type pgpin -pin VDD -inst_base_name *
connect_global_net VSS -type pgpin -pin VSS -inst_base_name *
connect_global_net VDD -type tiehi -inst_base_name *
connect_global_net VSS -type tielo -inst_base_name *

catch {gui_fit}
write_db outputs/01.1_floorplan.invs
puts "INFO: Hoan tat Step 01.1 (create_floorplan + connect_global_net)."
