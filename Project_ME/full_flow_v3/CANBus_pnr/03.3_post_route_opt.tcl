# ==============================================================================
# Step 03.3: Post-Route Setup & Hold Optimization + Sign-off Checks
# ==============================================================================

opt_design -post_route
opt_design -post_route -hold

# ---- Sign-off Checks after Post-Route Opt ----
check_place
time_design -post_route
time_design -post_route -hold
check_drc          -limit 100 -out_file reports/03.3_opt_drc.rpt
check_connectivity -out_file reports/03.3_opt_connectivity.rpt

report_timing > reports/03.3_opt_timing.rpt
report_area   > reports/03.3_opt_area.rpt
report_power  > reports/03.3_opt_power.rpt

catch {gui_fit}
write_db outputs/03.3_post_route_opt.invs
puts "INFO: Hoan tat Step 03.3 (Post-Route Setup/Hold Opt + Final Checks)."
