# Hướng dẫn Floorplan Chi tiết (`CANBus_pnr/floorplan/`)

Bộ script chia nhỏ từng bước chuẩn theo flow **Define Shape → Place Macros → Create Rows & Tracks → Place IO Ports → Add Physical Cells → Create PG Mesh → Verify PG** cho **Innovus Stylus Common UI (`innovus -stylus`)**.

## Danh sách Script theo từng Step

| Step | File Script | Nội dung thực hiện | DB / Report đầu ra |
|---|---|---|---|
| **1.1.1** | `1.1.1_design_type_and_shape.tcl` | Tạo Core `1800 × 1550 µm` + margin `25 µm` + `connect_global_net` | `outputs/fp_1.1.1_shape.invs` |
| **1.1.2** | `1.1.2_check_utilization.tcl` | Tính `StdCell Util` & `Total Chip Util` theo công thức chuẩn | Console report |
| **1.2.1** | `1.2.1_find_macros.tcl` | Tìm 42 macro `MEM1_256X32`, kiểm kích thước & PG layer | Console report |
| **1.2.2** | `1.2.2_place_macros_grid.tcl` | Xếp 42 macro lưới `4 × 11` (`R0`/`MY`), `snap_floorplan`, place/route halo | `outputs/fp_1.2.2_macros.invs` |
| **1.2.3** | `1.2.3_verify_macros.tcl` | Kiểm tra `42/42 fixed`, `check_floorplan`, `check_place` | Console report |
| **1.3.1** | `1.3.1_create_rows.tcl` | `split_row`, kiểm tra chiều cao `CoreSite` & `0` row đè macro | `outputs/fp_1.3.1_rows.invs` |
| **1.3.2** | `1.3.2_create_tracks.tcl` | Kiểm tra / tạo routing tracks cho từng tầng Metal | Console report |
| **1.4.1** | `1.4.1_place_io_ports.tcl` | Đặt 214 IO pins lên cạnh `TOP` (`Metal2`) & `RIGHT` (`Metal3`) | `outputs/fp_1.4.1_io_pins.invs` |
| **1.5.1** | `1.5.1_add_endcap_tap.tcl` | Kiểm tra & chèn Endcap / Well-Tap (ghi chú Antenna & Filler) | `outputs/fp_1.5.1_phys_cells.invs` |
| **1.6.1** | `1.6.1_pg_rings.tcl` | Tạo Core Ring (`Metal5` H, `Metal6` V) | `outputs/fp_1.6.1_rings.invs` |
| **1.6.2** | `1.6.2_pg_stripes_core_sram.tcl` | Tạo Stripes `Metal4` dọc (`60 µm`) & `Metal5` ngang (`80 µm`) | `outputs/fp_1.6.2_stripes.invs` |
| **1.6.3** | `1.6.3_pg_rails_and_sram_vias.tcl` | `core_pin -core_pin_target none` + `update_power_vias M1→M5` | `outputs/fp_1.6.3_rails_vias.invs` |
| **1.7.1** | `1.7.1_verify_pg.tcl` | Chạy `check_drc` + `check_connectivity -type special`, lọc lỗi `opens` | `outputs/02.2_pg_special.invs` |

## Cách chạy

Từ thư mục `CANBus_pnr`:
```tcl
source 00_init.tcl
# Chạy từng bước một để quan sát trên GUI:
source floorplan/1.1.1_design_type_and_shape.tcl
source floorplan/1.1.2_check_utilization.tcl
...
# Hoặc chạy tự động toàn bộ:
source floorplan/run_floorplan_all.tcl
```
Sau khi `1.7.1` xong (và xử lý khe hẹp nếu có `IMPVFC-200`), chạy tiếp:
```tcl
source 02.3_place_stdcells.tcl
source 03.1_cts.tcl
source 03.2_route.tcl
source 03.3_post_route_opt.tcl
source 04_finish_export.tcl
```
