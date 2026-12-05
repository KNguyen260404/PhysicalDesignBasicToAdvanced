# CANBus RTL (`full_flow/CANBus_rtl`)

Thư mục này chứa mã nguồn **SystemVerilog (`.sv`)** chuẩn hóa cho hệ thống **tiền xử lý CAN Bus và phân loại tấn công Random Forest 21 cây**, hỗ trợ cơ chế **nạp trọng số động (Phase 1) trước khi suy luận gói tin CAN (Phase 2)**.

## 1. Cấu trúc thư mục

```text
CANBus_rtl/
├── README.md
└── src/
    ├── rtl.f                                # Filelist thứ tự biên dịch SystemVerilog
    ├── rf_can_pkg.sv                        # Package tham số và cấu trúc node 64-bit
    ├── rf_can_axis_slave.sv                 # Top-level AXI4-Stream Slave (128-bit) + tuser mode
    ├── rf_can_core_top.sv                   # Core điều phối Preprocessor -> Random Forest
    ├── can_frame_preprocessor.sv            # Pipeline 3 cycles trích xuất 6 đặc trưng CAN
    ├── rf_random_forest_classifier.sv       # Bộ phân loại 21 cây song song + majority voting
    ├── rf_feature_scaler.sv                 # Scale 6 đặc trưng sang fixed-point
    ├── rf_single_tree.sv                    # FSM duyệt từng node trên 1 cây quyết định
    ├── rf_tree_memory.sv                    # RAM 64-bit × 199 node (ghi weight lúc chạy / đọc suy luận)
    ├── rf_node_decoder.sv                   # Giải mã node 64-bit (tách riêng từ memory)
    ├── rf_feature_selector.sv               # Mux 6-to-1 chọn đặc trưng
    ├── rf_threshold_comparator.sv           # Bộ so sánh ngưỡng 32-bit unsigned
    ├── rf_pynq_z2.xdc                       # Constraints cho PYNQ-Z2
    ├── mem/                                 # Dữ liệu trọng số tree_0.mem .. tree_20.mem
    ├── tb_*.v                               # Các testbench Verilog tham khảo
    └── test_vector_*.txt                    # Vector test (dos, fuzzy, gear, rpm, general)
```

## 2. Cơ chế hoạt động 2 pha trên AXI4-Stream (`rf_can_axis_slave`)

- **Pha 1 — Nạp Weight (`s_axis_tuser == 1'b1`)**:
  - Mỗi handshake (`tvalid && tready && tlast`) ghi 1 node 64-bit vào `rf_tree_memory` trong 1 chu kỳ clock.
  - Định dạng `s_axis_tdata[127:0]`:
    - `[63:0]`   : `wt_data` (node 64-bit từ `tree_*.mem`)
    - `[72:64]`  : `wt_addr` (chỉ số node `0..198`)
    - `[77:73]`  : `wt_tree_id` (chỉ số cây `0..20`)

- **Pha 2 — Suy luận CAN Frame (`s_axis_tuser == 1'b0`)**:
  - Định dạng `s_axis_tdata[127:0]`:
    - `[31:0]`   : `timestamp_us` (micro-giây)
    - `[42:32]`  : `arbitration_id` (11-bit)
    - `[47:43]`  : `raw_data_length` (`0..8` byte)
    - `[111:48]` : `data_byte0..data_byte7` (8 byte dữ liệu)
  - Đầu ra: `result_valid`, `is_attack`, `attack_votes[4:0]`, `normal_votes[4:0]`, `error`, `core_busy`, `ipcore_cycles[9:0]`.

> **Lưu ý**: `rf_tree_memory.sv` mặc định là RAM ghi động; nếu muốn nạp tĩnh khi mô phỏng nhanh không qua AXI-Stream, có thể truyền define `+define+SIM_PRELOAD_MEM`.
