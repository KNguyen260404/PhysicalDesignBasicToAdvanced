# ==============================================================================
# Synthesis Step 5.1: Design Optimization (PPA: Timing, Area, Power, DRC)
# (Covers: Step 5.1-5.8 Sizing, Buffer Insertion, Restructuring, High-Fanout, Transition/Cap)
# ==============================================================================

set_db tns_opto true
set_db tns_opto true
set_db syn_opt_effort high
syn_opt
syn_opt -incremental
syn_opt -incremental

write_db -design $DESIGN $SYN_DIR/outputs/${DESIGN}_opt.db
puts "INFO: Hoan tat Step 5.1 (Design Optimization - syn_opt)."
