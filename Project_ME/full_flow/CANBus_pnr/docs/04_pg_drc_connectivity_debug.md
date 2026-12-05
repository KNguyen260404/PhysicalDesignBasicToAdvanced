# Nhật ký Debug, Đọc Log & Kiểm chứng Full-Flow PnR (`02.1` – `04`)

Tài liệu này ghi chép lại **toàn bộ quá trình đọc log, truy vết nguyên nhân, sửa lỗi DRC / Connectivity và đọc các báo cáo Sign-off** cho khối `rf_can_core_top` (42 macro `MEM1_256X32` trên công nghệ 45nm `gsclib045`, Cadence Innovus 23.30 Common UI) xuyên suốt từ Power Grid (`02.1`–`02.2`) qua Placement (`02.3`), CTS (`03.1`), NanoRoute (`03.2`), Post-Route Opt (`03.3`) tới Export (`04`).

---

## Phần 1: Tóm tắt cô đọng (Quick Reference)

### Bảng tổng hợp lỗi & hướng xử lý

| # | Hiện tượng / Mã lỗi | Nguyên nhân gốc | Cách fix chuẩn | Kết quả |
|---|---|---|---|---|
| 1 | `02.1`: Lỗi spacing `M5/M6` & `MaxViaStack` (`Via4/Via5`) | `block_rings` quanh 42 macro quá sát nhau; stripe dọc `Metal6` xếp chồng via `Via1..Via5` | Bỏ `block_rings`; đổi stripe dọc sang **`Metal4`**, stripe ngang **`Metal5`** | `02.1` đạt **`0 Viols`** DRC |
| 2 | `sh head` trong Innovus báo `cannot execute binary file` | Shell bên trong Innovus không chạy được binary `/bin/head` trực tiếp | Dùng **Pure Tcl** (`open` / `read` / `lrange` / `lsearch`) | Đọc mọi `.rpt` trực tiếp trong console |
| 3 | `02.2`: `MetSpc` (`Metal1: 9`, `Metal2: 1`) đâm vào `u_sram_hi/lo` | `-core_pin_target {stripe}` kéo dài `followpin` xuyên vào bụng macro để tìm stripe `M4`; và `delete_routes -shapes followpin` bỏ sót **`corewire`** | Xóa đủ `{followpin blockwire corewire}`; chạy `route_special -connect {core_pin}` với **`-core_pin_target {none}`** | Sạch toàn bộ `MetSpc` (`0 Viols`) |
| 4 | `IMPSR-1254` & `84` macro PG pin `unconnected` (`220 → 136`) | (a) Chưa chạy `connect_global_net` sau chỉnh floorplan; (b) Pin `VDD/VSS` của `MEM1_256X32` chỉ có ở **`Metal1 Metal2`**, bị `-block_pin_layer_range {Metal3 Metal5}` bỏ qua | Chạy `connect_global_net` cho `*` + dùng **`update_power_vias -add_vias 1 -bottom_layer Metal1 -top_layer Metal4 -orthogonal_only 1`** | **42/42 macro (84 PG pin) nối 100%, `0 Viols` DRC** |
| 5 | `865 Special Wires opens` ở mép trái (`X=25..30`) & `MaxStk Via5` khi nối mép phải ra Ring `M6` | Khe trái `1.8–4.4 µm` hẹp hơn bước stripe `M4` (`X=30.1`); nối thẳng `M1 → M6 Ring` vượt quá `MaxViaStack` | Chặn `pb_left_sliver` + xóa `followpin` lơ lửng ở khe trái; thêm 1 cặp stripe dọc `Metal4` ở mép phải (`X ≈ 2650..2654.4`) | Giảm `opens` từ **`865 → 8`**, không dính `MaxStk Via5` |
| 6 | `15` đoạn `Metal5` stripe lơ lửng ở `X=1331..1367`; `847 dangling` ở `X=25.0` | Khe giữa 2 cột macro (`35 µm`) không có stripe `M4` đi qua; `delete_routes -area` chỉ xóa đoạn nằm trọn trong box nên không cắt dây dài | Thêm 1 cặp stripe `Metal4` tại `X ≈ 1346` + `update_power_vias`; `dangling` ở `X=25.0` chỉ là đầu mút `followpin` dài (đã nối M4 mỗi `60 µm`, an toàn điện & DRC) | Toàn chip **`0 Viols` DRC**, sẵn sàng sang `02.3` |
| 7 | `02.3`: `check_drc` báo `1000 Viols` (`Mar: 617`, `outOD: 293`, `Short: 56`...) | `place_opt_design` mới chạy **TrialRoute** (dây nháp tính RC/timing), chưa chạy NanoRoute | **KHÔNG fix DRC ở `02.3`**. Chỉ check `check_place` (`0 overlap`), `pre_cts` timing & congestion | Sang `03.2` (`route_design`) tự sạch **`0 Viols`** |
| 8 | `02.3`: Stdcell tụ sát mép macro/IO, vùng giữa trống ~70% | Tổng stdcell chỉ `~27,624 µm²` (~1.3% tổng cell+macro), trong khi `utilization = 0.30` làm die phình lên `2680×2680 µm` | Tụ sát macro là **tối ưu timing**. Để gọn die: tăng utilization lên **`0.60–0.70`** (`~1850×1850 µm`), xếp macro dạng lưới 3×14 hoặc 4×11 | Baseline giữ nguyên chạy tiếp `03.x`; tối ưu diện tích ở lượt sau |
| 9 | `03.2`/`03.3`: `check_connectivity` báo `Pin: VSS/VDD` tại `(0.0, ...)` & `(1719.99, ...)` | PG IO pin dư từ lưới nguồn/floorplan cũ, không thuộc signal/clock | Chạy **`check_connectivity -type regular`** để kiểm riêng dây tín hiệu & clock | Signal/Clock sạch; DRC **`0 Viols`** |

### Bộ lệnh kiểm tra nhanh trong Innovus Common UI

```tcl
# 1. Đọc file report không cần sh head/grep
set fp [open reports/tmp.rpt r]; puts [read $fp]; close $fp
# Lọc theo từ khóa:
set fp [open reports/02.2_pg_special_conn.rpt r]; set lines [split [read $fp] "\n"]; close $fp
puts [join [lrange [lsearch -all -inline -glob $lines "*special routes with opens*"] 0 15] "\n"]

# 2. Kiểm tra macro PG net & layer thực tế từ LEF
set m [lindex [get_db insts -if {.base_cell.name == MEM1_256X32}] 0]
puts "Status: [get_db $m .place_status] | Nets: [get_db $m .pg_pins.net.name]"
puts "PG Layers: [get_db $m .base_cell.pg_base_pins.physical_pins.layer_shapes.layer.name -unique]"

# 3. Kiểm tra connectivity riêng cho dây tín hiệu + clock (bỏ qua PG boundary pins)
check_connectivity -type regular
```

---

## Phần 2: Chi tiết quá trình đọc log, truy vết và sửa từng lỗi

### 1. Phương pháp đọc log & khoanh vùng lỗi trong Innovus

1. **Tách lớp nguyên nhân (Isolation Testing)**:
   - Không chạy gộp `02.1` + `block_pin` + `core_pin` rồi đoán mò. Khi thấy DRC ở `02.2`, luôn xóa riêng từng nhóm dây (`delete_routes -shapes ...`) và chạy `check_drc` **ngay sau khi xóa** để chứng minh nền `02.1` sạch `0 Viols` trước khi thử lại từng bước của `02.2`.
2. **Đọc tọa độ `Bounds` trong báo cáo `check_drc`**:
   - Ví dụ dòng lỗi:
     ```text
     SPACING: ( ParallelRunLength Spacing ) Special Wire of Net VDD & Pin of Cell .../u_sram_hi ( Metal1 )
     Bounds : ( 415.000, 254.280 ) ( 461.780, 255.360 )
     ```
   - Từ `Bounds` ta đối chiếu ngay với bounding box của macro (`get_db $m .bbox` = `{37.29 2527.785 464.255 2642.0}`) → thấy ngay dây `Metal1` đang nằm **bên trong thân macro** (`34.8..59.4` ở mép trái và `415.0..463.3` ở mép phải), chứ không phải lỗi giữa 2 stdcell bên ngoài.
3. **Hiểu cơ chế `Error Limit = 1000` của `check_connectivity`**:
   - Khi thấy `**WARN: (IMPVFC-3): Verify Connectivity stopped: Number of errors exceeds the limit 1000`, báo cáo **chưa liệt kê hết các loại lỗi phía sau** (ví dụ `IMPVFC-94 dangling Wire` chỉ lộ ra sau khi ta giảm `IMPVFC-200 opens` từ `865` xuống `80`). Vì vậy mỗi lần giảm được một nhóm lỗi phải đọc lại Summary và các dòng mới xuất hiện.

---

### 2. Lỗi `Metal1 / Metal2 ParallelRunLength Spacing` đâm vào macro

- **Hiện tượng**: `check_drc` sau `02.2` báo `Metal1: 9–14`, `Metal2: 1–6` (`MetSpc`) đều va chạm giữa `Special Wire of Net VDD/VSS` và pin của `u_sram_hi` / `u_sram_lo`.
- **Quá trình tìm lỗi**:
  1. Nghi ngờ đầu tiên: sau khi chỉnh tay vị trí macro ở `01.2`, liệu các `stdcell Row` có chưa được `split_row` (chạy xuyên dưới bụng macro) và macro có bị mở khóa `placed` không?
  2. Kiểm tra bằng Tcl:
     - `get_db $m .place_status` → trả về `fixed`.
     - `llength [get_obj_in_area -areas [get_db $m .bbox] -obj_type row]` → trả về **`0`** (`Row` đã cắt sạch quanh macro).
  3. Chuyển sang giả thuyết 2: **`-core_pin_target {stripe}`** trong `route_special -connect {core_pin}` đã tự động **kéo dài thanh `Metal1 followpin` vượt ra khỏi đầu `Row` đi xuyên thẳng vào bụng macro** để cố chạm tới stripe `M4` gần nhất (`X ≈ 56.2` ở trái và `X ≈ 415.0` ở phải).
  4. **Bẫy gặp phải khi test**: Lúc đầu chạy `delete_routes -shapes followpin` rồi chạy lại với `-core_pin_target {none}`, `check_drc` **vẫn báo 20 lỗi**! Khi test chạy `check_drc` **ngay sau `delete_routes`** (trước khi chạy `route_special`), vẫn thấy 10 lỗi!
     → Phát hiện ra `route_special` tạo cả shape **`corewire`** và **`blockwire`**, nhưng `delete_routes -shapes followpin` không xóa chúng (và tên enum đúng trong Innovus 23.30 là `blockwire`, không phải `blockpin` — lỗi `IMPTCM-23`).
- **Cách fix**:
  ```tcl
  delete_routes -shapes {followpin blockwire corewire}
  # Xác nhận check_drc = 0 Viols
  route_special -connect {core_pin} -nets {VDD VSS} -core_pin_target {none} -allow_jogging true -allow_layer_change true
  ```
- **Kết quả**: `check_drc` về **`0 Viols`**.

---

### 3. Lỗi `IMPSR-1254` & `84` chân nguồn macro `MEM1_256X32` không nối (`IMPVFC-96`)

- **Hiện tượng**:
  - `route_special -connect {block_pin}` cảnh báo:
    `**WARN: (IMPSR-1254): Unable to connect the specified objects, since block pins of the VDD/VSS net were not found in the design.`
  - `check_connectivity` báo `220 Terminal(s) are not connected`, trong đó có toàn bộ `u_sram_hi/VDD, VSS` và `u_sram_lo/VDD, VSS` (`42 × 2 = 84` pin).
- **Quá trình tìm lỗi (2 lớp nguyên nhân)**:
  1. Kiểm tra gắn net: `get_db $m .pg_pins.net.name` → trả về **RỖNG**! Do sau khi sửa/chạy lại floorplan thủ công, `connect_global_net` chưa được áp cho toàn bộ macro.
  2. Sau khi chạy `connect_global_net VDD/VSS -type pg_pin -pin_base_name VDD/VSS -inst_base_name *`, `check_connectivity` **vẫn báo 84 macro pin chưa nối**!
  3. Kiểm tra layer thực tế trong LEF của `MEM1_256X32`:
     ```tcl
     get_db $m .base_cell.pg_base_pins.physical_pins.layer_shapes.layer.name -unique
     # Kết quả: Metal2 Metal1
     ```
     → Thanh nguồn `VDD/VSS` (cao `5 µm`, dài `426.9 µm`) của `MEM1_256X32` **chỉ nằm trên `Metal1` và `Metal2`**, hoàn toàn không có `Metal3..Metal5`, nên `-block_pin_layer_range {Metal3 Metal5}` trong script cũ đã bỏ qua 100% macro!
- **Cách fix**:
  - Thay vì để `route_special -connect {block_pin}` kéo dây ngang `Metal1/Metal2` dễ đụng pin tín hiệu, ta dùng **`update_power_vias`** để **thả via xếp chồng thẳng đứng** tại mọi điểm giao vuông góc giữa **stripe dọc `Metal4`** (vốn đi ngang qua toàn bộ bề rộng macro) xuống **thanh `Metal1/Metal2` của macro** (và cả `Metal1 followpin` của stdcell):
    ```tcl
    update_power_vias -add_vias 1 -nets {VDD VSS} -bottom_layer Metal1 -top_layer Metal4 -orthogonal_only 1
    ```
- **Kết quả**:
  - `check_drc`: **`0 Viols`**.
  - `IMPVFC-96`: giảm từ **`220 → 136`** (giảm đúng `84 = 42 macro × 2 pin`, tức **100% macro đã nối nguồn sạch**).

---

### 4. Lỗi `865 Special Wires opens` ở khe trái, `MaxStk Via5` ở mép phải & `dangling Wire`

- **Hiện tượng & diễn biến**:
  1. Sau khi nối xong macro, `check_connectivity` còn `865` lỗi `opens` ở tọa độ `(25.000, y) (26.8..29.4, y+0.12)`.
     - **Tại sao**: Khe giữa mép trái Core (`X = 25.0`) và mép `place_halo` cột macro trái (`X = 26.8..30.0`) chỉ rộng `1.8–5.0 µm`, hẹp hơn vị trí stripe `M4` đầu tiên (`X = 30.1`). Vì chạy `-core_pin_target {none}`, các mẩu `followpin` trong khe này không nối sang được Core Ring (`X = 21.5`) cũng không chạm được stripe `M4`.
     - **Cách fix**: Dọn `followpin` trong khe hẹp đó và đặt `create_place_blockage -name pb_left_sliver -rects {{25.0 25.0 29.8 2655.0}}` để stdcell không chui vào khe hẹp. `opens` giảm từ **`865 → 80 → 8`**.
  2. Khi thử nối đầu `followpin` mép phải (`X = 2655.0`) thẳng ra Core Ring phải (`X = 2656.5`) bằng `route_special -core_pin_target {ring} -area {2650.0 24.0 2660.0 2655.0}`:
     - **Lỗi mới**: `check_drc` báo **`5 Viols MaxStk Via5`**, vì Core Ring dọc là **`Metal6`**, nối thẳng `Metal1 → Metal6` cần 5 tầng via (`Via1..Via5`), vượt giới hạn công nghệ `gsclib045`.
     - **Cách fix**: Xóa đoạn nối ra Ring `M6` (cùng `Via5`), thay bằng thêm **1 cặp stripe dọc `Metal4`** ở sát mép phải (`X = 2650.0..2654.4`) rồi chạy `update_power_vias` từ `Metal1 → Metal4` (chỉ 3 tầng via `Via1..Via3` → **`0 Viols`**).
  3. **Bẫy lệch tọa độ `VDD` / `VSS` khi cắt đầu thừa**:
     - Khi cắt chung một tọa độ X, một trong hai net bị hụt hoặc thò ra khỏi stripe của chính nó (vì stripe `VDD` và `VSS` cách nhau `width + spacing = 3.2 µm`), làm `check_connectivity` báo `dangling Wire`.
     - Ngoài ra, `delete_routes -area {x1 y1 x2 y2}` chỉ xóa wire nằm **trọn bên trong** vùng `{area}` chứ không cắt đứt dây dài (`25.0 → 2655.0`), nên đầu `X = 25.0` của các `followpin` dài vẫn thò ra `5 µm` bên trái stripe `M4` đầu tiên (`30.1`) và bị đếm là `dangling Wire` (về mặt điện là an toàn tuyệt đối vì đã nối lên lưới `M4` mỗi `60 µm`).
  4. **15 đoạn `Metal5` stripe lơ lửng ở khe `X = 1331..1367`**:
     - Do khe giữa 2 cột macro rộng `35 µm` lọt giữa bước `60 µm` của stripe `M4`.
     - **Cách fix**: Thêm 1 cặp stripe dọc `Metal4` tại `X ≈ 1346` (`start_offset 1321.0`) + `update_power_vias` (`Metal1..Metal5`) để nối toàn bộ 15 đoạn `M5` này vào lưới chính.

---

### 5. Trạng thái sạch chuẩn trước khi vào Step `02.3` (Placement)

- Script đã được cập nhật đồng bộ tại `02.2_power_route_special.tcl`:
  - `connect_global_net` cho toàn bộ `*` (`VDD`, `VSS`).
  - `route_special -connect {core_pin} -core_pin_target {none}`.
  - `update_power_vias -add_vias 1 -nets {VDD VSS} -bottom_layer Metal1 -top_layer Metal4 -orthogonal_only 1`.
- Chỉ số kiểm chứng:
  - `check_drc`: **`0 Viols`** toàn chip (`961` sub-areas).
  - Macro PG connectivity: **`42/42` macro (`84/84` PG pin `VDD/VSS`) nối 100%**.
  - `136` lỗi `IMPVFC-96` còn lại trong `check_connectivity` là các PG IO pin dư ở biên die (`y=0`, `y=2678.43`, `x=1719.99`), không ảnh hưởng tới `place_opt_design` hay cấp nguồn core/macro.

---

### 6. Giai đoạn `02.3` (`02.3_place_stdcells.tcl`): Bẫy TrialRoute DRC & Phân tích Utilization

#### 6.1. Tại sao `check_drc` sau `02.3` báo `1000 Viols` nhưng KHÔNG cần sửa?
- **Hiện tượng**: Chạy `check_drc` ngay sau `place_opt_design` báo `1000 Viols` (`Mar: 617`, `outOD: 293`, `Short: 56`, `CShort: 11`, `MaxStk: 9`, `MetSpc: 8`, `CutSpc: 3`, `OffGrd: 3`) trải từ `Metal1` đến `Metal9`.
- **Nguyên nhân**: Ở bước Placement (`02.3`), `place_opt_design` chỉ chạy **TrialRoute (Early Global Route)** — bộ đi dây nháp để ước lượng điện trở/điện dung (RC), congestion và timing Pre-CTS. Dây nháp này **không chạy kiểm tra DRC chi tiết** (`Mar` = Minimum Area, `outOD` = Out of Die/End-of-Line).
- **Quy tắc cần nhớ**:
  - **Ở `02.3` chỉ kiểm**: `check_place` (`0 overlapping`, `0 unplaced`), `time_design -pre_cts` (Setup WNS/TNS), và `report_congestion`.
  - **Không bao giờ** cố sửa DRC của TrialRoute ở `02.3` — sang `03.2_route.tcl` (`route_design` / NanoRoute), tool sẽ xóa sạch dây nháp và đi dây thật theo rule DRC.

#### 6.2. Tại sao Stdcell tụ sát mép macro/IO mà không nằm ở giữa? (Phân tích Floorplan)
- **Số liệu thực tế** (`reports/03.3_opt_area.rpt`):
  - `42` macro `MEM1_256X32`: `~2,048,164 µm²`.
  - Toàn bộ standard cells (`u_preprocess` + logic 21 cây RF): chỉ `~26,041 µm²` (~1.25% tổng diện tích thiết kế).
- **Hiện tượng trên GUI**: Stdcell tụ thành cụm trắng dọc mép cột/hàng macro và sát hàng IO phía dưới/phải, còn ~70% vùng xanh dương ở giữa die `2680×2680 µm` bị trống.
- **Giải thích**:
  1. Placer tối ưu **wirelength & timing**: phần lớn stdcell là logic đọc/so sánh nối trực tiếp tới các chân của 42 macro nên bị kéo dính sát mép macro; logic giao tiếp ngoài bị kéo xuống sát IO bottom/right. Nếu kéo ra giữa sẽ làm dây dài và xấu timing.
  2. Nguyên nhân vùng trống lớn là do `create_floorplan -core_density_size {1.0 0.30 ...}` (utilization `30%`) làm die bị phình lên `~7.18M µm²` cho một thiết kế chỉ cần `~2.07M µm²`.
  3. **Hướng tối ưu diện tích cho lượt chạy sau**: Giảm die về **`~1850×1850 µm`** (utilization `~60–65%`), xếp 42 macro theo lưới đều (`3 cột × 14 hàng` hoặc `4 cột × 11 hàng`) chừa kênh `20–30 µm` giữa các cột — vừa giảm gần 50% diện tích die, vừa rút ngắn dây clock/tín hiệu.

---

### 7. Giai đoạn `03.1` (`03.1_cts.tcl`): CTS cần check gì & cách đọc `03.1_cts_trees.rpt`

- **Những gì cần check ở `03.1`**:
  - `check_place`: **BẮT BUỘC** (vì `clock_opt_design` vừa chèn thêm clock buffer).
  - `time_design -post_cts` & `-hold`: **QUAN TRỌNG NHẤT** (clock bắt đầu có insertion delay & skew thật).
  - `report_clock_trees`: kiểm tra skew, slew, fanout, violation.
  - `check_drc`: **CHƯA check** (vì ở `03.1` mới có clock nets đi dây thật, signal nets vẫn là TrialRoute).
- **Kết quả đạt được trên `rf_can_core_top`** (`reports/03.1_cts_trees.rpt`):
  - **Sinks**: `945` (`903` posedge Flip-Flop + `42` chân clock của `MEM1_256X32`).
  - **Clock Buffers**: `67` buffers (`453.150 µm²`), độ sâu cây `4–5` tầng.
  - **Clock Violations**: **`0`** toàn bộ (`Max cap = 0`, `Max res = 0`, `Max length = 0`, `Max fanout = 0`, `Slew = 0`).
  - **Transition / Slew (`DC_MAX:setup.late`)**: Trunk worst = `0.199 ns`, Leaf worst = `0.246 ns` (đều đạt target `≤ 0.250 ns`).

---

### 8. Giai đoạn `03.2` – `03.3`: NanoRoute, Post-Route Opt & Đọc Báo cáo Sign-off

- **Sau `03.2_route.tcl` (`route_design` / NanoRoute)**:
  - `reports/03.2_route_drc.rpt`: **`No DRC violations were found`** (**0 Viols**) — chứng minh 1000 lỗi ở `02.3` đúng là do TrialRoute và NanoRoute đã dọn sạch hoàn toàn.
  - Lưu ý `03.2_route_connectivity.rpt`: nếu thấy `Pin: VSS/VDD` ở `(0.000, ...)` và `(1719.990, ...)`, đó là PG boundary pin dư của lưới nguồn cũ; chạy `check_connectivity -type regular` để xác nhận **signal + clock nets** sạch `0` lỗi.
- **Sau `03.3_post_route_opt.tcl` (`opt_design -post_route` & `-hold`)**:
  - **DRC** (`reports/03.3_opt_drc.rpt`): **`No DRC violations were found` (`0 Viols`)**.
  - **Setup Timing** (`reports/03.3_opt_timing.rpt`): **MET (`Slack = +2.060 ns`)** ở `100 MHz` (`Arrival = 7.587 ns`, `Required = 9.647 ns`, critical path đi qua bộ trừ 32-bit `timestamp_us[0] → u_preprocess/s1_time_delta_reg[30]/D`).
  - **Area** (`reports/03.3_opt_area.rpt`): `8,110` instances, tổng **`2,074,204.794 µm²`** (`u_preprocess`: `5,384.901 µm²`, `u_rf`: `2,068,647.867 µm²`).
  - **Power** (`reports/03.3_opt_power.rpt`, `1.08V`, `100 MHz`, default input activity `0.2`):
    - Tổng: **`4518.60 mW`** (`Internal: 315.57 mW`, `Switching: 3.03 mW`, `Leakage: 4200.00 mW`).
    - Giải thích: 99.9% công suất (`4514 mW`) đến từ `42` macro `MEM1_256X32` (mỗi macro có bảng leakage `100 mW` trong `.lib` × 42 = `4200 mW`); toàn bộ stdcell + clock tree chỉ tiêu thụ ~`4.4 mW`.

---

### 9. Giai đoạn `04` (`04_finish_export.tcl`): Filler & Export Checklist

Khi chạy `source 04_finish_export.tcl`, Innovus thực hiện:
1. **Chèn Filler (`add_fillers -base_cells FILL* -prefix FILL`)**: lấp đầy khoảng trống trên các `Row` để nối liên tục giếng N-well/P-well và rail nguồn.
2. **Kiểm tra Sign-off cuối**: `reports/04_check_drc.rpt` (bắt buộc **`0 Viols`** sau khi thêm filler) và `reports/04_check_connectivity.rpt`.
3. **Xuất file bàn giao (`outputs/`)**:
   - `rf_can_core_top_pnr.v` (Gate-level netlist cho Post-PnR Simulation).
   - `rf_can_core_top_pnr_lvs.v` (Netlist có cả PG pins cho LVS).
   - `rf_can_core_top_pnr.sdc` (Constraints sau PnR).
   - `rf_can_core_top.gds` (Layout GDSII cuối cùng).
