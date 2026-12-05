// ============================================================================
// Package: can_uvm_pkg
// Description: UVM verification package for CAN Bus Random Forest IP Core
// ============================================================================
`ifndef CAN_UVM_PKG_SV
`define CAN_UVM_PKG_SV
`timescale 1ns/1ps

package can_uvm_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "can_seq_item.sv"
    `include "can_weight_load_seq.sv"
    `include "can_frame_seq.sv"
    `include "can_driver.sv"
    `include "can_monitor.sv"
    `include "can_agent.sv"
    `include "can_scoreboard.sv"
    `include "can_coverage.sv"
    `include "can_env.sv"
    `include "can_base_test.sv"

endpackage : can_uvm_pkg

`endif
