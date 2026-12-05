# ==============================================================================
# Synthesis Step 3.1: Generic Synthesis (Technology-Independent Optimization)
# (Covers: Step 3.1-3.7 Process Conversion, Boolean Opt, CSE, Dead Logic, Arithmetic Opt)
# ==============================================================================

set_db syn_generic_effort high
syn_generic

report_datapath > $SYN_DIR/reports/generic_datapath.rpt
write_db -design $DESIGN $SYN_DIR/outputs/${DESIGN}_generic.db
puts "INFO: Hoan tat Step 3.1 (Generic Synthesis + generic_datapath.rpt)."
