# README_FLOORPLAN_QUESTIONS

Bộ câu hỏi học **Floorplan** — từ dễ đến khó (30 câu).

Nguồn tham khảo:
- **[Drive]** `PD_fundamental_v4_20251215.docx` (list câu hỏi) + `PD_fundamental_answer_v1.pdf` (Alchip Training Week02 — FP basic concepts; Week07 — Macro Placement Guideline).
- **[SN]** Synopsys.ai Copilot — các topic & lệnh floorplan của Fusion Compiler.
- **[CA]** Cadence ASK AI Assistant — check & best practice floorplan trong Innovus.

---

## Level 1 — Cơ bản (khái niệm)

1. Floorplan là gì? Nó nằm ở đâu trong flow PnR (sau INIT, trước PG / Placement)? Mục tiêu của floorplan là gì? [Drive]
2. Input và output của bước floorplan là gì? Ý nghĩa của từng file input (netlist, LEF, tech file, lib, SDC, UPF, DEF từ top)? [Drive]
3. Die size và Core size khác nhau thế nào? Core-to-IO (core offset) là gì? [Drive]
4. Site, Row, Routing track, Pitch là gì? Lấy các thông tin này ở đâu (tech LEF / tech file)? Vì sao chiều cao std cell phải là bội số của row? [Drive]
5. Utilization là gì? Công thức tính? Utilization ban đầu thường chọn khoảng bao nhiêu và vì sao không nên quá cao? [Drive]
6. Aspect ratio là gì? Ảnh hưởng thế nào đến routing (tỉ lệ track ngang/dọc)? [SN]
7. Standard cell, hard macro, soft macro, IO pad khác nhau thế nào? [Drive]
8. Physical-only cell là gì? Endcap (boundary), Well-tap, Decap, Filler dùng để làm gì và được chèn ở bước nào? [Drive] [SN]

## Level 2 — Thao tác floorplan (lệnh & khái niệm thực hành)

9. Tạo die/core trong Fusion Compiler và Innovus bằng lệnh gì? (`initialize_floorplan` / `floorPlan` / `create_floorplan`) Các tham số chính? [SN]
10. IO / pin placement: đặt pin của block như thế nào? Pin guide, pin constraint là gì? (`place_pins`, `set_block_pin_constraints`, `set_individual_pin_constraints`, `place_io`) [SN]
11. Vì sao khi làm block-level phải đọc DEF từ top xuống? Cần kiểm tra gì về vị trí pin và kích thước block so với top? [Drive]
12. Halo và Keepout margin là gì? Khác nhau thế nào? Lệnh tạo trong FC (`create_keepout_margin`) và Innovus? [Drive] [SN]
13. Placement blockage có mấy loại (hard / soft / partial)? Mỗi loại dùng khi nào? [Drive] [SN]
14. Routing blockage và routing guide là gì? Khi nào cần dùng? [Drive]
15. Bound / Region (move bound, group bound, exclusive) là gì? Có mấy loại? Dùng để làm gì? [Drive] [SN]
16. Physical status của instance: unplaced, placed, fixed, soft-fixed... Sau khi đặt macro xong phải set status gì và vì sao? [Drive]

## Level 3 — Macro placement & kiểm tra chất lượng floorplan

17. Các guideline đặt macro (SRAM): vì sao nên đặt macro sát cạnh/góc core, chừa vùng std cell liên tục ở giữa, tránh đặt macro giữa core? [Drive — Week07]
18. Chọn orientation cho macro như thế nào? Vì sao pin macro nên quay về phía vùng std cell, và pin của 2 macro nối nhau nên quay vào nhau? [Drive — Week07]
19. Flyline là gì? Dùng flyline để quyết định vị trí macro (gần IO / gần macro liên quan) như thế nào? Vì sao phải tránh kết nối chéo (crisscross) giữa các macro? [Drive — Week07]
20. Narrow channel là gì? Gây ra những vấn đề gì (DRC, IR drop, crosstalk, congestion, trapped cell)? Cách xử lý (nới rộng, abut macro, hard/partial blockage)? [SN]
21. Chimney, notch, swimming pool / dead area là gì? Vì sao cần tránh? [Drive — Week07] [CA]
22. Macro nằm ngoài core, macro overlap, macro không on-grid — kiểm tra bằng lệnh gì? (`check_physical_constraints`, `report_placement` FC; `checkFPlan`, `checkDesign -floorplan` Innovus) [SN] [CA]
23. Vì sao phải chừa khoảng trống giữa các macro cho VDD/VSS strap? Block công suất cao nên đặt ở đâu so với power pad (IR drop, EM)? [Drive — Week07]
24. Tự động lấp channel hẹp bằng blockage như thế nào? (FC: `plan.place.auto_create_blockages`, `identify_channels`; Innovus: `finishFloorplan -fillPlaceBlockage`, `checkFPlan -narrow_channel`) [SN] [CA]

## Level 4 — Nâng cao (advanced node, low power, hierarchical)

25. tCIC (TSMC) là gì? Gồm những rule floorplan nào (khoảng cách macro, boundary, tap…)? Kiểm tra bằng cách nào? [User / TSMC]
26. Floorplan rule ở advanced node (5nm/7nm): area, enclosure, spacing, halo, width, density rule là gì? Kiểm tra và tự sửa bằng `check_floorplan_rules` / `fix_floorplan_rules` như thế nào? FinFET grid (`check_finfet_grid`) là gì? [SN]
27. Voltage area (multi-voltage) là gì? Liên quan UPF/power domain thế nào? Khi đặt voltage area cần chú ý gì (guard band, level shifter, isolation cell ở biên)? [Drive] [SN]
28. Hierarchical floorplan: partitioning / budgeting / block shaping là gì? (`shape_blocks`, `set_shaping_options`, `report_block_shaping`) Input/output của bước budgeting? [Drive] [SN]
29. Abstract / frame view / ETM được dùng thế nào ở floorplan cấp top? [Drive] [SN]
30. Làm sao đánh giá một floorplan "đủ tốt" trước khi qua PG / Placement? Liệt kê checklist: utilization, congestion map sớm, flyline, channel, tCIC, out-of-core/overlap, pin, timing ước lượng (`check_design -checks dp_pre_...`, early placement + congestion). [Drive] [SN] [CA]
