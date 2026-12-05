// ============================================================================
// Driver: can_driver
// Description: Direct handshake driver for rf_can_core_top
//              Phase 1: Drives wt_wr_en, wt_tree_id, wt_addr, wt_data
//              Phase 2: Drives valid_in + raw CAN frame fields when ready==1
// ============================================================================
`ifndef CAN_DRIVER_SV
`define CAN_DRIVER_SV

class can_driver extends uvm_driver #(can_seq_item);
    `uvm_component_utils(can_driver)

    virtual can_core_if vif;
    uvm_analysis_port #(can_seq_item) exp_ap;
    uvm_analysis_port #(can_seq_item) wt_ap;

    int unsigned wt_count    = 0;
    int unsigned frame_count = 0;

    function new(string name = "can_driver", uvm_component parent = null);
        super.new(name, parent);
        exp_ap = new("exp_ap", this);
        wt_ap  = new("wt_ap", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual can_core_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("DRV", "Virtual interface 'vif' not found in uvm_config_db")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        vif.wt_wr_en        <= 1'b0;
        vif.wt_tree_id      <= 5'd0;
        vif.wt_addr         <= 9'd0;
        vif.wt_data         <= 64'd0;
        vif.valid_in        <= 1'b0;
        vif.timestamp_us    <= 32'd0;
        vif.arbitration_id  <= 11'd0;
        vif.raw_data_length <= 5'd0;
        vif.data_byte0      <= 8'd0;
        vif.data_byte1      <= 8'd0;
        vif.data_byte2      <= 8'd0;
        vif.data_byte3      <= 8'd0;
        vif.data_byte4      <= 8'd0;
        vif.data_byte5      <= 8'd0;
        vif.data_byte6      <= 8'd0;
        vif.data_byte7      <= 8'd0;

        `uvm_info("DRV", "Waiting for reset deassertion (rst_n == 1)...", UVM_LOW)
        wait (vif.rst_n === 1'b1);
        @(posedge vif.clk);
        `uvm_info("DRV", "Reset released. Driver ready for transactions.", UVM_LOW)

        forever begin
            can_seq_item req;
            seq_item_port.get_next_item(req);
            drive_item(req);
            seq_item_port.item_done();
        end
    endtask

    virtual task drive_item(can_seq_item req);
        while (!vif.ready) begin
            @(posedge vif.clk);
        end

        if (req.kind == TX_WEIGHT_LOAD) begin
            can_seq_item wt_clone;
            vif.wt_wr_en   <= 1'b1;
            vif.wt_tree_id <= req.wt_tree_id;
            vif.wt_addr    <= req.wt_addr;
            vif.wt_data    <= req.wt_data;
            @(posedge vif.clk);
            vif.wt_wr_en   <= 1'b0;

            wt_count++;
            $cast(wt_clone, req.clone());
            wt_ap.write(wt_clone);
        end else begin
            can_seq_item exp_clone;

            vif.valid_in        <= 1'b1;
            vif.timestamp_us    <= req.timestamp_us;
            vif.arbitration_id  <= req.arbitration_id;
            vif.raw_data_length <= req.raw_data_length;
            vif.data_byte0      <= req.data_bytes[0];
            vif.data_byte1      <= req.data_bytes[1];
            vif.data_byte2      <= req.data_bytes[2];
            vif.data_byte3      <= req.data_bytes[3];
            vif.data_byte4      <= req.data_bytes[4];
            vif.data_byte5      <= req.data_bytes[5];
            vif.data_byte6      <= req.data_bytes[6];
            vif.data_byte7      <= req.data_bytes[7];

            @(posedge vif.clk);
            vif.valid_in <= 1'b0;

            frame_count++;
            $cast(exp_clone, req.clone());
            exp_ap.write(exp_clone);

            do begin
                @(posedge vif.clk);
            end while (!vif.done);
        end
    endtask

endclass : can_driver

`endif
