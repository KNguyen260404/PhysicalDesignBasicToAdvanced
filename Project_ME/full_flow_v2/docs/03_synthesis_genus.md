# 03 — Tổng hợp logic với Genus (`CANBus_syn`)

## 1. Chuẩn bị RTL cho ASIC

- Thư mục `CANBus_syn/src/` là bản sao của RTL, **chỉ khác** ở `rf_tree_memory.sv` và `rf_single_tree.sv`:
  - Bộ nhớ 199 × 64-bit mỗi cây được hiện thực bằng **2 macro `MEM1_256X32`** (`u_sram_lo` giữ bit `[31:0]`, `u_sram_hi` giữ bit `[63:32]`) → **42 macro** cho 21 cây.
  - SRAM đọc đồng bộ nên FSM cây thêm trạng thái **`ST_MEM_READ`** (chờ 1 chu kỳ).
- `CANBus_rtl` và `CANBus_uvm` giữ nguyên để không ảnh hưởng kết quả kiểm chứng.

## 2. File cấu hình

| File | Nội dung |
|---|---|
| `run_genus.tcl` | Đọc thư viện, elaborate, `syn_generic` → `syn_map` → `syn_opt`, xuất netlist & report |
| `mmmc.tcl` | Library sets / RC corner / delay corner (`DC_MAX` setup, `DC_MIN` hold) |
| `constraints.sdc` | Clock `clk` 100 MHz (10 ns), input/output delay, uncertainty |

## 3. Kết quả (Genus 23.10)

| Chỉ số | Giá trị |
|---|---|
| Số macro `MEM1_256X32` | 42 |
| Diện tích macro | 2,048,163.9 µm² |
| **Tổng diện tích** | **2,075,787.9 µm²** |
| Timing | MET @ 100 MHz (slack dương, xem `reports/final_timing.rpt`) |
| Công suất | ~4.50 W (leakage 4.2 W từ 42 macro theo `.lib`) |

Report nằm trong `CANBus_syn/reports/` (`final_area.rpt`, `final_timing.rpt`, `final_power.rpt`, `final_gates.rpt`, `violations.rpt`).

## 4. Lệnh chạy

```bash
cd CANBus_syn
genus -f run_genus.tcl | tee logs/genus.log
```
