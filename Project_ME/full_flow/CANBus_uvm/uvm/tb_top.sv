// ============================================================================
// Module: tb_top
// Description: Top-level UVM testbench instantiating rf_can_core_top DUT
// ============================================================================
`timescale 1ns/1ps

module tb_top;
    import uvm_pkg::*;
    import can_uvm_pkg::*;
    `include "uvm_macros.svh"

    logic clk;
    logic rst_n;

    // 100 MHz clock
    initial begin
        clk = 1'b0;
        forever #5ns clk = ~clk;
    end

    // Active-low reset
    initial begin
        rst_n = 1'b0;
        repeat (5) @(posedge clk);
        rst_n = 1'b1;
    end

    can_core_if vif (
        .clk  (clk),
        .rst_n(rst_n)
    );

    rf_can_core_top #(
        .MODEL_ID(0)
    ) dut (
        .clk                 (clk),
        .rst_n               (rst_n),
        .wt_wr_en            (vif.wt_wr_en),
        .wt_tree_id          (vif.wt_tree_id),
        .wt_addr             (vif.wt_addr),
        .wt_data             (vif.wt_data),
        .valid_in            (vif.valid_in),
        .timestamp_us        (vif.timestamp_us),
        .arbitration_id      (vif.arbitration_id),
        .raw_data_length     (vif.raw_data_length),
        .data_byte0          (vif.data_byte0),
        .data_byte1          (vif.data_byte1),
        .data_byte2          (vif.data_byte2),
        .data_byte3          (vif.data_byte3),
        .data_byte4          (vif.data_byte4),
        .data_byte5          (vif.data_byte5),
        .data_byte6          (vif.data_byte6),
        .data_byte7          (vif.data_byte7),
        .ready               (vif.ready),
        .busy                (vif.busy),
        .done                (vif.done),
        .is_attack           (vif.is_attack),
        .attack_votes        (vif.attack_votes),
        .normal_votes        (vif.normal_votes),
        .error               (vif.error),
        .state_debug         (vif.state_debug),
        .frame_accept_debug  (vif.frame_accept_debug),
        .features_ready_debug(vif.features_ready_debug),
        .rf_start_debug      (vif.rf_start_debug)
    );

    initial begin
        uvm_config_db#(virtual can_core_if)::set(null, "*", "vif", vif);
        run_test("can_base_test");
    end

endmodule : tb_top
