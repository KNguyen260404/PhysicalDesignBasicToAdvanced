# ==============================================================================
# Placement Step 2.3.1: Pre-CTS Optimization (Setup, DRV, HFNS, Congestion)
# (Covers: Step 3 Pre-Legalization Opt & Step 6 Post-Placement Opt)
# ==============================================================================
# Luu y:
#   - Sua Setup Timing, Max Transition/Cap/Fanout (DRV), chen buffer, sizing cell.
#   - Hold chua sua chinh thuc o day (se sua sau CTS o Step 03.3).
# ==============================================================================

opt_design -pre_cts

catch {gui_fit}
write_db outputs/place_2.3.1_opt.invs
puts "INFO: Hoan tat Step 2.3.1 (Pre-CTS Optimization - opt_design -pre_cts)."
