# ==============================================================================
# Placement Step 2.6.1: Final Placement Verification & Save DB for CTS
# (Covers: Step 8.1-8.5 Physical, Timing, Congestion, DRV, Save DB)
# ==============================================================================
# LUU Y: KHONG chay check_drc toan chip o day vi day tin hieu van la TrialRoute!
# ==============================================================================

check_place reports/02.3_place.rpt
report_congestion -overflow > reports/02.3_congestion.rpt

time_design -pre_cts
report_timing > reports/02.3_place_timing.rpt
report_area   > reports/02.3_place_area.rpt

catch {gui_fit}
write_db outputs/02.3_placed.invs
puts "INFO: Hoan tat Step 2.6.1 (Placement Verification). San sang sang 03.1_cts.tcl!"
