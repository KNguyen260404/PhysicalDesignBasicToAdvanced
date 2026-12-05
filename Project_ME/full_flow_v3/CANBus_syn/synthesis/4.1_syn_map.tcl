# ==============================================================================
# Synthesis Step 4.1: Technology Mapping (Generic -> gsclib045 + MEM1_256X32)
# (Covers: Step 4.1-4.6 Cell Selection, Sequential Mapping, Drive Strength, Timing-driven Map)
# ==============================================================================

set_db syn_map_effort high
syn_map

report_timing > $SYN_DIR/reports/map_timing.rpt
report_area   > $SYN_DIR/reports/map_area.rpt
report_power  > $SYN_DIR/reports/map_power.rpt
report_qor    > $SYN_DIR/reports/map_qor.rpt
write_hdl     > $SYN_DIR/outputs/${DESIGN}_mapped.v
write_db -design $DESIGN $SYN_DIR/outputs/${DESIGN}_mapped.db

puts "INFO: Hoan tat Step 4.1 (Technology Mapping + map_*.rpt)."
