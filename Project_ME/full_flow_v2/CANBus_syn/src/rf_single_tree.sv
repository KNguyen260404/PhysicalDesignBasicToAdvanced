// ============================================================================
// Module: rf_single_tree
// Description: Single decision tree traversal FSM with 1-cycle sync SRAM read
// ============================================================================
`ifndef RF_SINGLE_TREE_SV
`define RF_SINGLE_TREE_SV
`timescale 1ns/1ps

module rf_single_tree #(
    parameter int MODEL_ID   = 0,
    parameter int TREE_INDEX = 0,
    parameter int TREE_DEPTH = 199,
    parameter int MAX_DEPTH  = 50
)(
    input  logic        clk,
    input  logic        rst_n,

    // Weight-loading port
    input  logic        wt_wr_en,
    input  logic [8:0]  wt_addr,
    input  logic [63:0] wt_data,

    // Inference port
    input  logic        start,
    input  logic [31:0] feature_0_scaled,
    input  logic [31:0] feature_1_scaled,
    input  logic [31:0] feature_2_scaled,
    input  logic [31:0] feature_3_scaled,
    input  logic [31:0] feature_4_scaled,
    input  logic [31:0] feature_5_scaled,
    output logic        done,
    output logic        vote_attack,
    output logic        error
);

    typedef enum logic [1:0] {
        ST_IDLE     = 2'd0,
        ST_MEM_READ = 2'd1,
        ST_DECODE   = 2'd2,
        ST_DONE     = 2'd3
    } tree_state_e;

    tree_state_e state;
    logic [8:0]  current_node_addr;
    logic [7:0]  depth_counter;

    logic [63:0] node_data;
    logic        mem_valid;

    logic [7:0]  node_id;
    logic [2:0]  feature_id;
    logic [26:0] threshold;
    logic [7:0]  right_child;
    logic [7:0]  left_child;
    logic [7:0]  node_type;
    logic        is_leaf;

    logic [31:0] selected_feature;
    logic        selector_error;
    logic        go_left;
    logic [8:0]  next_node_addr;

    rf_tree_memory #(
        .MODEL_ID  (MODEL_ID),
        .TREE_INDEX(TREE_INDEX),
        .TREE_DEPTH(TREE_DEPTH)
    ) u_tree_mem (
        .clk        (clk),
        .rst_n      (rst_n),
        .wr_en      (wt_wr_en),
        .wr_addr    (wt_addr),
        .wr_data    (wt_data),
        .read_enable(state == ST_MEM_READ),
        .node_addr  (current_node_addr),
        .node_data  (node_data),
        .data_valid (mem_valid)
    );

    rf_node_decoder u_decoder (
        .node_data  (node_data),
        .node_id    (node_id),
        .feature_idx(feature_id),
        .threshold  (threshold),
        .right_child(right_child),
        .left_child (left_child),
        .node_type  (node_type),
        .is_leaf    (is_leaf)
    );

    rf_feature_selector u_selector (
        .feature_id      (feature_id),
        .feature_0_scaled(feature_0_scaled),
        .feature_1_scaled(feature_1_scaled),
        .feature_2_scaled(feature_2_scaled),
        .feature_3_scaled(feature_3_scaled),
        .feature_4_scaled(feature_4_scaled),
        .feature_5_scaled(feature_5_scaled),
        .selected_feature(selected_feature),
        .error           (selector_error)
    );

    rf_threshold_comparator u_comparator (
        .feature_value(selected_feature),
        .threshold_raw(threshold),
        .go_left      (go_left)
    );

    assign next_node_addr = go_left ? {1'b0, left_child} : {1'b0, right_child};

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state             <= ST_IDLE;
            current_node_addr <= 9'd0;
            depth_counter     <= 8'd0;
            done              <= 1'b0;
            vote_attack       <= 1'b0;
            error             <= 1'b0;
        end else begin
            case (state)
                ST_IDLE: begin
                    done        <= 1'b0;
                    error       <= 1'b0;
                    vote_attack <= 1'b0;
                    if (start) begin
                        current_node_addr <= 9'd0;
                        depth_counter     <= 8'd0;
                        state             <= ST_MEM_READ;
                    end
                end

                ST_MEM_READ: begin
                    // SRAM samples current_node_addr on this posedge clk
                    state <= ST_DECODE;
                end

                ST_DECODE: begin
                    if (!mem_valid) begin
                        error <= 1'b1;
                        state <= ST_DONE;
                    end else if (is_leaf) begin
                        vote_attack <= (node_type == 8'h01);
                        state       <= ST_DONE;
                    end else if (selector_error || (depth_counter >= MAX_DEPTH[7:0])) begin
                        error <= 1'b1;
                        state <= ST_DONE;
                    end else begin
                        current_node_addr <= next_node_addr;
                        depth_counter     <= depth_counter + 8'd1;
                        state             <= ST_MEM_READ;
                    end
                end

                ST_DONE: begin
                    done  <= 1'b1;
                    state <= ST_IDLE;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule : rf_single_tree

`endif
