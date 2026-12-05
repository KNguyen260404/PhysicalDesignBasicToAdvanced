# ==============================================================================
# Step 02.3: Place Standard Cells, Legalize & Pre-CTS Checks
# ==============================================================================

set_db place_global_uniform_density true
set_db place_global_max_density 0.65

place_opt_design
place_detail

# ---- Checks after Standard Cell Placement ----
check_place
report_congestion -overflow
time_design -pre_cts

report_timing > reports/02.3_place_timing.rpt
report_area   > reports/02.3_place_area.rpt

catch {gui_fit}
write_db outputs/02.3_place_stdcells.invs
puts "INFO: Hoan tat Step 02.3 (StdCell Placement + Legalize + Pre-CTS Checks)."
