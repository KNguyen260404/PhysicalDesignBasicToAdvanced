# ==============================================================================
# Synthesis Step 1.2: Read SystemVerilog RTL
# (Covers: Step 1.1 Read RTL, 1.6 Design Parameters & Hierarchy settings)
# ==============================================================================

set_db information_level 7
set_db auto_ungroup both
set_db use_scan_seqs_for_non_dft false
set_db hdl_track_filename_row_col true
set_db lp_insert_clock_gating true

set RTL_FILES [list \
    $RTL_DIR/rf_can_pkg.sv \
    $RTL_DIR/rf_node_decoder.sv \
    $RTL_DIR/rf_tree_memory.sv \
    $RTL_DIR/rf_feature_scaler.sv \
    $RTL_DIR/rf_feature_selector.sv \
    $RTL_DIR/rf_threshold_comparator.sv \
    $RTL_DIR/rf_single_tree.sv \
    $RTL_DIR/rf_random_forest_classifier.sv \
    $RTL_DIR/can_frame_preprocessor.sv \
    $RTL_DIR/rf_can_core_top.sv \
]

# Define USE_SRAM_MACRO de map 42 khoi nho sang MEM1_256X32
read_hdl -sv -define USE_SRAM_MACRO $RTL_FILES
puts "INFO: Hoan tat Step 1.2 (Read HDL SystemVerilog)."
