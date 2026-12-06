# Q5 — Utilization là gì? Công thức tính? Utilization ban đầu thường chọn bao nhiêu, vì sao không nên quá cao?

Câu 5 trong [danh sách câu hỏi Floorplan](README_FLOORPLAN_QUESTIONS.md) (mức Cơ bản). Câu trước: [Q4 — Site / Row / Track / Pitch](Q4_Site_Row_Track_Pitch.md)
Nguồn: tài liệu Drive `PD_fundamental_answer_v1.pdf` (Week02 — *15.1 Utilization*), Synopsys.ai Copilot (SolvNet, `report_utilization`, `initialize_floorplan -core_utilization`), Cadence ASK AI (Innovus User Guide — *Calculating Density*, *Floorplanning and Initial Placement*). Tra cứu ngày 06/12/2026.

## Trả lời ngắn

- **Utilization** = mức độ **"lấp đầy"** vùng đặt cell. Tức là cell chiếm bao nhiêu % diện tích có thể đặt cell.
- **2 cách tính** hay gặp:
  - **Core utilization** = (std cell + macro) / core area. Công thức trên slide Drive; Innovus gọi là *total density*.
  - **Cell utilization / density** = std cell / (core − macro − halo − hard blockage). FC `report_utilization` và Innovus *effective utilization* dùng công thức này. **Đây là số hay nhìn nhất khi làm PnR.**
- **Chọn ban đầu:** thường **~60–70%** (SolvNet: `-core_utilization 0.6–0.7`). Con số cụ thể tùy design, node, số metal layer, và design nhiều macro hay nhiều logic.
- **Không nên quá cao**, vì utilization **sẽ tăng dần** qua flow:
  - Có thêm buffer / upsize khi tối ưu timing, clock cell khi CTS, hold buffer, ECO.
  - Còn phải chừa chỗ cho route, filler / decap.
  - Quá cao thì **congestion, DRC, khó đóng timing**.
- **Quá thấp** cũng không tốt: **phí diện tích**, dây dài hơn nên delay và power tăng.

---

## 1. Công thức

### Hình 1 — Tử số và mẫu số

![Utilization formula](images/Q5_01_utilization_formula.svg)

Theo slide Drive:

```
Core Utilization = Tổng diện tích (std cell + macro) / Tổng diện tích đặt được (core area)
Cell Utilization = Tổng diện tích std cell          / Tổng diện tích đặt được
```

Theo SolvNet (FC) và Cadence ASK (Innovus):

| Tên | Công thức | Tool / lệnh | Ghi chú |
|---|---|---|---|
| **Core utilization / total density** | (std cell + macro [+ halo]) / core area | Innovus `checkFPlan -reportUtil` ("core utilization"). Khi tạo floorplan bằng density thì `Core size = (std + macro + halo) / util` | Không trừ vùng bị chặn. |
| **Cell utilization / density** (*effective*) | std cell area / **capacity** | FC `report_utilization`. Innovus `checkFPlan -reportUtil` ("effective utilization"), `queryDensityInBox` / `report_density_in_area` | Capacity = diện tích site row **trừ** macro, keepout / halo, hard blockage. |

**Mẫu số (capacity) bị trừ những gì?**

| Đối tượng | Cách tính |
|---|---|
| Macro (hard macro) | **Trừ** toàn bộ footprint. |
| Keepout margin / halo | **Trừ.** |
| Hard placement blockage | **Trừ.** |
| Partial placement blockage | **Trừ theo %** bị chặn (vd partial 40% thì trừ 40% diện tích vùng đó). |
| Soft placement blockage | **Không trừ** (theo Cadence ASK cho `checkFPlan -reportUtil`). |
| Filler / decap | Thường không tính vào std cell area khi theo dõi utilization, vì chỉ lấp chỗ trống ở cuối flow. |

> FC `report_utilization` có thêm option `-verbose` (chi tiết capacity, vùng bị chặn), `-config` (tự chọn loại object tính / không tính) và `-of_objects` (tính cho bound, voltage area...). Khi so số giữa các tool hay các lệnh, phải xem **lệnh đó trừ những gì** khỏi mẫu số.

**Ví dụ (như Hình 1):**
- Core 400 × 300 = **120,000 µm²**.
- 2 macro 100 × 60 = **12,000 µm²**, halo 5 µm quanh mỗi macro = **3,400 µm²**.
- Hard blockage 50 × 40 = **2,000 µm²**. Std cell = **63,000 µm²**.

| | Tính | Kết quả |
|---|---|---|
| Core utilization | (63,000 + 12,000) / 120,000 | **62.5%** |
| Cell utilization / density | 63,000 / (120,000 − 12,000 − 3,400 − 2,000) = 63,000 / 102,600 | **≈ 61.4%** |

> Nhiều macro thì 2 con số sẽ chênh nhau rất nhiều. Phải nói rõ đang dùng **loại nào**.

---

## 2. Chọn utilization ban đầu bao nhiêu? Vì sao không quá cao?

### Hình 2 — Utilization tăng dần qua flow

![Utilization growth](images/Q5_02_utilization_growth.svg)

Slide Drive chia core area thành 3 phần:
1. Phần từ **synthesis**: macro và std cell.
2. Phần **CTS + timing optimization**: **std cell thêm vào**.
3. Phần do **macro padding, design rule, utilization**: blockage, vùng không dùng được, **khoảng trống giữa các std cell**.

Vì vậy lúc floorplan phải **chừa sẵn chỗ** cho phần 2 và phần 3.

| Lúc floorplan chọn | Hậu quả |
|---|---|
| **~60–70%** (thường dùng) | Còn chỗ cho buffer, clock cell, hold fix, ECO. Route được, diện tích hợp lý. |
| **Quá cao** (lúc đầu > ~75–80%) | Không còn chỗ chèn buffer / clock cell / hold buffer. **Congestion**, DRC, short khi route. Theo Cadence ASK: design bị nghẽn dễ bị **timing nhảy** khi đóng timing và SI. Có thể không bao giờ hội tụ. |
| **Quá thấp** (< ~50%) | **Phí diện tích** silicon (tốn tiền). **Dây dài hơn**, delay và power tăng. Có thể dễ route hơn nhưng trả giá bằng diện tích. |

**Cần chừa chỗ cho gì?** (theo SolvNet):
- Buffer / inverter chèn khi **tối ưu timing** (place_opt, route_opt).
- **Clock buffer / inverter** khi CTS.
- **Hold fixing**, data fixing.
- **Tài nguyên route** (giảm congestion).
- **Filler / decap** (giữ liên tục well, implant, rail; giảm IR drop).
- **ECO** về sau.

### Hình 3 — Cùng logic, 3 mức utilization

![Low ok high](images/Q5_03_low_ok_high.svg)

**Khi nào chọn khác đi?**
- **Thấp hơn** (~50–60%): design nhiều macro, nhiều kênh hẹp, ít metal layer, logic route dày (vd crossbar, bus lớn), hoặc block có timing rất căng.
- **Cao hơn** (~70–75%+): logic thưa, nhiều metal layer, block đã ổn định qua nhiều vòng và cần tiết kiệm diện tích.
- **Block-level:** die thường do top cho sẵn (xem [Q3](Q3_Die_Core_Size.md)), nên utilization là **kết quả** chứ không phải lựa chọn. Phải kiểm tra nó có nằm trong mức hợp lý không. Quá cao thì báo top xin thêm diện tích.

> Cadence ASK khuyên vòng prototype đầu tiên nên tập trung vào **routability** (giải congestion) trước, rồi mới tới timing. Utilization hợp lý là bước đầu tiên để route được.

---

## 3. Lệnh liên quan

| Việc | Fusion Compiler | Innovus (legacy / Stylus) |
|---|---|---|
| Tạo core theo utilization | `initialize_floorplan -core_utilization 0.65 -core_offset {..}` | `floorPlan -r {ratio density l b r t}` / `create_floorplan` |
| Report utilization | `report_utilization` (`-verbose`, `-config`, `-of_objects`) | `checkFPlan -reportUtil` / `check_floorplan -report_density` |
| Density một vùng | `report_utilization -of_objects <bound / VA>` | `queryDensityInBox` / `report_density_in_area` |
| Xem tổng quan floorplan | `report_design -floorplan` | `checkFPlan` |

---

## Ghi nhớ

1. **Utilization** = cell chiếm bao nhiêu % diện tích **đặt được**.
2. **Core utilization** = (std + macro) / core. **Cell utilization / density** = std / (core − macro − halo − hard blockage). Khi nói chuyện phải rõ đang dùng **loại nào**.
3. Ban đầu thường chọn **~60–70%**.
4. Không chọn quá cao, vì utilization **tăng dần** (buffer, CTS, hold, ECO) và còn cần chỗ cho **route, filler, decap**. Quá cao thì congestion, DRC, timing không hội tụ.
5. Quá thấp thì **phí diện tích**, dây dài.
