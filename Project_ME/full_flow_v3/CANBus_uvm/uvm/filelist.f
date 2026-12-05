# RTL Design (SystemVerilog - Direct Core Top, no AXI4)
+incdir+../../CANBus_rtl/src
../../CANBus_rtl/src/rf_can_pkg.sv
../../CANBus_rtl/src/rf_node_decoder.sv
../../CANBus_rtl/src/rf_tree_memory.sv
../../CANBus_rtl/src/rf_feature_scaler.sv
../../CANBus_rtl/src/rf_feature_selector.sv
../../CANBus_rtl/src/rf_threshold_comparator.sv
../../CANBus_rtl/src/rf_single_tree.sv
../../CANBus_rtl/src/rf_random_forest_classifier.sv
../../CANBus_rtl/src/can_frame_preprocessor.sv
../../CANBus_rtl/src/rf_can_core_top.sv

# UVM Testbench
+incdir+.
can_core_if.sv
can_uvm_pkg.sv
tb_top.sv
