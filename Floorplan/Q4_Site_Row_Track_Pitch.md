# Q4 — Site, Row, Routing track, Pitch là gì? Lấy ở đâu? Vì sao chiều cao std cell phải là bội số của row?

Câu 4 trong [danh sách câu hỏi Floorplan](README_FLOORPLAN_QUESTIONS.md) (mức Cơ bản). Câu trước: [Q3 — Die / Core size](Q3_Die_Core_Size.md)
Nguồn: tài liệu Drive `PD_fundamental_answer_v1.pdf` (Week02 — *4.1–4.6 Placement Concepts: Site, Row, Routing Track, Pitch*), Synopsys.ai Copilot (SolvNet, Fusion Compiler technology file / `initialize_floorplan`), Cadence ASK AI (Innovus User Guide — *Working with Routing Tracks*, `add_tracks`, `createRow`). Tra cứu ngày 06/12/2026.

## Trả lời ngắn

| Khái niệm | Là gì | Lấy ở đâu |
|---|---|---|
| **Site** | Ô chữ nhật nhỏ nhất để đặt std cell (rộng × cao). Là "đơn vị lưới" của placement. | Tech LEF `SITE ... SIZE w BY h` · FC `.tf` mục `Tile` |
| **Row** | Một hàng gồm nhiều site nối liền nhau. Core được chia thành nhiều row. Row height = site height. | **Tạo khi làm floorplan** (`initialize_floorplan`, `floorPlan`), lưu trong DEF `ROW` |
| **Routing track** | Đường lưới ảo trên mỗi metal layer. Router đặt tâm dây lên track. | Sinh ra từ pitch / offset / hướng của layer, lưu trong DEF `TRACKS` |
| **Pitch** | Khoảng cách **tâm-tới-tâm** giữa 2 track liền nhau trên cùng layer. | Tech LEF `LAYER ... PITCH` · FC `.tf` mục `Layer { pitch }` |

- Theo slide Drive: *"We can get site, row, routing track, pitch … from TechLEF file"*.
  - Chính xác hơn: tech LEF / tech file **định nghĩa site, pitch, hướng layer**. **Row và track được tạo ra** trong lúc floorplan dựa trên các định nghĩa đó.
- **Chiều cao std cell phải là bội số của row**, vì:
  1. Cell phải **khớp lưới** để tool legalize được.
  2. **Rail VDD / VSS** ở mép trên / dưới của cell phải **trùng rail của row** để nối liền với cell bên cạnh.
  3. Rows **lật xen kẽ N / FS** để 2 row kề nhau **dùng chung rail** (và chung well).

---

## 1. Site và Row

### Hình 1 — Site và Row

![Site and row](images/Q4_01_site_row.svg)

- **Site**
  - Theo Cadence ASK: site định nghĩa *loại, chiều rộng, chiều cao và symmetry* của mỗi vị trí đặt cell trong row.
  - Mỗi chiều cao cell (vd thư viện 1 row, thư viện cao hơn) có **site riêng**.
  - **Chiều rộng cell phải là bội số của site width.**
- **Row**
  - Theo Cadence ASK: row là **mảng 1 chiều các site**.
  - Row height = site height, row width = N × site width.
  - Core site (`CLASS CORE`) dùng để đặt std cell.
- **Theo slide Drive:**
  - Core area được chia thành rows.
  - Mỗi row chia thành nhiều hình chữ nhật nhỏ gọi là **site**, để đặt std cell khi placement.
  - Site được định nghĩa trong TechLEF (width, height).
  - Chiều cao std cell khớp với **số nguyên lần row**.
- **Khi nào tạo row:**
  - FC: `initialize_floorplan` tự tạo rows phủ kín core, khớp theo site.
  - Innovus: `floorPlan` / `create_floorplan` tự tạo rows.
  - Floorplan hình chữ L / T hoặc cần site khác thì tạo thêm bằng `create_site_row` (FC) hoặc `createRow` / `create_row` (Innovus).

---

## 2. Vì sao chiều cao std cell phải là bội số của row?

### Hình 2 — Rows lật N / FS và chiều cao cell

![Row flip and cell height](images/Q4_02_row_flip_cell_height.svg)

| Lý do | Giải thích |
|---|---|
| **Khớp lưới placement** | Tool chỉ đặt cell vào vị trí hợp lệ trên row / site. Cell cao đúng N row thì luôn "snap" được. Cell cao lẻ (1.5 row) thì không legalize được. |
| **Rail VDD / VSS liền mạch** | Trong thư viện, mỗi cell có rail VDD ở mép trên và VSS ở mép dưới (hoặc ngược lại). Cell cao đúng 1 row thì rail cell trùng rail row, nối liền với cell bên cạnh khi abut. Lệch thì hở nguồn hoặc chập VDD–VSS. |
| **Dùng chung rail giữa 2 row** | Rows **lật xen kẽ**: **N** (VDD trên, VSS dưới) và **FS** (lật dọc: VDD dưới, VSS trên). 2 row kề nhau dùng **chung 1 rail** (và chung N-well / P-well), tiết kiệm diện tích. |
| **Multi-height cell** | Cell cao **2×, 3×, 4× row** (double / quad height), vd buffer lớn, clock cell, một số flop. Vẫn khớp lưới vì là bội số nguyên, chiếm nhiều row liền nhau. |
| **Không phí diện tích** | Cell cao lẻ để lại nửa row trống không ai đặt được. |

> SolvNet tóm tắt: chiều cao std cell phải là bội số nguyên của site (row) height để cell khớp lưới hợp lệ, tránh DRC / lệch, và để rail VDD / VSS cũng như biên cell khớp nhau khi abut và khi lật row.

**Liên quan: chiều cao cell theo "track"**
- Chiều cao row thường được gọi theo **số track** của metal ngang, vd thư viện **7.5T, 9T, 12T**: cao = 9 × pitch của layer ngang.
- Thư viện track thấp: cell nhỏ hơn, mật độ cao hơn, nhưng ít track để route trong cell.

---

## 3. Routing track và Pitch

### Hình 3 — Track, pitch, width, spacing, offset

![Track and pitch](images/Q4_03_track_pitch.svg)

- **Routing track:**
  - Theo slide Drive: track là các **đường ảo** của net theo chiều ngang / dọc, không nhìn thấy trong design, dùng để hỗ trợ routing.
  - Theo Cadence ASK: track là lưới ngang hoặc dọc định sẵn trên mỗi layer, quy định **vị trí hợp lệ để đặt dây**.
  - Track đúng thì dây thẳng hàng, **pin dễ truy cập** (pin access) và sạch DRC.
- **Pitch:**
  - Theo slide Drive: khoảng cách giữa **2 track gần nhất**, **tính từ tâm**.
  - Thường `pitch ≥ min width + min spacing`.
  - Pitch nhỏ thì nhiều track trên cùng diện tích, tức **nhiều tài nguyên route** hơn.
- **Hướng ưu tiên** (preferred direction): mỗi layer route theo 1 hướng và xen kẽ giữa các layer, vd M2 dọc, M3 ngang, M4 dọc...
- **Offset:** vị trí của track đầu tiên so với gốc toạ độ.
  - Theo Cadence ASK, `add_tracks` tự đọc offset và pitch trong LEF.
  - Track hướng phụ (non-preferred) của một layer được căn theo track chính của layer dưới.
- **Tạo track:**
  - FC: `initialize_floorplan` tạo sẵn, hoặc tạo thêm / chỉnh bằng `create_track` (vd `create_track -layer M2 -space 0.064`).
  - Innovus: tự tạo khi import / floorplan. Chỉ dùng `add_tracks` (legacy `generateTracks`) khi cần chỉnh lại, vd sau khi đọc DEF.

---

## 4. Lấy thông tin ở đâu? (ví dụ file, rút gọn)

| Khái niệm | Tech LEF (Innovus, cũng đọc được ở FC) | Tech file `.tf` (FC) | Sau floorplan nằm trong DEF |
|---|---|---|---|
| Site | `SITE core SIZE w BY h ; CLASS CORE ; SYMMETRY ...` | `Tile "unit" { width ... height ... }` | (tên site trong `ROW`) |
| Row | không có, **tạo khi floorplan** | không có, **tạo khi floorplan** | `ROW ... N / FS DO ... STEP ...` |
| Pitch, hướng, width, spacing | `LAYER M2 ... DIRECTION, PITCH, OFFSET, WIDTH, SPACING` | `Layer "M2" { pitch, defaultWidth, minSpacing, preferredDirection }` | `TRACKS X/Y ... STEP <pitch> LAYER M2` |
| Cell dùng site nào | Cell LEF: `MACRO ... SITE core ; SIZE w BY h` | NDM cell lib | — |

**Tech LEF:**

```
SITE core
  CLASS CORE ;
  SYMMETRY Y ;
  SIZE 0.054 BY 0.270 ;        # site width 0.054um, row height 0.270um
END core

LAYER M2
  TYPE ROUTING ;
  DIRECTION VERTICAL ;         # hướng ưu tiên
  PITCH 0.064 ;                # tâm-tới-tâm 2 track
  OFFSET 0.032 ;               # track đầu tiên cách gốc 0.032um
  WIDTH 0.032 ;
  SPACING 0.032 ;
END M2
```

**Tech file `.tf` (FC):** cùng thông tin, cú pháp khác (theo ví dụ của SolvNet):

```
Tile "unit" {
  width   = 0.054
  height  = 0.270
}

Layer "M2" {
  pitch              = 0.064
  defaultWidth       = 0.032
  minSpacing         = 0.032
  preferredDirection = "vertical"
}
```

**DEF sau floorplan:** rows lật xen kẽ N / FS, tracks theo pitch (đơn vị DB, 1000 = 1 µm):

```
ROW ROW_0 core 0 0   N  DO 7407 BY 1 STEP 54 0 ;   # row 0: hướng N
ROW ROW_1 core 0 270 FS DO 7407 BY 1 STEP 54 0 ;   # row 1: lật FS, cách 270 = 1 row height
TRACKS X 32 DO 6250 STEP 64 LAYER M2 ;             # track dọc M2, pitch 0.064um
```

> Số liệu trên chỉ để minh họa. Giá trị thật lấy theo tech LEF / tech file của node đang làm.

---

## 5. Lệnh liên quan (tham khảo nhanh)

| Việc | Fusion Compiler | Innovus (legacy / Stylus) |
|---|---|---|
| Tạo rows + tracks cùng lúc với die/core | `initialize_floorplan` | `floorPlan` / `create_floorplan` |
| Tạo thêm row (floorplan L / T, site khác) | `create_site_row` | `createRow` / `create_row` |
| Xem row | `get_site_rows`, `report_design -floorplan` | GUI, `dbGet top.fPlan.rows` |
| Tạo / chỉnh track | `create_track` | `add_tracks` (legacy `generateTracks`) |
| Kiểm tra cell đặt đúng row / site | `check_legality` | `checkPlace` / `check_place` |

---

## Ghi nhớ

1. **Site** = ô nhỏ nhất để đặt cell. **Row** = chuỗi site, row height = site height. Core chia thành nhiều row.
2. **Track** = lưới ảo để đặt dây trên mỗi layer. **Pitch** = khoảng cách tâm-tới-tâm giữa 2 track (≥ width + spacing).
3. **Site, pitch, hướng layer** nằm trong **tech LEF / tech file**. **Row, track** được **tạo khi floorplan** và lưu trong DEF.
4. Cell **rộng** = N × site width, **cao** = N × row height. Như vậy cell mới khớp lưới, rail VDD / VSS mới liền mạch, rows lật N / FS mới dùng chung rail được.
5. Cell cao 2×, 3× row là **multi-height cell**. Vẫn hợp lệ vì là bội số nguyên.
