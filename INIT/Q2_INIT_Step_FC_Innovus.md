# Q2 — INIT là bước gì? (Fusion Compiler & Innovus)

Bước INIT trong flow PnR, vị trí của nó so với Floorplan và PG.
Nguồn: Synopsys.ai Copilot (SolvNet) và Cadence ASK — 05/12/2026.

## Trả lời

Thứ tự flow: **INIT → Floorplan → PG**.

### 1. INIT: đọc dữ liệu vào tool và kiểm tra

- Đọc thư viện (tech, NDM/LEF, `.lib`, RC model), netlist, SDC, UPF và DEF từ top đẩy xuống (die size, vị trí pin).
- Mục đích chính là **bắt lỗi khi đọc**:
  - Netlist: cell không có trong thư viện (unresolved reference), module bị thiếu.
  - SDC: lệnh không hỗ trợ, gọi tới object không tồn tại.
  - DEF từ top: pin hoặc net không khớp với netlist.
- Với mỗi error / warning phải lấy feedback:
  - **Bỏ qua được:** ghi lý do và waive.
  - **Không bỏ qua được:** sửa input hoặc chỉnh setting (search path, thư viện, app option...) để lần đọc sau sạch lỗi.
- Kết quả: design đã có đủ thư viện, netlist, constraint, **chưa có floorplan**.

### 2. Floorplan: dựng khung vật lý

- Xếp macro vào design, đảm bảo không có macro nào nằm ngoài core.
- Tạo keepout margin / halo quanh macro, bound / region, placement và routing blockage.
- Kiểm tra:
  - **tCIC** — bộ rule floorplan của TSMC.
  - Narrow channel giữa các macro.
  - Swimming pool (vùng trống bị kẹt giữa các macro).
  - Macro nằm ngoài core.
  - Macro overlap nhau.

### 3. PG (Power Ground)

- Sau khi xong floorplan thì dựng mạng nguồn: ring, stripe / mesh, rail cho standard cell, và nối PG vào macro.

## Ghi chú theo tool

| | Cadence Innovus | Synopsys Fusion Compiler |
|---|---|---|
| Lệnh / tên bước | `init_design` là lệnh thật | **Không có** lệnh `init_design` (báo "Unknown keyword"). Tài liệu gọi là **"Preparing the Design"** |
| Việc làm trong INIT | Nạp dữ liệu timing khai báo qua `read_mmmc`, gắn vào netlist; gắn analysis view với power domain (nếu có); chạy kiểm tra tính nhất quán → design "ready for use" | `create_lib` (design library + tech file + NDM reference lib), đọc netlist, SDC, UPF, thiết lập scenario (mode / corner) |
| Không thuộc INIT | Tạo floorplan (`floorPlan` / `create_floorplan`), đặt macro — là bước sau | Tạo die/core (`initialize_floorplan`), đặt macro, pin, voltage area, power grid — thuộc Floorplan |
| Nạp floorplan có sẵn | Ngay sau `init_design`: `read_def` hoặc `read_floorplan` | — |

- **Tên "init" bên Synopsys** _(chưa được SolvNet xác nhận chi tiết)_: trong bộ script Reference Methodology (RM) của ICC2/FC, bước đầu thường đặt tên `init_design` (`init_design.tcl`). Đây chỉ là tên bước của script, không phải lệnh của tool.
- **PG thuộc bước nào:** nhiều flow (kể cả RM của Synopsys) coi power plan là phần cuối của Floorplan. Flow ở các công ty hiện nay thường tách INIT, Floorplan, PG thành 3 bước riêng — thứ tự vẫn như nhau.
