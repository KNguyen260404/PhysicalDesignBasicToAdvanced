# PhysicalDesignBasicToAdvanced

Ghi chú Physical Design từ cơ bản đến nâng cao, tập trung vào tool Synopsys (ICC2, Fusion Compiler, PrimeTime, Formality, ICV, SpyGlass).

## Cấu trúc thư mục (theo thứ tự flow)

| # | Thư mục | Nội dung |
|---|---------|----------|
| 1 | [SPYGLASS](SPYGLASS/README_SPYGLASS.md) | Lint, CDC/RDC, kiểm tra RTL & constraint |
| 2 | [SDC](SDC/README_SDC.md) | Timing constraints: clock, IO delay, exception |
| 3 | [Synthesis](Synthesis/README_SYNTHESIS.md) | RTL → gate-level netlist |
| 4 | [LowPower](LowPower/README_LOWPOWER.md) | UPF, power domain, isolation, level shifter |
| 5 | [INIT](INIT/) | Đọc data vào tool (lib, netlist, SDC, UPF, DEF) và check lỗi khi đọc. Q&A: [Q1](INIT/Q1_Inputs%26Outputs_FC_Innovus.md) · [Q2](INIT/Q2_INIT_Step_FC_Innovus.md) · [Q3](INIT/Q3_PG_Power_Ground_FC_Innovus.md) |
| 6 | [Floorplan](Floorplan/README_FLOORPLAN.md) | Die/core, macro, pin, blockage |
| 7 | [PowerPlan](PowerPlan/README_POWERPLAN.md) | Ring, mesh, rail, PG connectivity |
| 8 | [Placement](Placement/README_PLACEMENT.md) | Đặt cell, tối ưu timing / congestion |
| 9 | [CTS](CTS/README_CTS.md) | Clock tree, skew, latency, manual CTS |
| 10 | [Route](Route/README_ROUTE.md) | Global / detail route, post-route opt |
| 11 | [STA](STA/README_STA.md) | Setup/hold, MCMM, OCV |
| 12 | [ETM](ETM/README_ETM.md) | Extracted timing model cho hierarchical flow |
| 13 | [ECO](ECO/README_ECO.md) | Timing / DRC / functional ECO |
| 14 | [PV](PV/README_PV.md) | DRC, LVS, antenna |
| 15 | [FV](FV/README_FV.md) | Formal verification (LEC) |
