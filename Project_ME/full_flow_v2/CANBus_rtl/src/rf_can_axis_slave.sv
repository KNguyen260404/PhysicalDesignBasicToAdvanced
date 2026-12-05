// ============================================================================
// Module: rf_can_axis_slave
// Description: AXI4-Stream 128-bit Slave wrapper for CAN Bus Random Forest IP.
//              s_axis_tuser == 1'b1 : Phase 1 - Load 64-bit node weight into
//                                     tree memory (1 beat per node).
//              s_axis_tuser == 1'b0 : Phase 2 - Run CAN frame preprocessing +
//                                     21-tree Random Forest inference.
// ============================================================================
`ifndef RF_CAN_AXIS_SLAVE_SV
`define RF_CAN_AXIS_SLAVE_SV
`timescale 1ns/1ps

module rf_can_axis_slave #(
    parameter int MODEL_ID             = 0,
    parameter int C_S_AXIS_TDATA_WIDTH = 128
)(
    input  logic                                   s_axis_aclk,
    input  logic                                   s_axis_aresetn,

    input  logic [C_S_AXIS_TDATA_WIDTH-1:0]        s_axis_tdata,
    input  logic [(C_S_AXIS_TDATA_WIDTH/8)-1:0]    s_axis_tkeep,
    input  logic                                   s_axis_tvalid,
    output logic                                   s_axis_tready,
    input  logic                                   s_axis_tlast,
    input  logic                                   s_axis_tuser,

    output logic                                   result_valid,
    output logic                                   is_attack,
    output logic [4:0]                             attack_votes,
    output logic [4:0]                             normal_votes,
    output logic                                   error,
    output logic                                   core_busy,
    output logic [9:0]                             ipcore_cycles
);

    logic [C_S_AXIS_TDATA_WIDTH-1:0] frame_data_hold;
    logic                            frame_valid_hold;
    logic                            ipcore_active;
    logic [15:0]                     ipcore_counter;
    logic [15:0]                     ipcore_cycles_reg;

    // Weight-load fields (when s_axis_tuser == 1'b1)
    logic        wt_wr_en;
    logic [4:0]  wt_tree_id;
    logic [8:0]  wt_addr;
    logic [63:0] wt_data;

    // CAN frame fields (when s_axis_tuser == 1'b0)
    logic [31:0] timestamp_us;
    logic [10:0] arbitration_id;
    logic [4:0]  raw_data_length;
    logic [7:0]  data_byte0, data_byte1, data_byte2, data_byte3;
    logic [7:0]  data_byte4, data_byte5, data_byte6, data_byte7;

    logic        core_ready;
    logic        core_done;
    logic        core_is_attack;
    logic [4:0]  core_attack_votes;
    logic [4:0]  core_normal_votes;
    logic        core_error;
    logic [1:0]  core_state_debug;
    logic        core_frame_accept_debug;
    logic        core_features_ready_debug;
    logic        core_rf_start_debug;

    logic        tkeep_ok;
    logic        axis_accept;

    assign tkeep_ok      = (&s_axis_tkeep[13:0]);
    assign axis_accept   = s_axis_tvalid && s_axis_tready && s_axis_tlast && tkeep_ok;
    assign s_axis_tready = core_ready;
    assign ipcore_cycles = ipcore_cycles_reg[9:0];

    // Phase 1: Weight-load decoding (combinational for single-cycle write)
    assign wt_wr_en   = axis_accept && s_axis_tuser;
    assign wt_data    = s_axis_tdata[63:0];
    assign wt_addr    = s_axis_tdata[72:64];
    assign wt_tree_id = s_axis_tdata[77:73];

    // Phase 2: CAN frame unpacking
    assign timestamp_us    = frame_data_hold[31:0];
    assign arbitration_id  = frame_data_hold[42:32];
    assign raw_data_length = frame_data_hold[47:43];
    assign data_byte0      = frame_data_hold[55:48];
    assign data_byte1      = frame_data_hold[63:56];
    assign data_byte2      = frame_data_hold[71:64];
    assign data_byte3      = frame_data_hold[79:72];
    assign data_byte4      = frame_data_hold[87:80];
    assign data_byte5      = frame_data_hold[95:88];
    assign data_byte6      = frame_data_hold[103:96];
    assign data_byte7      = frame_data_hold[111:104];

    rf_can_core_top #(
        .MODEL_ID(MODEL_ID)
    ) u_core (
        .clk                 (s_axis_aclk),
        .rst_n               (s_axis_aresetn),
        .wt_wr_en            (wt_wr_en),
        .wt_tree_id          (wt_tree_id),
        .wt_addr             (wt_addr),
        .wt_data             (wt_data),
        .valid_in            (frame_valid_hold),
        .timestamp_us        (timestamp_us),
        .arbitration_id      (arbitration_id),
        .raw_data_length     (raw_data_length),
        .data_byte0          (data_byte0),
        .data_byte1          (data_byte1),
        .data_byte2          (data_byte2),
        .data_byte3          (data_byte3),
        .data_byte4          (data_byte4),
        .data_byte5          (data_byte5),
        .data_byte6          (data_byte6),
        .data_byte7          (data_byte7),
        .ready               (core_ready),
        .busy                (core_busy),
        .done                (core_done),
        .is_attack           (core_is_attack),
        .attack_votes        (core_attack_votes),
        .normal_votes        (core_normal_votes),
        .error               (core_error),
        .state_debug         (core_state_debug),
        .frame_accept_debug  (core_frame_accept_debug),
        .features_ready_debug(core_features_ready_debug),
        .rf_start_debug      (core_rf_start_debug)
    );

    always_ff @(posedge s_axis_aclk or negedge s_axis_aresetn) begin
        if (!s_axis_aresetn) begin
            frame_data_hold   <= '0;
            frame_valid_hold  <= 1'b0;
            result_valid      <= 1'b0;
            is_attack         <= 1'b0;
            attack_votes      <= 5'd0;
            normal_votes      <= 5'd0;
            error             <= 1'b0;
            ipcore_active     <= 1'b0;
            ipcore_counter    <= 16'd0;
            ipcore_cycles_reg <= 16'd0;
        end else begin
            frame_valid_hold <= 1'b0;

            if (ipcore_active) begin
                ipcore_counter <= ipcore_counter + 16'd1;
            end

            // Only latch CAN frame when s_axis_tuser == 1'b0
            if (axis_accept && !s_axis_tuser) begin
                frame_data_hold  <= s_axis_tdata;
                frame_valid_hold <= 1'b1;
                ipcore_active    <= 1'b0;
                ipcore_counter   <= 16'd0;
            end

            if (core_rf_start_debug) begin
                ipcore_active  <= 1'b1;
                ipcore_counter <= 16'd0;
            end

            if (ipcore_active && core_done) begin
                ipcore_active     <= 1'b0;
                ipcore_cycles_reg <= ipcore_counter;
            end

            result_valid <= core_done;

            if (core_done) begin
                ipcore_active <= 1'b0;
                is_attack     <= core_is_attack;
                attack_votes  <= core_attack_votes;
                normal_votes  <= core_normal_votes;
                error         <= core_error;
            end
        end
    end

endmodule : rf_can_axis_slave

`endif
