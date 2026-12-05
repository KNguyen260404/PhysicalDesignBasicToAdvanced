# Hướng dẫn Placement Chi tiết (`CANBus_pnr/placement/`)

Bộ script chia nhỏ đúng theo **8 bước Placement Flow** cho **Innovus Stylus Common UI (`innovus -stylus` 23.30)** để bạn chạy từng pha và quan sát sự thay đổi của cell, timing và congestion.

## Đối chiếu Legacy UI (Slide) ↔ Innovus Stylus Common UI (23.30)

| Step | Nội dung trong tài liệu | Lệnh Legacy UI (cũ) | Lệnh Innovus Stylus (mới) | File Script |
|---|---|---|---|---|
| **1** | Pre-Placement Prep | `checkDesign`, `checkFPlan`, `timeDesign -prePlace` | `check_design`, `check_floorplan`, `check_timing`, `time_design -pre_place` | `2.1.1_pre_place_checks.tcl` |
| **2** | Global Placement | `place_design` | `place_design` | `2.2.1_global_placement.tcl` |
| **3 & 6** | Pre-CTS Optimization | `optDesign -preCTS` | `opt_design -pre_cts` | `2.3.1_prects_optimization.tcl` |
| **4 & 5** | Legalization & Detail Place | `refinePlace`, `checkPlace` | `place_detail`, `check_place` | `2.4.1_legalize_and_detail_place.tcl` |
| **7** | Tie Cells / HFNS | `addTieHiLo` | `add_tieoffs` | `2.5.1_additional_tie_cells.tcl` |
| **8** | Placement Verification | `checkPlace`, `timeDesign -preCTS`, `reportCongestion`, `saveDesign` | `check_place`, `time_design -pre_cts`, `report_congestion`, `write_db` | `2.6.1_verify_placement.tcl` |

> **Lưu ý thực tế**: Trong Stylus Common UI, lệnh `place_opt_design` (ở file `02.3_place_stdcells.tcl`) gộp chung Step 2→6 thành một lệnh tự động. Bộ `placement/` này tách riêng `place_design` → `opt_design -pre_cts` → `place_detail` để bạn **nhìn rõ từng pha**. Và nhớ **không chạy `check_drc` sau Placement** vì dây tín hiệu vẫn là TrialRoute nháp.

## Cách chạy

Từ thư mục `CANBus_pnr` (sau khi đã xong `floorplan/1.7.1_verify_pg.tcl`):
```tcl
source placement/2.1.1_pre_place_checks.tcl
source placement/2.2.1_global_placement.tcl
source placement/2.3.1_prects_optimization.tcl
source placement/2.4.1_legalize_and_detail_place.tcl
source placement/2.5.1_additional_tie_cells.tcl
source placement/2.6.1_verify_placement.tcl
```
Hoặc chạy một mạch:
```tcl
source placement/run_placement_all.tcl
```
Xong Placement sạch (`0 overlap`, Setup dương), chạy tiếp `03.1_cts.tcl` → `03.2_route.tcl` → `03.3_post_route_opt.tcl` → `04_finish_export.tcl`.
