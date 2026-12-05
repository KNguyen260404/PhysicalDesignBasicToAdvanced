# Kết quả Thực nghiệm & Ý nghĩa các Thông số (`rf_can_core_top`)

Bảng tổng hợp kết quả thực tế đã đo được trên server (`Genus 23.10` + `Innovus 23.3`, công nghệ 45nm `gsclib045`, clock mục tiêu **100 MHz / chu kỳ 10.0 ns**).

---

## 1. Kết quả Tổng hợp (`CANBus_syn` — Cadence Genus)

| Hạng mục | Giá trị đo được | Ý nghĩa |
|---|---|---|
| **Tổng số instance** | `6,280` | Gồm `42` macro `MEM1_256X32` + `6,238` standard cells |
| **Tổng diện tích (`Total Area`)** | `2,075,787.9 µm²` | $\approx 2.08\text{ mm}^2$ |
| **Diện tích 42 Macro SRAM** | `2,048,163.9 µm²` | `48,765.8 µm²` / macro (`~98.7%` diện tích chip) |
| **Diện tích Standard Cells** | `19,055.2 µm²` | Logic tiền xử lý + 21 cây FSM + voting (`< 1%` diện tích) |

---

## 2. Kết quả Floorplan & Placement (Bước `01.2` & `02.2`)

| Lệnh kiểm tra | Kết quả | Ý nghĩa & Đánh giá |
|---|---|---|
| `check_floorplan` | **`0 error(s)`** | Core/Die, row, track, IO hợp lệ (`84` warning `IMPFP-10013` chỉ nhắc kích thước macro không phải bội số nguyên của `CoreSite`) |
| Unplaced IO ports | **`0 / 214`** | 100% chân tín hiệu đã được gắn lên 4 cạnh Die |
| `check_place` (sau `place_detail`) | **`Placed = 6,969 (Fixed = 42)`, `Unplaced = 0`, `Overlap = 0`** | Toàn bộ 42 macro và standard cell nằm đúng lưới, không chồng lấn |
| `Placement Density` | **`3.31%`** | Vùng trống cho standard cell rất rộng rãi, dễ đi dây |
| `report_congestion -overflow` | **`0.01% H / 0.00% V`** | Hầu như không có nghẽn đi dây giữa các khe macro |
| `time_design -pre_cts` (Setup) | **`WNS = +1.398 ns`**, `TNS = 0.000`, `0` path lỗi | Đạt 100 MHz dư dả trước CTS |

---

## 3. Kết quả CTS & Post-Route (Bước `03`, trước khi fix Hold & M1 Followpin)

| Lệnh kiểm tra | Kết quả đo được | Ý nghĩa & Đánh giá |
|---|---|---|
| `check_place` | **`Placed = 7,001 (Fixed = 97)`, `Overlap = 0`** | **Đạt**: `42` macro + `55` clock buffer cố định, `0` cell chồng lấn |
| `report_clock_trees` | **`55` buffers, `945` sinks (`903` FFs + `42` SRAM)** | **Đạt**: `0` vi phạm `max_cap`, `max_res`, `max_length`, `max_fanout`, `slew` |
| Clock Slew (Leaf / Trunk) | **Leaf max `0.240 ns` (`<= 0.250 ns`)**, Trunk max `0.182 ns` | **Đạt**: Xung clock đủ dốc ở góc chậm nhất `SETUP` |
| `time_design -post_route` (Setup) | **`WNS = +1.785 ns`**, `TNS = 0.000`, `0 / 4231` vi phạm | **Đạt rất tốt**: Dư `1.785 ns` so với chu kỳ `10 ns` (tương đương chạy tối đa được ~121 MHz) |
| `time_design -post_route -hold` | **`WNS = -0.121 ns`**, `TNS = -110.109 ns`, `1,558` reg2reg | **Cần fix**: Do chưa chạy `opt_design -post_route -hold` |
| `check_drc` | **`1,000 Viols.` (`100%` là `Metal1 Short`)** | **Dây tín hiệu `Metal2..9` = 0 lỗi!** Chỉ có `Metal1 followpin` bị xuyên qua macro |
| `check_connectivity` | **`Net VDD`: `3` open special wires, `997` dangling** | **Cần fix**: Các đoạn `Metal1 followpin` bị cắt ngắn không nối vào stripe |

---

## 4. Giải thích nhanh các khái niệm chính

- **WNS (Worst Negative Slack)**: Độ dư thời gian tệ nhất trong toàn mạch.
  - Setup WNS `> 0`: dữ liệu đến **sớm** hơn cạnh clock kế tiếp → đạt tần số.
  - Hold WNS `< 0` (`-0.121 ns`): dữ liệu đi quá nhanh ở góc `fast.lib` → cần chèn thêm buffer trễ (`DLY*`).
- **TNS (Total Negative Slack)**: Tổng slack âm của tất cả các đường vi phạm (`0.000` = không có đường nào vi phạm).
- **Clock Sinks (`945`)**: Tổng số điểm cuối nhận xung clock `clk` (`903` Flip-Flop + `42` chân `CK` của `MEM1_256X32`).
- **DRV (`max_cap`, `max_tran`, `max_fanout`)**: Các ràng buộc điện học (điện dung tải tối đa, thời gian chuyển mức tối đa, số nhánh tải tối đa) — toàn bộ đều bằng **`0` vi phạm**.
