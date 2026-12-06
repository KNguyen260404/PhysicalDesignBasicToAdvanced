# Q1 — Floorplan là gì? Nằm ở đâu trong flow PnR? Mục tiêu là gì?

Câu 1 trong [danh sách câu hỏi Floorplan](README_FLOORPLAN_QUESTIONS.md) (mức Cơ bản).
Nguồn: Synopsys.ai Copilot (SolvNet, Fusion Compiler), Cadence ASK AI (Innovus User Guide — *Floorplanning and Initial Placement*), tài liệu Drive `PD_fundamental_answer_v1.pdf` (Week02 — Floorplan). Tra cứu ngày 06/12/2026.

## Trả lời ngắn

- **Floorplan** là bước dựng **khung vật lý** cho design: quyết định kích thước die/core, tạo rows, đặt IO pin, đặt macro, tạo halo/blockage/bound.
  - Đây là bước netlist (logic) bắt đầu được "đặt lên silicon".
- **Vị trí:** ngay **sau INIT** (đọc data vào), **trước PG** (power grid) và **Placement**.
  - Thứ tự: `INIT → Floorplan → PG → Placement → CTS → Route → Signoff`.
- **Mục tiêu:** tạo nền tảng để các bước sau đạt **routability, timing, power (IR drop), area**, và **sạch rule floorplan** (macro trong core, không overlap, tCIC, narrow channel...).
  - Floorplan xấu thì các bước sau gần như không cứu được.

---

## 1. Floorplan là gì?

Floorplan là bước đầu tiên của phần implementation vật lý. Tool chuyển design từ dạng **logic** (netlist) sang các **ràng buộc vật lý** trên silicon.

Ở bước này ta quyết định:

| Thành phần | Quyết định gì |
|---|---|
| **Die / Core** | Kích thước, hình dạng chip (die) và vùng đặt cell (core), khoảng cách die–core (core offset). |
| **Rows / sites / tracks** | Tạo hàng std cell (site row) và lưới routing track để sau này cell đặt đúng vị trí hợp lệ. |
| **IO pin / port** | Vị trí các pin input/output trên cạnh block (thường lấy từ DEF của top đẩy xuống). |
| **Macro** | Vị trí và hướng (orientation) của macro cứng: SRAM, IP, analog... |
| **Halo / keepout margin** | Vùng cấm đặt std cell quanh macro. |
| **Blockage** | Vùng cấm hoặc hạn chế đặt cell (placement blockage) hoặc đi dây (routing blockage). |
| **Bound / voltage area** | Vùng ép một nhóm cell nằm gần nhau; vùng cho từng power domain (theo UPF). |

> Theo Cadence ASK, floorplanning quyết định *vị trí, kích thước, hình dạng* của các module và *vị trí đặt hard macro*. Tùy design, nó còn gồm tạo row, đặt IO pad/pin, bump (flip-chip), bus planning và power planning.
> Trong flow công ty (và repo này), **power planning được tách thành bước PG riêng** ngay sau Floorplan. Xem [INIT/Q3](../INIT/Q3_PG_Power_Ground_FC_Innovus.md).

### Hình 2a — Sau INIT, trước Floorplan

![Layout after INIT](images/Q1_00_after_init.svg)

Cách đọc hình:

- Sau INIT, design mới có **die** và **core** (lấy từ DEF của top đẩy xuống). **Core còn trống.**
- Các **macro chưa có vị trí** (unplaced). Tool xếp tạm chúng thành một cột đều nhau **bên trái, ngoài die**.
- Chưa có halo, blockage, bound. Std cell cũng chưa được đặt.
  - Hình chỉ vẽ die, core và macro cho dễ nhìn. Nếu DEF của top có sẵn IO pin thì pin đã nằm trên cạnh die từ lúc này.
- Việc của bước Floorplan là **đưa macro vào trong core**, đặt đúng chỗ, rồi tạo halo, blockage, bound... để ra kết quả như Hình 2b.
  - Đây cũng là lý do phải check **"không còn macro nào nằm ngoài core"** sau khi làm floorplan.

### Hình 2b — Một floorplan sau khi làm xong

![Floorplan layout](images/Q1_02_floorplan_layout.svg)

Cách đọc hình:

- **Die** (viền đen) là biên của block. **Core** (viền xanh nét đứt) là vùng đặt cell, cách die một khoảng *offset*.
- **IO pin** (ô xanh dương) nằm trên cạnh die.
- **Macro** (nâu) được đẩy **sát cạnh core**, pin (vàng) **quay vào trong**, để vùng giữa core dành cho std cell và dây đi ngắn.
- **Halo** (đỏ nét đứt) quanh macro: cấm đặt std cell sát macro, tránh congestion ở chỗ pin macro.
- **Placement blockage** (gạch cam): vùng không cho tool đặt cell.
- **Macro 3 – Macro 4** đặt quá sát nhau tạo **narrow channel** (khe hẹp, không đủ chỗ cho một cặp PG).
  - Hậu quả: lỗi DRC, IR drop (PI), crosstalk.
  - Đây là lỗi floorplan phải sửa.

---

## 2. Floorplan nằm ở đâu trong flow PnR?

![PnR flow](images/Q1_01_pnr_flow.svg)

| Bước | Làm gì | Liên quan Floorplan |
|---|---|---|
| **INIT** (trước) | Đọc lib, tech, netlist, SDC, UPF, DEF top. Check lỗi khi đọc. | Cung cấp data. Design lúc này **chưa có hình dạng vật lý**. |
| **FLOORPLAN** | Die/core, rows, pin, macro, halo, blockage, bound. Check tCIC, narrow channel, swimming pool, macro out-of-core / overlap. | **Bước đang học.** |
| **PG** (sau) | Dựng ring, stripe, rail, via cho VDD/VSS. | Cần vị trí macro và channel đã chốt để đi PG đúng. |
| **Placement** (sau) | Đặt std cell vào rows và tối ưu timing. | Dùng rows, blockage, halo, bound do floorplan tạo ra. |

- **Fusion Compiler:** SolvNet Copilot xác nhận floorplan/design planning nằm *ngay sau khi đọc design data*, *trước placement và power planning*.
- **Innovus:** Cadence ASK xác nhận floorplan nằm *sau `init_design`*, *trước power planning và placement*.
- **Floorplan là bước lặp** (đường nét đứt trong Hình 1). Theo Cadence, cách làm thường là:
  1. Thử nhiều phương án floorplan + placement nhanh (prototype), tập trung vào **routability** trước.
  2. Khi routability ổn, chuyển sang **timing-driven**.
  3. Khi timing và congestion hội tụ, mới đi **power routing**.

  Vì vậy thấy congestion hay timing xấu ở Placement thì thường phải **quay lại sửa floorplan**.

---

## 3. Mục tiêu của Floorplan

| Mục tiêu | Ý nghĩa | Floorplan làm gì để đạt |
|---|---|---|
| **Routability** | Không bị congestion, route được hết. | Macro sát cạnh, pin quay vào core, chừa channel đủ rộng giữa macro, đặt halo/blockage chỗ dễ nghẽn. |
| **Timing** | Đường critical ngắn, dễ đóng timing. | Đặt macro gần logic nói chuyện với nó, IO gần logic xử lý IO, tránh macro chắn đường đi chính. |
| **Power / IR drop** | Đủ chỗ cho lưới PG, không bị sụt áp hoặc EM. | Chừa chỗ cho ring/stripe, không để narrow channel (PG không chui vào được). |
| **Area / utilization** | Diện tích nhỏ nhất mà vẫn còn chỗ cho tối ưu. | Chọn core size, utilization hợp lý: không quá cao (nghẽn), không quá thấp (phí diện tích). |
| **Sạch rule floorplan** | Không lỗi khi check. | Macro trong core, không overlap, đúng grid/orientation, pass **tCIC** (rule floorplan của TSMC), không narrow channel, không swimming pool. |

> Theo Cadence ASK, floorplan ban đầu và placement ban đầu ảnh hưởng **lớn nhất** tới chất lượng (performance) của design. Mọi bước sau (placement, CTS, route) đều chạy trên các ràng buộc mà floorplan đã đặt ra.

---

## 4. Input / Output của bước Floorplan

![Floorplan input output](images/Q1_03_floorplan_io.svg)

| | Nội dung |
|---|---|
| **Input** | Netlist đã link, tech / NDM / LEF (site, layer, track), timing lib + SDC, UPF (nếu multi-voltage), DEF / floorplan của top (die, pin), ràng buộc utilization / aspect ratio, rule floorplan (tCIC), data macro. |
| **Output** | Die/core + rows + tracks, IO pin đã đặt, macro đã đặt và **fixed**, halo, blockage, bound, voltage area, report check sạch lỗi. Lưu ra DEF / floorplan script và database để chạy tiếp bước PG. |

---

## 5. Lệnh chính (tham khảo nhanh)

Chi tiết từng lệnh sẽ có ở các câu sau (Q9–Q16).

| Việc | Fusion Compiler | Innovus (legacy / Stylus) |
|---|---|---|
| Tạo die/core + rows | `initialize_floorplan` | `floorPlan` / `create_floorplan` |
| Đặt IO pin | `place_pins` | `editPin` / `edit_pin` |
| Đặt macro | `create_placement -floorplan`, hoặc đặt tay | `placeInstance` / `place_inst` |
| Halo quanh macro | `create_keepout_margin` | `addHaloToBlock` / `create_place_halo` |
| Placement blockage | `create_placement_blockage` | `createPlaceBlockage` / `create_place_blockage` |
| Check floorplan | `check_floorplan_rules` | `checkFPlan` / `check_floorplan` |
| Lưu floorplan | `write_floorplan`, `write_def` | `saveFPlan`, `defOut` / `write_def` |

---

## Ghi nhớ

1. **Floorplan = dựng khung vật lý**: die/core, rows, pin, macro, halo, blockage, bound. **Chưa đặt std cell.**
2. **Vị trí:** `INIT → Floorplan → PG → Placement`.
3. **Mục tiêu:** routability, timing, power/IR, area, và sạch rule (tCIC, narrow channel, swimming pool, out-of-core, overlap).
4. Floorplan là **bước lặp**: placement xấu thì quay lại sửa floorplan.
5. Floorplan quyết định phần lớn chất lượng cuối cùng. Sai ở đây thì các bước sau rất khó cứu.

**Đọc thêm:** Drive `PD_fundamental_answer_v1.pdf` → Week02 Floorplan (phần *Input and Output of FloorPlanning*), Week07 *Macro Placement Guideline*.
