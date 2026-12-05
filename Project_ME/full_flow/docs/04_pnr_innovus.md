# 04 — Place & Route với Innovus (`CANBus_pnr`)

## 1. Luồng 11 bước

```mermaid
flowchart LR
    A["00 Init"] --> B["01.1 Floorplan"] --> C["01.2 Macro"] --> D["01.3 IO Pins"]
    D --> E["02.1 Ring/Stripe"] --> F["02.2 Special Route"] --> G["02.3 Placement"]
    G --> H["03.1 CTS"] --> I["03.2 NanoRoute"] --> J["03.3 Post-Route Opt"] --> K["04 Filler & Export"]
```

| Bước | Script | Nội dung chính | Check bắt buộc |
|---|---|---|---|
| 00 | `00_init.tcl` | Đọc MMMC (`mmmc_innovus.tcl`), LEF, netlist Genus | `check_design` |
| 01.1 | `01.1_floorplan.tcl` | `create_floorplan`, `connect_global_net VDD/VSS` | `check_floorplan` |
| 01.2 | `01.2_place_macros.tcl` | Đặt 42 macro, `place_halo`, `route_halo`, `split_row`, khoá `fixed` | `check_drc` |
| 01.3 | `01.3_io_pins.tcl` | 214 pin: 114 cạnh dưới (`Metal2`), 100 cạnh phải (`Metal3`) | `check_pin_assignment` |
| 02.1 | `02.1_power_rings_stripes.tcl` | Core ring `M5/M6`, stripe dọc `M4` (60 µm), ngang `M5` (80 µm) | `check_drc` = 0 |
| 02.2 | `02.2_power_route_special.tcl` | `core_pin -core_pin_target none` + `update_power_vias M1→M4` nối macro | `check_drc`, `check_connectivity -type special` |
| 02.3 | `02.3_place_stdcells.tcl` | `place_opt_design` + `place_detail` | `check_place`, `time_design -pre_cts` (**không** check DRC) |
| 03.1 | `03.1_cts.tcl` | `clock_opt_design` (skew ≤ 0.15 ns, slew ≤ 0.25 ns) | `report_clock_trees`, `time_design -post_cts` |
| 03.2 | `03.2_route.tcl` | `route_design` (NanoRoute timing-driven) | `check_drc`, `check_connectivity` |
| 03.3 | `03.3_post_route_opt.tcl` | `opt_design -post_route` (+ `-hold`) | Timing, DRC, area, power |
| 04 | `04_finish_export.tcl` | `add_fillers`, xuất netlist/LVS netlist/SDC/GDS | `check_drc`, `check_connectivity` |

## 2. Kết quả sign-off

| Chỉ số | Giá trị |
|---|---|
| Die | 2680 × 2678.43 µm |
| Instances | 8,110 |
| Tổng diện tích cell + macro | 2,074,204.8 µm² |
| DRC sau `03.2` / `03.3` | **0 Viols** |
| Setup slack (post-route) | **+2.060 ns** @ 100 MHz |
| Clock tree | 945 sinks, 67 buffer (453.15 µm²), 0 violation, slew trunk/leaf 0.199/0.246 ns |
| Power | 4518.6 mW (Internal 315.6, Switching 3.0, Leakage 4200.0) |

## 3. Hướng cải thiện

- **Utilization**: Floorplan hiện đặt mật độ 30% → die khá lớn. Có thể giảm về ~1850 × 1850 µm (60–65%) với macro xếp lưới đều để rút ngắn dây clock (max source-sink hiện 1950 µm).
- Dọn PG boundary pin dư (`check_connectivity` còn báo ở mép die).
- Thêm SI-aware routing (`route_design_with_si_driven true`) và phân tích IR-drop (Voltus) cho bản sign-off đầy đủ.

## 4. Tài liệu chi tiết

- `CANBus_pnr/docs/01_pnr_flow_and_scripts.md` — giải thích từng script
- `CANBus_pnr/docs/02_results_and_metrics.md` — số liệu từng bước
- `CANBus_pnr/docs/03_troubleshooting_and_fixes.md` — lỗi floorplan / CTS / route
- `CANBus_pnr/docs/04_pg_drc_connectivity_debug.md` — nhật ký debug PG & DRC từng lệnh
