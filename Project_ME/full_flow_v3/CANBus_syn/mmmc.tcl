# ==============================================================================
# MMMC Configuration for Genus Common UI (Optional multi-corner setup)
# ==============================================================================
set LIBS /home/thangdtc.23ce/pd_me/LIBS
set SDC  /home/thangdtc.23ce/full_flow_v3/CANBus_syn/constraints.sdc

set SLOW_LIBS [list \
    $LIBS/gsclib045/timing/slow_vdd1v2_basicCells.lib \
    $LIBS/lib/max/MEM1_256X32_slow.lib \
]

set FAST_LIBS [list \
    $LIBS/gsclib045/timing/fast_vdd1v2_basicCells.lib \
    $LIBS/lib/min/MEM1_256X32_slow.lib \
]

create_library_set -name LS_MAX -timing $SLOW_LIBS
create_library_set -name LS_MIN -timing $FAST_LIBS

create_timing_condition -name TC_MAX -library_sets LS_MAX
create_timing_condition -name TC_MIN -library_sets LS_MIN

create_rc_corner -name RC -qrc_tech $LIBS/qx/qrcTechFile

create_delay_corner -name DC_MAX -timing_condition TC_MAX -rc_corner RC
create_delay_corner -name DC_MIN -timing_condition TC_MIN -rc_corner RC

create_constraint_mode -name FUNC -sdc_files $SDC

create_analysis_view -name SETUP -constraint_mode FUNC -delay_corner DC_MAX
create_analysis_view -name HOLD  -constraint_mode FUNC -delay_corner DC_MIN

set_analysis_view -setup {SETUP} -hold {HOLD}
