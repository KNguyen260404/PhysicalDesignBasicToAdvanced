# ==============================================================================
# Step 04: Filler Insertion, DRC/Connectivity Check & GDS/Netlist Export
# (Innovus Stylus Common UI)
# ==============================================================================

set DESIGN rf_can_core_top
set LIBS   /home/thangdtc.23ce/pd_me/LIBS

# 1. Insert Filler Cells
set filler_cells [get_db [get_db base_cells FILL*] .name]
if {[llength $filler_cells] > 0} {
    add_fillers -base_cells $filler_cells -prefix FILL
} else {
    puts "WARN: Khong tim thay cell FILL* trong thu vien, bo qua add_fillers."
}

# 2. Check DRC & Connectivity
check_drc          -out_file reports/04_check_drc.rpt
check_connectivity -out_file reports/04_check_connectivity.rpt

# 3. Export Post-PnR Netlist, SDC, and SPEF
write_netlist outputs/${DESIGN}_pnr.v
write_netlist -phys -include_pg outputs/${DESIGN}_pnr_lvs.v
write_sdc outputs/${DESIGN}_pnr.sdc

# 4. Export GDSII
set GDS_MAP [glob -nocomplain $LIBS/gsclib045/*/*.map $LIBS/gsclib045/*.map]
set STD_GDS [glob -nocomplain $LIBS/gsclib045/*/*.gds* $LIBS/gsclib045/*.gds*]

if {[llength $GDS_MAP] > 0 && [llength $STD_GDS] > 0} {
    write_stream outputs/${DESIGN}.gds \
        -map_file [lindex $GDS_MAP 0] \
        -merge $STD_GDS \
        -unit 1000 \
        -mode all
} else {
    puts "WARN: Chua tim thay gds2 map/stdcell GDS tu dong, xuat GDS co ban khong merge."
    write_stream outputs/${DESIGN}.gds -unit 1000 -mode all
}

catch {gui_fit}
write_db outputs/04_final.invs
puts "INFO: Hoan tat Step 04. Kiem tra reports/04_check_drc.rpt va outputs/${DESIGN}.gds"
