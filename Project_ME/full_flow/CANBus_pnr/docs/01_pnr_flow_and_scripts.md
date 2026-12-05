# Tài liệu Luồng PnR & Giải thích Script (`CANBus_pnr`)

Tài liệu này giải thích chi tiết từng script **Cadence Innovus Stylus (Common UI)** cho thiết kế **`rf_can_core_top`** (công nghệ 45nm `gsclib045` + **42 macro SRAM `MEM1_256X32`**).

---

## 1. Sơ đồ luồng thực thi

```text
00_init.tcl ──► 01.1_floorplan.tcl ──► 01.2_place_macros.tcl
                                                │
04_finish_export.tcl ◄── 03.2_route.tcl ◄── 03.1_cts.tcl ◄── 02.2_placement.tcl ◄── 02.1_power_grid.tcl
```

---

## 2. Chi tiết từng Script & Ý nghĩa lệnh

### `00_init.tcl` — Khởi tạo thiết kế
- `set_db init_power_nets {VDD}` / `init_ground_nets {VSS}`: Khai báo net nguồn/đất toàn cục **trước** khi `init_design`.
- `read_mmmc mmmc_innovus.tcl`: Nạp các góc phân tích timing/RC (`SETUP` dùng `slow.lib` + `RC_WORST @ 125°C`, `HOLD` dùng `fast.lib` + `RC_BEST @ 0°C`) và ràng buộc `rf_can_core_top.sdc` (clock `clk` 100 MHz).
- `read_physical -lef`: Nạp thông tin hình học, layer kim loại, chân pin của standard cell (`gsclib045.fixed.lef`) và SRAM macro (`MEM1_256X32.lef`).
- `read_netlist ... -top rf_can_core_top` + `init_design`: Nạp netlist sau tổng hợp từ Genus và liên kết với thư viện vật lý/timing.
- `get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}`: Liệt kê đúng **42 macro SRAM** (2 macro/cây × 21 cây).

### `01.1_floorplan.tcl` — Tạo khung Core/Die & Nối nguồn toàn cục
- `create_floorplan -core_margins_by die -core_density_size {1.0 0.45 25.0 25.0 25.0 25.0}`: Tạo chip vuông (aspect `1.0`), mật độ mục tiêu `0.45` (để đủ chỗ cho 42 macro + khe đi dây) và chừa `25 µm` mỗi cạnh cho Power Ring & IO.
- `connect_global_net`: Nối tất cả chân `VDD`/`VSS` của standard cell, macro SRAM và tie-hi/tie-lo vào lưới nguồn toàn cục.

### `01.2_place_macros.tcl` — Đặt 42 Macro SRAM, Halo & IO Pins
- Nếu có `outputs/floorplan_manual.fp` (đã chỉnh tay trên GUI), script tự nạp lại; nếu chưa có thì tự xếp 42 macro vào các cột trái/phải.
- `set_db $macros .place_status fixed`: Khóa cứng tọa độ macro để các bước Place/CTS/Opt sau không tự ý dịch chuyển macro.
- `snap_floorplan -all`: Ép tọa độ macro và mép Core khớp chính xác vào **Placement Grid** của công nghệ.
- `create_place_halo -all_blocks -halo_deltas {6.0 6.0 6.0 6.0}`: Tạo vùng đệm `6 µm` quanh mỗi macro, cấm standard cell đặt sát chân pin của SRAM.
- `split_row`: Cắt các hàng standard cell (`CoreSite`) ở những chỗ bị macro chiếm chỗ.
- `assign_io_pins -pins *`: Tự động rải 214 chân IO ra 4 cạnh Die.

### `02.1_power_grid.tcl` — Tạo lưới nguồn (Power Grid)
- `add_rings -type core_rings`: Tạo vòng nguồn chính `VDD`/`VSS` bao quanh Core (`Metal5` ngang, `Metal6` dọc).
- `add_rings -type block_rings -around each_block`: Tạo vòng nguồn riêng bao quanh từng macro `MEM1_256X32`.
- `add_stripes`: Rải các thanh nguồn dọc (`Metal6`) và ngang (`Metal5`) cách nhau `100 µm` khắp Core.
- `route_special -connect {block_pin core_pin} -core_pin_target {first_after_row_end}`: Nối chân nguồn của 42 macro (`block_pin`) và thanh nguồn `Metal1` của standard cell (`core_pin`) vào lưới nguồn, đồng thời dừng `Metal1 followpin` tại mép macro.

### `02.2_placement.tcl` — Đặt Standard Cells & Tối ưu Pre-CTS
- `place_opt_design`: Đặt toàn bộ standard cell (~6.611 cell) vào vùng trống giữa các macro và tối ưu timing trước khi có cây clock.
- `place_detail`: Hợp lệ hóa (legalize) toàn bộ standard cell về đúng hàng `CoreSite`, đảm bảo `0 overlap`.

### `03.1_cts.tcl` — Tổng hợp cây Clock (CTS)
- `set_db cts_target_max_transition_time 0.25` / `cts_target_skew 0.15`: Đặt mục tiêu độ dốc và độ lệch pha cho cây clock.
- `clock_opt_design`: Lệnh CTS chuẩn cho luồng PODv2 trên Innovus 23.3 — tự động chèn clock buffer (`BUFX*`), cân bằng độ trễ tới 903 Flip-Flop + 42 chân clock của SRAM, và tối ưu timing sau CTS.

### `03.2_route.tcl` — Đi dây chi tiết & Tối ưu Post-Route
- `route_design`: Chạy **NanoRoute** đi dây kim loại thật (`Metal1..Metal9`) cho toàn bộ net tín hiệu và clock.
- `opt_design -post_route`: Tối ưu **Setup** sau khi có RC dây thật.
- `opt_design -post_route -hold`: Tối ưu **Hold** (chèn delay buffer nếu đường truyền quá nhanh ở góc `fast.lib`).

### `04_finish_export.tcl` — Hoàn thiện & Xuất GDSII
- `add_fillers`: Chèn cell đệm `FILL*` lấp đầy các khoảng trống trên hàng standard cell (đảm bảo mật độ N-well/poly liên tục).
- `check_drc` & `check_connectivity`: Kiểm tra lần cuối trước khi xuất.
- `write_netlist`, `write_sdc`, `write_stream`: Xuất netlist sau P&R, SDC và file layout **GDSII** (`outputs/rf_can_core_top.gds`).
