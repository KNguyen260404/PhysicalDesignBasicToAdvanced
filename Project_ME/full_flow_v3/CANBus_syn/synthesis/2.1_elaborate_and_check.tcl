# ==============================================================================
# Synthesis Step 2.1: RTL Elaboration, Design Check & Read SDC
# (Covers: Step 2.1-2.6 Elaboration + Step 1.4 Read Constraints)
# ==============================================================================
# Muc tieu:
#   - Parsing, giai quyet parameter, dung cay hierarchy
#   - Nhan dien FF, mux, bo cong/tru, macro SRAM (MEM1_256X32)
#   - Kiem tra cong unresolved va doc file constraints.sdc (250 MHz)
# ==============================================================================

elaborate $DESIGN
check_design -unresolved

puts "INFO: Clocks truoc read_sdc = [get_db clocks .name]"
read_sdc $SDC
puts "INFO: Clocks sau read_sdc   = [get_db clocks .name], Period = [get_db clocks .period]"

# Over-constrain tam thoi xuong 3.700 ns (~270 MHz) trong luc syn_generic/map/opt
# de ep Genus vat kiet logic; se tra ve 4.000 ns (250 MHz) o Step 6.1 truoc khi export
create_clock -name clk -period 3.700 [get_ports clk]
puts "INFO: Over-constrained clock period for synthesis = [get_db clocks .period]"

# Kiem tra cac constraint co bi thieu hoac xung dot khong
report_timing -lint

write_db -design $DESIGN $SYN_DIR/outputs/${DESIGN}_elab.db
puts "INFO: Hoan tat Step 2.1 (Elaborate + Check Design + Read SDC)."
