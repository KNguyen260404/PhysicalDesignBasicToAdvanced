# Q3 — Die size và Core size khác nhau thế nào? Core-to-IO (core offset) là gì?

Câu 3 trong [danh sách câu hỏi Floorplan](README_FLOORPLAN_QUESTIONS.md) (mức Cơ bản). Câu trước: [Q2 — Input / Output của Floorplan](Q2_INPUT_OUTPUT_of_Floorplan.md)
Nguồn: tài liệu Drive `PD_fundamental_answer_v1.pdf` (Week02 — *3.1 Die Size*, *3.2 Core Size*, *Core-to-I/O*), Synopsys.ai Copilot (SolvNet, `initialize_floorplan`), Cadence ASK AI (Innovus Text Command Reference — `floorPlan`, Menu Reference — *Specify Floorplan*). Tra cứu ngày 06/12/2026.

## Trả lời ngắn

- **Die size:** kích thước **toàn bộ** chip hoặc block (hình chữ nhật ngoài cùng). Bao gồm core, vùng offset và (ở chip-level) vòng IO pad.
- **Core size:** vùng **bên trong** die, nơi có std-cell rows để đặt **std cell và macro**.
- **Core-to-IO / core offset:** **khoảng cách từ mép core ra ngoài**.
  - Ở **chip-level:** tính tới mép trong của vòng IO pad (*core-to-IO*).
  - Ở **block-level:** tính tới mép die (*core-to-die*).
  - Vùng này dùng cho **PG ring**, **dây đi từ pin / IO vào core** và **khoảng an toàn** tới mép.
- **Công thức:** `Die W = offset trái + Core W + offset phải`, `Die H = offset dưới + Core H + offset trên` (chip-level cộng thêm vòng IO pad).

### Hình 1 — Die, Core và Core offset ở chip-level và block-level

![Die core offset](images/Q3_01_die_core_offset.svg)

---

## 1. Die size

- Là **hình chữ nhật ngoài cùng** (die box) của chip hoặc block, tính bằng µm (rộng × cao).
- Theo Cadence ASK: die size là kích thước tổng của chip, **gồm cả core và vùng IO**.
- **Chip-level:** die chứa core + vòng IO pad (pad nối chip ra ngoài).
- **Block-level:** die chính là **biên của block** (block boundary). Kích thước và vị trí pin thường do **top quyết định** và đẩy xuống bằng DEF (xem [Q2](Q2_INPUT_OUTPUT_of_Floorplan.md)).
  - Người làm block **không tự ý đổi die size**: phải khớp với chỗ top chừa cho block.

## 2. Core size

- Là vùng **bên trong die** được chia thành **rows / sites** để đặt **std cell** (và macro).
  - Slide Drive vẽ core là vùng có các hàng row xám nằm giữa.
- Theo Cadence ASK, core size có thể định nghĩa bằng:
  - **Aspect ratio** (cao / rộng),
  - **Kích thước cụ thể** (rộng × cao, µm), hoặc
  - **Utilization / density mục tiêu** (tool tự tính diện tích core).
- Core **phải khớp lưới**: theo SolvNet, tool sẽ làm tròn core theo **site / row grid**.
  - Chiều cao core = **số nguyên lần row height**.
  - Chiều rộng core = **số nguyên lần site width**.

## 3. Core-to-IO / Core offset

| Tên gọi | Đo từ → tới | Dùng ở | Innovus | FC |
|---|---|---|---|---|
| **Core-to-IO** | Mép core → **mép trong của vòng IO** (IO box) | Chip-level có IO pad | `floorPlan ... -coreMarginsBy io` (mặc định) | `-core_offset` luôn tính tới die. Vòng IO pad nằm trong khoảng offset này. |
| **Core-to-die** (core offset) | Mép core → **mép die** | Block-level | `floorPlan ... -coreMarginsBy die` | `initialize_floorplan -core_offset` |

- Có thể cho **1 giá trị chung** cho cả 4 cạnh, hoặc **mỗi cạnh một giá trị** (trái / dưới / phải / trên).
  - FC: `-core_offset {t}` hoặc `{ngang dọc}` hoặc mỗi cạnh một giá trị.
  - Innovus: `{left bottom right top}`.

### Vùng offset dùng để làm gì?

![Core offset usage](images/Q3_02_core_offset_usage.svg)

| Dùng cho | Giải thích |
|---|---|
| **PG ring** | Ring VDD / VSS chạy vòng quanh core, nối vào stripe bên trong (xem [INIT/Q3](../INIT/Q3_PG_Power_Ground_FC_Innovus.md)). |
| **IO pin / IO pad** | Chip-level: IO pad nằm ngoài core. Block-level: pin nằm trên mép die. Không đặt chúng trong core. |
| **Dây signal từ pin vào core** | Cần chỗ để route từ pin / pad vào cell bên trong, chui qua ring bằng layer khác. |
| **Khoảng an toàn tới mép** | Tránh DRC với block bên cạnh hoặc với top, chỗ cho blockage / cấu trúc đặc biệt nếu cần. |

> **Lưu ý:**
> - **Endcap** (boundary cell) đặt ở **đầu và cuối mỗi row, bên trong core**, không phải trong vùng offset.
> - **Chọn offset:**
>   - Quá nhỏ: không đủ chỗ cho ring, dây ra pin bị nghẽn.
>   - Quá lớn: phí diện tích.
>   - Giá trị cụ thể theo flow / rule của dự án. Ví dụ: có flow block-level không dùng ring mà chỉ dùng mesh, khi đó offset có thể nhỏ.

---

## 4. Tính toán: ví dụ từ utilization ra die size

Giả sử block có tổng diện tích std cell = **84,000 µm²**, không có macro, chọn **utilization 70%**, **aspect ratio H/W = 0.75**, **core offset 10 µm** mỗi cạnh.

| Bước | Tính | Kết quả |
|---|---|---|
| 1. Diện tích core | 84,000 / 0.70 | **120,000 µm²** |
| 2. Rộng, cao core | W × H = 120,000 và H = 0.75 W → W = √160,000 | **W = 400 µm, H = 300 µm** |
| 3. Làm tròn theo grid (site 0.054 µm, row 0.270 µm) | 400 / 0.054 = 7407.4 → **7407 site**. 300 / 0.270 = 1111.1 → **1111 row** | Core ≈ **399.98 × 299.97 µm** |
| 4. Die size | Core + 10 µm mỗi cạnh | Die ≈ **419.98 × 319.97 µm** |

> Utilization, aspect ratio và cách chọn sẽ học kỹ ở **Q5** và **Q6**. Site / row ở **Q4**.

---

## 5. Lệnh tạo die / core

**Fusion Compiler — `initialize_floorplan`** (theo SolvNet):

```tcl
# Cách 1: theo utilization; tool tự tính core, cộng offset 10um mỗi cạnh ra die
initialize_floorplan -core_utilization 0.7 -core_offset {10}

# Cách 2: cho trực tiếp kích thước CORE 400 x 300 (control_type core là mặc định)
initialize_floorplan -control_type core -shape R -side_length {400 300} -core_offset {10}

# Cách 3: cho kích thước DIE (block-level, theo top); tool trừ offset ra core
initialize_floorplan -control_type die -boundary {{0 0} {420 320}} -core_offset {10}
```

- `-control_type core`: kích thước cho là của **core**, die = core + offset.
- `-control_type die`: kích thước cho là của **die**, core = die − offset.
- `-shape R/L/T/U`: hình dạng block. `-boundary`: cho toạ độ trực tiếp.

**Innovus — `floorPlan`** (legacy, theo Cadence ASK; Stylus dùng `create_floorplan` với tham số tương tự):

```tcl
# Theo aspect ratio + density: ratio 1.0, density 0.5, margin 300 mỗi cạnh tính tới IO box
floorPlan -r {1.0 0.5 300 300 300 300} -coreMarginsBy io

# Cho kích thước CORE 1000 x 1000, margin 300 mỗi cạnh tính tới DIE
floorPlan -s {1000 1000 300 300 300 300} -coreMarginsBy die

# Cho kích thước DIE 1500 x 1500, khoảng cách die → core 300 mỗi cạnh
floorPlan -d {1500 1500 300 300 300 300}
```

- Thứ tự margin của Innovus: `{left bottom right top}`.

---

## Ghi nhớ

1. **Die** = hình ngoài cùng (cả chip hoặc biên block). **Core** = vùng có rows để đặt cell, nằm bên trong die.
2. **Core offset** = khoảng từ mép core ra ngoài: tới **IO box** (chip-level, *core-to-IO*) hoặc tới **die** (block-level, *core-to-die*).
3. Vùng offset dành cho **PG ring**, **dây từ pin vào core**, **khoảng an toàn**. Endcap thì nằm trong core, ở đầu row.
4. `Die = Core + offset` (+ IO ring ở chip-level). Core luôn được **làm tròn theo site / row**.
5. Block-level: die size thường **do top quyết định**, mình chỉnh core offset để ra core.
