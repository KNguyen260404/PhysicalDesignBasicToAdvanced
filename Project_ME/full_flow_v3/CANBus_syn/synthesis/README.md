# Hướng dẫn Synthesis Từng Bước (`CANBus_syn/synthesis/`)

Bộ script chia nhỏ đúng theo 6 giai đoạn chuẩn của **Logic Synthesis** trên **Cadence Genus Common UI (23.10)** để dễ theo dõi sự thay đổi ở từng pha (từ RTL → Generic → Mapped → Optimized → Export).

## Bảng ánh xạ Step & Script

| Step | File Script | Lệnh Genus chính | Đầu ra để đối chiếu |
|---|---|---|---|
| **1.1** | `1.1_read_libraries.tcl` | `set_db library`, `lef_library`, `qrc_tech_file` | Log thư viện `slow.lib`, `MEM1_256X32` |
| **1.2** | `1.2_read_rtl.tcl` | `read_hdl -sv -define USE_SRAM_MACRO` | Đọc 10 file `.sv` |
| **2.1** | `2.1_elaborate_and_check.tcl` | `elaborate`, `check_design`, `read_sdc`, `report_timing -lint` | `outputs/${DESIGN}_elab.db` |
| **3.1** | `3.1_syn_generic.tcl` | `syn_generic` (Boolean/Arithmetic opt, CSE) | `reports/generic_datapath.rpt`, `_generic.db` |
| **4.1** | `4.1_syn_map.tcl` | `syn_map` (ánh xạ sang `gsclib045`) | `reports/map_*.rpt`, `_mapped.v`, `_mapped.db` |
| **5.1** | `5.1_syn_opt.tcl` | `syn_opt` (tối ưu PPA: sizing, buffer, fanout, slew) | `outputs/${DESIGN}_opt.db` |
| **6.1** | `6.1_reports_and_export.tcl` | `report_*`, `write_hdl`, `write_sdc`, `write_db`, `write_sdf` | `reports/final_*.rpt`, `violations.rpt`, `outputs/` |

## Cách chạy

### Cách 1: Chạy tương tác từng bước để quan sát kết quả từng pha
```bash
cd /home/thangdtc.23ce/full_flow_v3/CANBus_syn
genus
```
```tcl
source synthesis/1.1_read_libraries.tcl
source synthesis/1.2_read_rtl.tcl
source synthesis/2.1_elaborate_and_check.tcl
source synthesis/3.1_syn_generic.tcl
source synthesis/4.1_syn_map.tcl
source synthesis/5.1_syn_opt.tcl
source synthesis/6.1_reports_and_export.tcl
```

### Cách 2: Chạy toàn bộ tự động
```bash
genus -f synthesis/run_synthesis_all.tcl | tee logs/genus.log
```
