# ==============================================================================
# Master Script: Run Full Genus Synthesis Flow (Steps 1.1 -> 6.1)
# Run on server:
#   cd /home/thangdtc.23ce/full_flow_v3/CANBus_syn
#   genus -f synthesis/run_synthesis_all.tcl | tee logs/genus.log
# ==============================================================================

source synthesis/1.1_read_libraries.tcl
source synthesis/1.2_read_rtl.tcl
source synthesis/2.1_elaborate_and_check.tcl
source synthesis/3.1_syn_generic.tcl
source synthesis/4.1_syn_map.tcl
source synthesis/5.1_syn_opt.tcl
source synthesis/6.1_reports_and_export.tcl

puts "INFO: === HOAN TAT TOAN BO GENUS SYNTHESIS FLOW (1.1 -> 6.1) ==="
exit
