# 05 — Bài học & lỗi điển hình xuyên suốt dự án

| Giai đoạn | Lỗi / Hiện tượng | Nguyên nhân | Cách xử lý |
|---|---|---|---|
| RTL → ASIC | RAM tổ hợp không map được sang SRAM | SRAM chỉ đọc đồng bộ | Tách `CANBus_syn/src`, thêm `ST_MEM_READ` vào FSM cây |
| UVM | Coverage Phase 2 thấp | Bin không thể xảy ra + thiếu mẫu Normal DLC=7 | `ignore_bins` + bổ sung vector |
| Innovus init | `.is_macro` trả về rỗng | LEF khai báo `CLASS BLOCK` | Lọc bằng `.base_cell.class == block` |
| Floorplan | `IMPFP-10013` macro không chia hết site | Kích thước macro `426.965 × 114.215 µm` không là bội `0.19 × 1.71` | Cảnh báo bình thường; dùng `snap_floorplan` + halo `-snap_to_site` |
| PG `02.1` | Spacing `M5/M6`, `MaxViaStack Via4/Via5` | Block ring quá sát; stripe dọc `M6` | Bỏ block ring; stripe dọc `M4`, ngang `M5` |
| PG `02.2` | `MetSpc Metal1/Metal2` trong macro | `-core_pin_target stripe` kéo followpin xuyên macro; còn sót `corewire` | `delete_routes -shapes {followpin blockwire corewire}`; `-core_pin_target none` |
| PG `02.2` | `IMPSR-1254`, 84 PG pin macro hở | Chưa `connect_global_net`; pin macro chỉ ở `M1/M2` | `connect_global_net` + `update_power_vias -bottom_layer Metal1 -top_layer Metal4` |
| PG `02.2` | `MaxStk Via5` | Nối followpin `M1` thẳng ra ring `M6` | Thêm stripe `M4` sát mép thay vì nối ring |
| Placement | `check_drc` 1000 lỗi sau `02.3` | TrialRoute chỉ là dây nháp | Không fix; chỉ check DRC sau NanoRoute |
| CTS | `ccopt_design` lỗi PODv2 | Innovus 23.3 dùng DB PODv2 | Dùng `clock_opt_design` |
| Route | Hold violation | `opt_design -post_route` mặc định chỉ sửa setup | Thêm `opt_design -post_route -hold` |
| Debug | `sh head` lỗi trong Innovus | Shell nội bộ không chạy binary | Đọc report bằng Tcl `open/read/lsearch` |
| GUI | Dấu `X` trắng dù DRC = 0 | Marker do `check_connectivity` vẽ | `delete_markers` rồi `check_drc` lại |
| PG `02.2` (`v2`) | Hàng dọc dấu `X` trắng giữa các thanh `followpin` trong khe hẹp (~18 µm) giữa 2 macro (`check_drc = 0`) | Bước stripe dọc `Metal4` là `60 µm`, khe hẹp lọt giữa 2 cột stripe nên `followpin` bị cô lập (`IMPVFC-200`) | Đọc tọa độ `X` từ `02.2_pg_special_conn.rpt`, thả thêm 1 cặp stripe `Metal4` vào giữa khe + `update_power_vias` |

## Nguyên tắc làm việc rút ra

1. **Check từng sub-step**: sau mỗi script phải đọc `check_drc` / `check_connectivity` / `check_place` trước khi đi tiếp.
2. **Cô lập nguyên nhân**: xoá từng loại shape rồi chạy lại check để biết lỗi do bước nào gây ra.
3. **Đọc tọa độ `Bounds`** trong report và so với `bbox` của macro để biết lỗi nằm ở đâu.
4. **Hiểu giới hạn report**: `Error Limit = 1000` có thể che các loại lỗi phía sau.
5. **Biết khi nào KHÔNG cần fix**: DRC của TrialRoute ở bước placement là bình thường.

## Case study (`v2`): Dấu `X` trắng trên `Metal1 followpin` trong khe hẹp giữa 2 macro (`check_drc = 0`)

- **Hiện tượng**: Sau khi chạy `02.2_power_route_special.tcl`, `check_drc` báo `0 Viols`, nhưng khi zoom vào khe dọc hẹp (~18 µm) giữa 2 macro `MEM1_256X32` lại thấy một hàng dọc dấu `X` trắng nằm ngay giữa từng thanh `Metal1 followpin` nằm ngang.
- **Nguyên nhân**:
  1. Giữa hai macro có một khe dọc hẹp chứa các thanh `Metal1 followpin` (`VDD`/`VSS`) nằm ngang.
  2. Vì bước stripe dọc `Metal4` là `60 µm`, khe hẹp này rơi đúng vào khoảng giữa 2 cột stripe nên **không có bất kỳ stripe `Metal4` nào đi qua nó**.
  3. Khi `02.2_power_route_special.tcl` chạy `check_connectivity -nets {VDD VSS} -type special`, tool phát hiện các thanh `followpin` trong khe này bị cô lập (không chạm vào lưới nguồn `Metal4`) nên vẽ dấu `X` trắng (`IMPVFC-200` open marker) lên giữa từng thanh.
- **Cách kiểm tra & xử lý**:
  1. Chạy `check_connectivity -nets {VDD VSS} -type special -out_file reports/02.2_pg_special_conn.rpt` và lọc dòng `*special routes with opens*` để lấy đúng tọa độ `X` của khe hở.
  2. Thả bổ sung 1 cặp stripe dọc `Metal4` (`VDD`/`VSS`) đi qua giữa khe (`add_stripes ... -number_of_sets 1 -start_offset ...`) rồi chạy `update_power_vias -add_vias 1 -nets {VDD VSS} -bottom_layer Metal1 -top_layer Metal5 -orthogonal_only 1 -area {...}` để nối toàn bộ `followpin` trong khe lên lưới chính.
