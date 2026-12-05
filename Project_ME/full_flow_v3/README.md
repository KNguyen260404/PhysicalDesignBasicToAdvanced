# TinyML CAN-Bus Intrusion Detection — ASIC Full Flow (RTL → UVM → Synthesis → PnR)

Luồng thiết kế ASIC hoàn chỉnh cho IP Core **`rf_can_core_top`**: bộ **tiền xử lý khung CAN** + bộ phân loại **Random Forest 21 cây** phát hiện tấn công trên CAN Bus (DoS, Fuzzy, Gear/RPM Spoofing), hiện thực trên công nghệ **45nm `gsclib045`** bằng bộ công cụ Cadence (Xcelium, Genus, Innovus).

![Flow](https://img.shields.io/badge/Flow-RTL%E2%86%92UVM%E2%86%92Genus%E2%86%92Innovus-blue)
![Tech](https://img.shields.io/badge/Tech-gsclib045%2045nm-green)
![Clock](https://img.shields.io/badge/Clock-100%20MHz-orange)
![DRC](https://img.shields.io/badge/Post--Route%20DRC-0%20Viols-brightgreen)
![UVM](https://img.shields.io/badge/UVM-500%2F500%20Match-brightgreen)

---

## Kết quả nổi bật

| Hạng mục | Kết quả |
|---|---|
| **UVM vs Golden Reference (SW)** | **500/500 (100%)** khớp Label & Exact Vote, 0 UVM error |
| **Functional Coverage** | Phase 1 (Weight Load): **100%** |
| **Synthesis (Genus 23.10)** | 42 × `MEM1_256X32`, tổng diện tích **2,075,787.9 µm²**, timing MET @ 100 MHz |
| **PnR (Innovus 23.30)** | Die `2680 × 2678.43 µm`, **0 DRC** sau NanoRoute & Post-Route Opt |
| **Post-Route Setup Slack** | **+2.060 ns** @ 100 MHz (critical path: bộ trừ 32-bit `timestamp_us`) |
| **Clock Tree** | 945 sinks (903 FF + 42 SRAM), 67 buffers, **0** clock violation, Leaf slew ≤ 0.246 ns |
| **Power (post-route)** | 4.52 W @ 1.08 V (99.9% là leakage của 42 macro SRAM theo `.lib`) |

---

## Cấu trúc thư mục

```text
full_flow/
├── README.md                 # File này
├── docs/                     # Tài liệu tổng quan toàn bộ luồng
│   ├── 01_architecture.md    # Kiến trúc phần cứng, giao tiếp, định dạng node
│   ├── 02_verification_uvm.md# Môi trường UVM, Golden Reference, Coverage
│   ├── 03_synthesis_genus.md # Tổng hợp Genus, SRAM macro, kết quả
│   ├── 04_pnr_innovus.md     # Luồng Innovus 11 bước, kết quả sign-off
│   └── 05_lessons_learned.md # Bài học & lỗi điển hình xuyên suốt dự án
├── CANBus_rtl/               # RTL SystemVerilog gốc (FPGA/Simulation, RAM tổ hợp)
├── CANBus_uvm/               # UVM testbench + Golden Reference Python
├── CANBus_syn/               # RTL cho ASIC (SRAM macro đọc đồng bộ) + script Genus
└── CANBus_pnr/               # Script Innovus Stylus (00 → 04) + docs debug chi tiết
```

---

## Quick Start

### 1. Mô phỏng UVM (Xcelium)
```bash
cd CANBus_uvm/uvm
xrun -64bit -sv -uvm -uvmhome CDNS-1.2 -f filelist.f -top tb_top \
     -coverage all -covdut rf_can_core_top -covtest can_base_test -covoverwrite \
     +UVM_TESTNAME=can_base_test +UVM_VERBOSITY=UVM_LOW -l xrun_uvm.log
```

### 2. Tổng hợp (Genus)
```bash
cd CANBus_syn
genus -f run_genus.tcl | tee logs/genus.log
```

### 3. Place & Route (Innovus Stylus Common UI)
```bash
cd CANBus_pnr
innovus -stylus
```
```tcl
source 00_init.tcl
source 01.1_floorplan.tcl
source 01.2_place_macros.tcl
source 01.3_io_pins.tcl
source 02.1_power_rings_stripes.tcl
source 02.2_power_route_special.tcl
source 02.3_place_stdcells.tcl
source 03.1_cts.tcl
source 03.2_route.tcl
source 03.3_post_route_opt.tcl
source 04_finish_export.tcl
```

> Đường dẫn thư viện (`LIBS`) trong các script đang trỏ tới server `vku-truongsa` — hãy sửa lại cho phù hợp môi trường của bạn.

---

## Tài liệu

| Tài liệu | Nội dung |
|---|---|
| [docs/01_architecture.md](docs/01_architecture.md) | Kiến trúc IP, FSM, pipeline, định dạng node 64-bit |
| [docs/02_verification_uvm.md](docs/02_verification_uvm.md) | UVM testbench, scoreboard, coverage |
| [docs/03_synthesis_genus.md](docs/03_synthesis_genus.md) | Chuyển RAM sang SRAM macro, script & kết quả Genus |
| [docs/04_pnr_innovus.md](docs/04_pnr_innovus.md) | Floorplan, PG, CTS, Route, kết quả sign-off |
| [docs/05_lessons_learned.md](docs/05_lessons_learned.md) | Tổng hợp lỗi & cách khắc phục |
| [CANBus_pnr/docs/04_pg_drc_connectivity_debug.md](CANBus_pnr/docs/04_pg_drc_connectivity_debug.md) | Nhật ký debug PG/DRC chi tiết từng lệnh |

---

## Công cụ & Công nghệ

- **HDL**: SystemVerilog (IEEE 1800-2017), UVM 1.2
- **Simulation**: Cadence Xcelium
- **Synthesis**: Cadence Genus 23.10
- **PnR**: Cadence Innovus 23.30 (Stylus Common UI)
- **Thư viện**: Cadence `gsclib045` (45nm, 1.08 V) + SRAM macro `MEM1_256X32`
- **Model ML**: scikit-learn Random Forest (21 cây, tối đa 199 node/cây)
