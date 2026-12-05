# 01 — Kiến trúc phần cứng `rf_can_core_top`

## 1. Sơ đồ khối

```mermaid
flowchart LR
    A["CAN Frame<br/>timestamp, ID, DLC, 8 bytes"] --> B["can_frame_preprocessor<br/>3-stage pipeline"]
    B -->|"6 features"| C["rf_feature_scaler"]
    C --> D["rf_random_forest_classifier"]
    W["Weight Load<br/>wt_wr_en / tree_id / addr / data"] --> D
    D --> T0["rf_single_tree #0"]
    D --> T1["rf_single_tree #1"]
    D --> Tn["... #20"]
    T0 --> V["Majority Voting<br/>21 cây"]
    T1 --> V
    Tn --> V
    V --> O["is_attack, attack_votes, normal_votes, done"]
```

## 2. Các module chính

| Module | Chức năng |
|---|---|
| `rf_can_pkg.sv` | Tham số chung (`NUM_TREES=21`, `TREE_DEPTH=199`, `NODE_WIDTH=64`) và struct `rf_node_t` |
| `rf_can_core_top.sv` | FSM điều phối `ST_IDLE → ST_PREPROC → ST_RF`, cổng nạp weight runtime |
| `can_frame_preprocessor.sv` | Pipeline 3 chu kỳ trích xuất 6 đặc trưng (time delta, ID, DLC, payload...) |
| `rf_feature_scaler.sv` | Chuyển đặc trưng sang fixed-point |
| `rf_random_forest_classifier.sv` | 21 cây chạy song song + bỏ phiếu đa số |
| `rf_single_tree.sv` | FSM duyệt node từ gốc tới lá |
| `rf_tree_memory.sv` | Bộ nhớ 199 × 64-bit / cây (RTL: RAM tổ hợp; ASIC: 2 × `MEM1_256X32`) |
| `rf_node_decoder.sv` | Tách các trường của node 64-bit |
| `rf_feature_selector.sv` | Mux 6→1 chọn đặc trưng theo `feature_idx` |
| `rf_threshold_comparator.sv` | So sánh ngưỡng unsigned |
| `rf_can_axis_slave.sv` | (Tuỳ chọn FPGA) Wrapper AXI4-Stream 128-bit |

## 3. Cơ chế 2 pha

1. **Phase 1 — Nạp trọng số**: `wt_wr_en=1`, ghi `wt_data[63:0]` vào node `wt_addr` của cây `wt_tree_id` (mỗi chu kỳ 1 node; tổng 21 × 199 = 4179 node).
2. **Phase 2 — Suy luận**: `valid_in=1` cùng khung CAN → sau tiền xử lý, 21 cây duyệt song song → `done`, `is_attack`, `attack_votes`, `normal_votes`.

## 4. Định dạng node 64-bit

| Bit | Trường | Ý nghĩa |
|---|---|---|
| `[63:56]` | `node_id` | Chỉ số node |
| `[55:53]` | `feature_idx` | Đặc trưng dùng để so sánh (0..5) |
| `[52:26]` | `threshold` | Ngưỡng 27-bit fixed-point |
| `[25:18]` | `right_child` | Node con phải |
| `[17:10]` | `left_child` | Node con trái |
| `[9:2]` | `node_type` | `0x01` = lá Attack, `0x00` = lá Normal / node trong |
| `[1:0]` | reserved | — |

## 5. Khác biệt RTL gốc và RTL tổng hợp

| | `CANBus_rtl` (FPGA/Sim) | `CANBus_syn` (ASIC) |
|---|---|---|
| Bộ nhớ cây | RAM đọc tổ hợp | 2 × `MEM1_256X32` (đọc đồng bộ 1 chu kỳ) |
| FSM `rf_single_tree` | Đọc node cùng chu kỳ | Thêm trạng thái `ST_MEM_READ` chờ dữ liệu SRAM |
| Mục đích | UVM, FPGA PYNQ-Z2 | Genus/Innovus |
