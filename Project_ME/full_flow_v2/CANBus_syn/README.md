# CANBus Synthesis (`full_flow/CANBus_syn`)

Tổng hợp RTL (`rf_can_core_top`) bằng **Cadence Genus Common UI (23.x)** trên công nghệ **45nm (`gsclib045`)**, sử dụng **42 macro SRAM `MEM1_256X32`** (2 macro 256×32 ghép thành 256×64 cho mỗi cây trong 21 cây).

## Chạy tổng hợp trên server

```bash
cd /home/thangdtc.23ce/full_flow/CANBus_syn
genus -f run_genus.tcl | tee logs/genus.log
```

## Kết quả xuất ra
- `outputs/rf_can_core_top.vg`: Gate-level netlist
- `outputs/rf_can_core_top.sdc`: Constraints sau tổng hợp
- `outputs/rf_can_core_top.sdf`: Timing SDF cho gate-level simulation
- `outputs/rf_can_core_top_innovus`: Database chuyển sang `CANBus_pnr` (Innovus)
- `reports/final_timing.rpt`, `final_area.rpt`, `final_power.rpt`, `final_gates.rpt`, `violations.rpt`
