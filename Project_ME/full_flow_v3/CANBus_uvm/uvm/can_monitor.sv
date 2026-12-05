// ============================================================================
// Monitor: can_monitor
// Description: Observes direct rf_can_core_top CAN frame inputs and done outputs
// ============================================================================
`ifndef CAN_MONITOR_SV
`define CAN_MONITOR_SV

class can_monitor extends uvm_monitor;
    `uvm_component_utils(can_monitor)

    virtual can_core_if vif;
    uvm_analysis_port #(can_seq_item) obs_ap;

    function new(string name = "can_monitor", uvm_component parent = null);
        super.new(name, parent);
        obs_ap = new("obs_ap", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual can_core_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("MON", "Virtual interface 'vif' not found in uvm_config_db")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        can_seq_item pending_q[$];
        int unsigned cycle_cnt = 0;
        bit          counting  = 1'b0;

        wait (vif.rst_n === 1'b1);

        forever begin
            @(posedge vif.clk);

            if (counting) begin
                cycle_cnt++;
            end

            // Capture accepted CAN frame handshake
            if (vif.valid_in && vif.ready) begin
                can_seq_item item = can_seq_item::type_id::create("obs_item");
                item.kind            = TX_CAN_FRAME;
                item.timestamp_us    = vif.timestamp_us;
                item.arbitration_id  = vif.arbitration_id;
                item.raw_data_length = vif.raw_data_length;
                item.data_bytes[0]   = vif.data_byte0;
                item.data_bytes[1]   = vif.data_byte1;
                item.data_bytes[2]   = vif.data_byte2;
                item.data_bytes[3]   = vif.data_byte3;
                item.data_bytes[4]   = vif.data_byte4;
                item.data_bytes[5]   = vif.data_byte5;
                item.data_bytes[6]   = vif.data_byte6;
                item.data_bytes[7]   = vif.data_byte7;
                pending_q.push_back(item);
                cycle_cnt = 0;
                counting  = 1'b1;
            end

            // Capture DUT classification result
            if (vif.done) begin
                can_seq_item rsp;
                counting = 1'b0;
                if (pending_q.size() == 0) begin
                    `uvm_error("MON", "Observed done without a pending CAN frame!")
                end else begin
                    rsp                   = pending_q.pop_front();
                    rsp.obs_is_attack     = vif.is_attack;
                    rsp.obs_attack_votes  = vif.attack_votes;
                    rsp.obs_normal_votes  = vif.normal_votes;
                    rsp.obs_error         = vif.error;
                    rsp.obs_ipcore_cycles = cycle_cnt[9:0];
                    obs_ap.write(rsp);
                end
            end
        end
    endtask

endclass : can_monitor

`endif
