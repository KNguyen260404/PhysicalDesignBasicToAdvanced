# ==============================================================================
# Synthesis Step 1.1: Design Setup & Read Libraries / Physical LEF / QRC
# (Covers: Step 1.2 Read Libraries, 1.3 Set Library, 1.5 Operating Conditions, 1.6 Params)
# ==============================================================================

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

# Standard Cell Library (1.2V high-speed) + SRAM Macro Timing Library
set SLOW_LIBS [list \
    $LIBS/gsclib045/timing/slow_vdd1v2_basicCells.lib \
    $LIBS/lib/max/MEM1_256X32_slow.lib \
]
set_db library $SLOW_LIBS
puts "INFO: Loaded timing libraries: [get_db libraries]"

# Physical LEF + QRC Tech File (de tinh physical area & global RC interconnect)
set LEFS [list \
    $LIBS/lef/gsclib045.fixed.lef \
    $LIBS/lef/MEM1_256X32.lef \
]
set_db lef_library $LEFS
set_db qrc_tech_file $LIBS/qx/qrcTechFile
puts "INFO: Interconnect mode = [get_db interconnect_mode]"
puts "INFO: Hoan tat Step 1.1 (Setup & Libraries)."
