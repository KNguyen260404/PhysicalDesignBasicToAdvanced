# CANBus Place & Route (`full_flow/CANBus_pnr`)

Thư mục P&R bằng **Cadence Innovus Stylus (Common UI)** cho **`rf_can_core_top`** (45nm `gsclib045` + **42 macro `MEM1_256X32`**), chia nhỏ thành **11 bước độc lập**, mỗi bước đều có **lệnh check tự động**, `gui_fit`, và lưu DB checkpoint (`outputs/*.invs`).

## Thứ tự chạy từng bước trên Innovus Stylus

```bash
cd /home/thangdtc.23ce/full_flow/CANBus_pnr
innovus -stylus
```

| Bước | Script | Thao tác vật lý | Check tự động ngay sau bước |
|---|---|---|---|
| **00** | `source 00_init.tcl` | Nạp MMMC, LEF (`gsclib045` + `MEM1_256X32`), Netlist | Đếm đủ 42 macro |
| **01.1** | `source 01.1_floorplan.tcl` | Tạo Core/Die (util `0.45`, margin `25 µm`), nối global `VDD`/`VSS` | `gui_fit` |
| **01.2** | `source 01.2_place_macros.tcl` | Đặt 42 macro (tự đọc `floorplan_manual.fp` nếu có), khóa `fixed`, `snap_floorplan`, Halo `6 µm`, `split_row` | `check_floorplan`, `check_place` (`Placed = 42`, `0 overlap`) |
| **01.3** | `source 01.3_io_pins.tcl` | Xếp 214 IO pins ra 4 cạnh Die | Unplaced IO = `0`, `check_floorplan`, `check_drc` |
| **02.1** | `source 02.1_power_rings_stripes.tcl` | Tạo Core Ring, Block Ring quanh 42 macro, Stripes `M5/M6` | `check_drc` (Rings/Stripes) |
| **02.2** | `source 02.2_power_route_special.tcl` | `route_special` nối nguồn macro (`block_pin`) & followpin (`core_pin`) dừng ở mép macro | `check_drc`, `check_connectivity -type special` |
| **02.3** | `source 02.3_place_stdcells.tcl` | Đặt toàn bộ standard cells (`place_opt_design` + `place_detail`) | `check_place`, `report_congestion`, `time_design -pre_cts` |
| **03.1** | `source 03.1_cts.tcl` | Tổng hợp cây clock (`clock_opt_design`) | `check_place`, `report_clock_trees`, `time_design -post_cts` (setup/hold) |
| **03.2** | `source 03.2_route.tcl` | Đi dây chi tiết NanoRoute (`route_design`) | `time_design -post_route` (setup/hold), `check_drc`, `check_connectivity` |
| **03.3** | `source 03.3_post_route_opt.tcl` | Tối ưu Setup & Hold sau đi dây (`opt_design -post_route` + `-hold`) | `check_place`, `time_design` (setup/hold), `check_drc`, `check_connectivity` |
| **04** | `source 04_finish_export.tcl` | Chèn `FILL*`, kiểm tra DRC/Connectivity cuối, xuất Netlist/SDC/GDSII | `check_drc`, `check_connectivity` |
