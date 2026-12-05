# Tổng hợp Các lỗi đã gặp & Cách khắc phục (`CANBus_pnr`)

Ghi chép lại toàn bộ các vấn đề thực tế gặp phải khi đưa **42 macro `MEM1_256X32`** xuống **Innovus Stylus 23.3** và cách xử lý chuẩn.

---

### Lỗi 1: `place_macro -use_stdcell_blockage` báo lỗi option không hợp lệ
- **Thông báo**: `ERROR: (IMPTCM-48): "-use_stdcell_blockage" is not a legal option for command "place_macro_detail"`.
- **Nguyên nhân**: Innovus Stylus ánh xạ `place_macro` sang `place_macro_detail` vốn không nhận option đó và chỉ tinh chỉnh macro đã đặt sẵn.
- **Cách fix**: Đặt tọa độ trực tiếp bằng thuộc tính Stylus: `set_db $m .location {x y}`, `.orient`, `.place_status fixed`.

---

### Lỗi 2: `get_db insts -if {.is_macro}` trả về `0` (Macro không được đặt vào Core)
- **Hiện tượng**: `check_place` báo `Unplaced = 6280 (BLOCKS = 42)`, nhưng `get_db [get_db insts -if {.is_macro}]` rỗng.
- **Nguyên nhân**: File `MEM1_256X32.lef` khai báo `CLASS BLOCK`, trong Innovus Stylus thuộc tính tương ứng là `.base_cell.class == block` chứ không tự gắn `.is_macro`.
- **Cách fix**: Dùng bộ lọc chuẩn trong `00_init.tcl` và `01.2_place_macros.tcl`:
  ```tcl
  get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}
  ```

---

### Lỗi 3: Không kéo / di chuyển được Macro trên GUI
- **Hiện tượng**: Chọn được macro (`Sel: 1`) nhưng kéo không chạy, hoặc chuột click nhầm vào khung tím `u_rf`.
- **Nguyên nhân**:
  1. Macro đang bị khóa `.place_status fixed`.
  2. Lớp `Module` (`u_rf`) che lên trên làm chuột chọn nhầm.
  3. Phím tắt `m` qua X11 đôi khi không nhận focus.
- **Cách fix**:
  ```tcl
  # Mở khóa để cho phép kéo/di chuyển
  set_db [get_db insts -if {.base_cell.class == block || .base_cell.name == MEM1_256X32}] .place_status placed
  # Tắt chọn nhầm Module Guide
  set_layer_preference node_module -is_selectable 0
  ```
  Sau đó dùng menu **`Edit -> Move`** hoặc nhấn **`q`** gõ tọa độ `X, Y` trực tiếp. Xong việc nhớ khóa lại `.place_status fixed`.

---

### Lỗi 4: `check_place` báo `Overlapping` & `Not Placed on Placement Grid`
- **Hiện tượng**: `Overlapping with other instance: 319` hoặc `527` sau `place_opt_design`.
- **Nguyên nhân**:
  1. Tọa độ macro kéo tay chưa căn đúng bước lưới `CoreSite`.
  2. Chạy đè `02` lên session cũ còn sót cell/wire từ lần chạy trước.
  3. Sau `place_opt_design`, một số buffer mới thêm chưa được legalize.
- **Cách fix**:
  - Chạy `snap_floorplan -all` + `create_place_halo` + `split_row` ở Bước `01.2`.
  - Nếu chạy lại trên session cũ: chạy `delete_routes` và unplace standard cells trước.
  - Luôn chạy **`place_detail`** ngay sau `place_opt_design` → đạt `0 overlap`.

---

### Lỗi 5: `ccopt_design` báo lỗi `PODv2` trên Innovus 23.3
- **Thông báo**: `ERROR: (IMPCCOPT-2440): The input db is PODv2. Please try clock_opt_design.`
- **Nguyên nhân**: `place_opt_design` trong Innovus 23.3 dùng database PODv2, yêu cầu lệnh CTS đồng bộ là `clock_opt_design`.
- **Cách fix**: Thay `ccopt_design` + `opt_design -post_cts` bằng **`clock_opt_design`** trong `03.1_cts.tcl`.

---

### Lỗi 6: `check_drc` ở Bước `02` báo `1000 Viols` trên `Metal1..Metal9`
- **Nguyên nhân**: `place_opt_design` ở Bước `02` mới chạy **TrialRoute** (ước lượng nhanh để tính timing/congestion), chưa chạy **NanoRoute** (`route_design`) ở Bước `03`.
- **Cách fix**: Không dùng `check_drc` toàn chip để đánh giá Bước `02` (chỉ kiểm `check_place`, `report_congestion`, `time_design -pre_cts`). Chỉ chạy `check_drc` toàn chip sau `route_design`.

---

### Lỗi 7: Post-Route Hold Violation (`WNS = -0.121 ns`, `1558` paths)
- **Nguyên nhân**: `opt_design -post_route` mặc định chỉ sửa Setup, chưa sửa Hold.
- **Cách fix**: Chạy thêm **`opt_design -post_route -hold`** (đã tích hợp vào `03.2_route.tcl`).

---

### Lỗi 8: Post-Route `check_drc` báo `1000 Metal1 Short` & `check_connectivity` báo `VDD dangling wire`
- **Nguyên nhân**: Lệnh `route_special -connect {block_pin core_pin}` kéo các thanh nguồn `Metal1` (`followpin`) đi xuyên qua phần thân của 42 macro `MEM1_256X32` và để lại các đoạn `followpin` lơ lửng ở các mảnh row ngắn.
- **Cách fix**:
  ```tcl
  delete_routes -shapes followpin
  route_special -connect {core_pin} -nets {VDD VSS} -core_pin_target {first_after_row_end} -allow_jogging true -allow_layer_change true
  ```
  (Đã cập nhật `-core_pin_target {first_after_row_end}` vào `02.1_power_grid.tcl`.)
