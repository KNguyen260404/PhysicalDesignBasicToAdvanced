# ==============================================================================
# Synthesis Step 6.1: Final Reports & Netlist/SDC/DB/SDF Export
# (Covers: Step 6.1-6.8 Timing, Area, Power, Violations, Check Design, Export PnR)
# ==============================================================================

# Khoi phuc lai constraint goc 4.000 ns (250 MHz) truoc khi do report & export PnR
read_sdc $SDC
puts "INFO: Restored sign-off clock period = [get_db clocks .period]"

report_timing                    > $SYN_DIR/reports/final_timing.rpt
report_area                      > $SYN_DIR/reports/final_area.rpt
report_power                     > $SYN_DIR/reports/final_power.rpt
report_gates                     > $SYN_DIR/reports/final_gates.rpt
report_qor                       > $SYN_DIR/reports/final_qor.rpt
report_constraint -all_violators > $SYN_DIR/reports/violations.rpt
check_design -unresolved

# Export gate-level netlist & constraints
write_hdl > $SYN_DIR/outputs/${DESIGN}.vg
write_sdc > $SYN_DIR/outputs/${DESIGN}.sdc

# Export database cho Innovus (CANBus_pnr)
if {[llength [get_db lef_library]] > 0} {
    write_db -design $DESIGN -common $SYN_DIR/outputs/${DESIGN}_innovus
} else {
    write_db -design $DESIGN $SYN_DIR/outputs/${DESIGN}_genus.db
}

if {[catch {write_sdf > $SYN_DIR/outputs/${DESIGN}.sdf} err]} {
    puts "WARN: write_sdf failed: $err"
}

puts "INFO: Outputs = [glob -nocomplain $SYN_DIR/outputs/*]"
puts "INFO: Reports = [glob -nocomplain $SYN_DIR/reports/*]"
puts "INFO: Hoan tat Step 6.1 (Reports & Export)."
