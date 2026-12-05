# ==============================================================================
# MMMC Configuration for Cadence Innovus Stylus (Common UI)
# Project : CANBus_pnr (Top module: rf_can_core_top)
# ==============================================================================

set LIBS     /home/thangdtc.23ce/pd_me/LIBS
set SYN_OUT  /home/thangdtc.23ce/full_flow_v3/CANBus_syn/outputs
set SDC_FILE $SYN_OUT/rf_can_core_top.sdc

# 1. Library Sets (Standard Cells + MEM1_256X32 SRAM Macro)
create_library_set -name LS_MAX -timing [list \
    $LIBS/gsclib045/timing/slow_vdd1v2_basicCells.lib \
    $LIBS/lib/max/MEM1_256X32_slow.lib \
]

create_library_set -name LS_MIN -timing [list \
    $LIBS/gsclib045/timing/fast_vdd1v2_basicCells.lib \
    $LIBS/lib/min/MEM1_256X32_slow.lib \
]

# 2. Timing Conditions
create_timing_condition -name TC_MAX -library_sets LS_MAX
create_timing_condition -name TC_MIN -library_sets LS_MIN

# 3. RC Corners
create_rc_corner -name RC_WORST \
    -qrc_tech $LIBS/qx/qrcTechFile \
    -cap_table $LIBS/captbl/worst/capTable \
    -T 125

create_rc_corner -name RC_BEST \
    -qrc_tech $LIBS/qx/qrcTechFile \
    -cap_table $LIBS/captbl/best/capTable \
    -T 0

# 4. Delay Corners
create_delay_corner -name DC_MAX -timing_condition TC_MAX -rc_corner RC_WORST
create_delay_corner -name DC_MIN -timing_condition TC_MIN -rc_corner RC_BEST

# 5. Constraint Mode
create_constraint_mode -name FUNC -sdc_files [list $SDC_FILE]

# 6. Analysis Views
create_analysis_view -name SETUP -constraint_mode FUNC -delay_corner DC_MAX
create_analysis_view -name HOLD  -constraint_mode FUNC -delay_corner DC_MIN

set_analysis_view -setup {SETUP} -hold {HOLD}
