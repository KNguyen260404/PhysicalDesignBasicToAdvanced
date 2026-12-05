# ==============================================================================
# Step 00: Init Design (Innovus Stylus Common UI)
# Project : CANBus_pnr (Top: rf_can_core_top, 42 x MEM1_256X32 Macros)
# ==============================================================================

set DESIGN   rf_can_core_top
set PNR_ROOT /home/thangdtc.23ce/full_flow_v2/CANBus_pnr
set SYN_OUT  /home/thangdtc.23ce/full_flow_v2/CANBus_syn/outputs
set LIBS     /home/thangdtc.23ce/pd_me/LIBS

file mkdir $PNR_ROOT/outputs $PNR_ROOT/reports $PNR_ROOT/logs

set_multi_cpu_usage -local_cpu 4
set_db design_process_node 45

# Global Power/Ground Nets BEFORE init_design
set_db init_power_nets  {VDD}
set_db init_ground_nets {VSS}

# Read MMMC, Physical LEFs (gsclib045 + MEM1_256X32), and Gate-Level Netlist
read_mmmc $PNR_ROOT/mmmc_innovus.tcl
read_physical -lef [list \
    $LIBS/lef/gsclib045.fixed.lef \
    $LIBS/lef/MEM1_256X32.lef \
]
read_netlist $SYN_OUT/${DESIGN}.vg -top $DESIGN

init_design

set macros [get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}]
puts "INFO: Total Macros found = [llength $macros]"
foreach m $macros {
    puts "  Macro: [get_db $m .name] ([get_db $m .base_cell.name])"
}

catch {gui_fit}
write_db outputs/00_init.invs
puts "INFO: Hoan tat Step 00 (init_design)."
