# ==============================================================================
# Cadence Genus Common UI (23.x) Synthesis Script
# Project : CANBus_syn (Top module: rf_can_core_top)
# SRAM    : 42 x MEM1_256X32 (2 per tree x 21 trees)
#
# Run on server:
#   cd /home/thangdtc.23ce/full_flow_v3/CANBus_syn
#   genus -f run_genus.tcl | tee logs/genus.log
# ==============================================================================

# ------------------------------------------------------------------------------
# 01 / SETUP
# ------------------------------------------------------------------------------
set DESIGN    rf_can_core_top
set PROJ_ROOT /home/thangdtc.23ce/full_flow_v3
set SYN_DIR   $PROJ_ROOT/CANBus_syn
set RTL_DIR   $SYN_DIR/src
set LIBS      /home/thangdtc.23ce/pd_me/LIBS
set SDC       $SYN_DIR/constraints.sdc

file mkdir $SYN_DIR/outputs $SYN_DIR/reports $SYN_DIR/logs

if {![file isdirectory $LIBS]} {
    puts "ERROR: LIBS directory not found: $LIBS"
    exit 1
}

set_db init_hdl_search_path [list . $RTL_DIR]
set_db init_lib_search_path [list . $LIBS]

# ------------------------------------------------------------------------------
# 02 / LIBRARIES & PHYSICAL LEF (gsclib045 + MEM1_256X32)
# ------------------------------------------------------------------------------
set SLOW_LIBS [list \
    $LIBS/gsclib045/timing/slow_vdd1v2_basicCells.lib \
    $LIBS/lib/max/MEM1_256X32_slow.lib \
]
set_db library $SLOW_LIBS
puts "INFO: Loaded libraries: [get_db libraries]"

set LEFS [list \
    $LIBS/lef/gsclib045.fixed.lef \
    $LIBS/lef/MEM1_256X32.lef \
]
set_db lef_library $LEFS
set_db qrc_tech_file $LIBS/qx/qrcTechFile
puts "INFO: Interconnect mode = [get_db interconnect_mode]"

# ------------------------------------------------------------------------------
# 03 / RTL SETUP & READ HDL (with USE_SRAM_MACRO)
# ------------------------------------------------------------------------------
set_db information_level 7
set_db auto_ungroup both
set_db use_scan_seqs_for_non_dft false
set_db hdl_track_filename_row_col true
set_db lp_insert_clock_gating true

set RTL_FILES [list \
    $RTL_DIR/rf_can_pkg.sv \
    $RTL_DIR/rf_node_decoder.sv \
    $RTL_DIR/rf_tree_memory.sv \
    $RTL_DIR/rf_feature_scaler.sv \
    $RTL_DIR/rf_feature_selector.sv \
    $RTL_DIR/rf_threshold_comparator.sv \
    $RTL_DIR/rf_single_tree.sv \
    $RTL_DIR/rf_random_forest_classifier.sv \
    $RTL_DIR/can_frame_preprocessor.sv \
    $RTL_DIR/rf_can_core_top.sv \
]

read_hdl -sv -define USE_SRAM_MACRO $RTL_FILES

# ------------------------------------------------------------------------------
# 04 / ELABORATION & CONSTRAINTS
# ------------------------------------------------------------------------------
elaborate $DESIGN
check_design -unresolved

puts "INFO: Clocks = [get_db clocks .name]"
read_sdc $SDC
puts "INFO: Clocks = [get_db clocks .name], Period = [get_db clocks .period]"
report_timing -lint
create_clock -name clk -period 3.700 [get_ports clk]

# ------------------------------------------------------------------------------
# 05 / SYNTHESIS: Generic -> Map -> Opt
# ------------------------------------------------------------------------------
set_db syn_generic_effort high
syn_generic
report_datapath > $SYN_DIR/reports/generic_datapath.rpt

set_db syn_map_effort high
syn_map
report_timing > $SYN_DIR/reports/map_timing.rpt
report_area   > $SYN_DIR/reports/map_area.rpt
report_power  > $SYN_DIR/reports/map_power.rpt
report_qor    > $SYN_DIR/reports/map_qor.rpt
write_hdl     > $SYN_DIR/outputs/${DESIGN}_mapped.v

set_db tns_opto true
set_db syn_opt_effort high
syn_opt
syn_opt -incremental

# ------------------------------------------------------------------------------
# 06 / FINAL PPA REPORTS
# ------------------------------------------------------------------------------
read_sdc $SDC
report_timing                    > $SYN_DIR/reports/final_timing.rpt
report_area                      > $SYN_DIR/reports/final_area.rpt
report_power                     > $SYN_DIR/reports/final_power.rpt
report_gates                     > $SYN_DIR/reports/final_gates.rpt
report_qor                       > $SYN_DIR/reports/final_qor.rpt
report_constraint -all_violators > $SYN_DIR/reports/violations.rpt
check_design -unresolved

# ------------------------------------------------------------------------------
# 07 / EXPORT FOR INNOVUS (CANBus_pnr) & GATE-LEVEL SIM
# ------------------------------------------------------------------------------
write_hdl > $SYN_DIR/outputs/${DESIGN}.vg
write_sdc > $SYN_DIR/outputs/${DESIGN}.sdc

if {[llength [get_db lef_library]] > 0} {
    write_db -design $DESIGN -common $SYN_DIR/outputs/${DESIGN}_innovus
} else {
    write_db -design $DESIGN $SYN_DIR/outputs/${DESIGN}_genus.db
}

if {[catch {write_sdf > $SYN_DIR/outputs/${DESIGN}.sdf} err]} {
    puts "WARN: write_sdf failed: $err"
}

puts "INFO: Outputs = [glob -nocomplain $SYN_DIR/outputs/*]"
puts "INFO: Reports = [glob -nocomplain $SYN_DIR/reports/*]"
puts "INFO: Genus synthesis finished for $DESIGN."
exit
