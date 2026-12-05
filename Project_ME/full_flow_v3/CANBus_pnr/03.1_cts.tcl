# ==============================================================================
# Step 03.1: Clock Tree Synthesis (CTS) & Post-CTS Checks
# ==============================================================================

set_db cts_target_max_transition_time 0.20
set_db cts_target_skew                0.10

clock_opt_design

# ---- Checks ----
check_place
report_clock_trees > reports/03.1_cts_trees.rpt
time_design -post_cts
time_design -post_cts -hold
report_timing > reports/03.1_cts_timing.rpt

catch {gui_fit}
write_db outputs/03.1_cts.invs
puts "INFO: Hoan tat Step 03.1 (CTS + Post-CTS Setup/Hold Checks)."
