# ==============================================================================
# Placement Step 2.2.1: Global Placement (Timing & Congestion Driven)
# (Covers: Step 2.1-2.6 Initial Placement, Connectivity, Density, Wirelength, Timing/Congestion)
# ==============================================================================

set_db place_global_timing_effort medium
set_db place_global_cong_effort auto

place_design

check_place reports/place_2.2_global_check.rpt
catch {gui_fit}
write_db outputs/place_2.2.1_global.invs
puts "INFO: Hoan tat Step 2.2.1 (Global Placement - place_design)."
