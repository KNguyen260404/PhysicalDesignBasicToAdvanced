# ==============================================================================
# Step 03.2: NanoRoute Detailed Signal Routing & Initial Post-Route Checks
# ==============================================================================

set_db route_design_with_timing_driven true
set_db route_design_with_si_driven     false
set_db delaycal_enable_si              false

route_design

# ---- Checks after Signal Routing ----
time_design -post_route
time_design -post_route -hold
check_drc          -limit 100 -out_file reports/03.2_route_drc.rpt
check_connectivity -out_file reports/03.2_route_connectivity.rpt

catch {gui_fit}
write_db outputs/03.2_route.invs
puts "INFO: Hoan tat Step 03.2 (NanoRoute + Initial Post-Route Checks)."
