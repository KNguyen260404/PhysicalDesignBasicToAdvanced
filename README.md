# PhysicalDesignBasicToAdvanced

Ghi chú Physical Design từ cơ bản đến nâng cao, tập trung vào tool Synopsys (ICC2, Fusion Compiler, PrimeTime, Formality, ICV, SpyGlass).

## Cấu trúc thư mục (theo thứ tự flow)

| # | Thư mục | Nội dung |
|---|---------|----------|
| 1 | [SPYGLASS](SPYGLASS/README_SPYGLASS.md) | Lint, CDC/RDC, kiểm tra RTL & constraint |
| 2 | [SDC](SDC/README_SDC.md) | Timing constraints: clock, IO delay, exception |
| 3 | [Synthesis](Synthesis/README_SYNTHESIS.md) | RTL → gate-level netlist |
| 4 | [LowPower](LowPower/README_LOWPOWER.md) | UPF, power domain, isolation, level shifter |
| 5 | [INIT](INIT/) | Đọc data vào tool (lib, netlist, SDC, UPF, DEF) và check lỗi khi đọc. |
| 6 | [Floorplan](Floorplan/) | Die/core, macro, pin, blockage — [Q1: Floorplan là gì?](Floorplan/Q1_What_is_Floorplan.md), [Q2: Input / Output](Floorplan/Q2_INPUT_OUTPUT_of_Floorplan.md), [Q3: Die / Core size](Floorplan/Q3_Die_Core_Size.md), [Q4: Site / Row / Track / Pitch](Floorplan/Q4_Site_Row_Track_Pitch.md), [Q5: Utilization](Floorplan/Q5_Utilization.md), [Q6: Aspect ratio](Floorplan/Q6_Aspect_Ratio.md), [Q7: Std cell / Macro / IO pad](Floorplan/Q7_StdCell_Macro_IOPad.md) |
| 7 | [PowerPlan](PowerPlan/README_POWERPLAN.md) | Ring, mesh, rail, PG connectivity |
| 8 | [Placement](Placement/README_PLACEMENT.md) | Đặt cell, tối ưu timing / congestion |
| 9 | [CTS](CTS/README_CTS.md) | Clock tree, skew, latency, manual CTS |
| 10 | [Route](Route/README_ROUTE.md) | Global / detail route, post-route opt |
| 11 | [STA](STA/README_STA.md) | Setup/hold, MCMM, OCV |
| 12 | [ETM](ETM/README_ETM.md) | Extracted timing model cho hierarchical flow |
| 13 | [ECO](ECO/README_ECO.md) | Timing / DRC / functional ECO |
| 14 | [PV](PV/README_PV.md) | DRC, LVS, antenna |
| 15 | [FV](FV/README_FV.md) | Formal verification (LEC) |
