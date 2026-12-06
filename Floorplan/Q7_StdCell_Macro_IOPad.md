# Q7 — Standard cell, hard macro, soft macro, IO pad khác nhau thế nào?

Câu 7 trong [danh sách câu hỏi Floorplan](README_FLOORPLAN_QUESTIONS.md) (mức Cơ bản). Câu trước: [Q6 — Aspect ratio](Q6_Aspect_Ratio.md)
Nguồn: slide Drive *PD fundamental* (13.1 I/O Pad, 13.2 IP and Macro, 13.3 Standard cell), Synopsys.ai Copilot (SolvNet — Fusion Compiler), Cadence ASK AI (Innovus User Guide — *Floorplanning the Design*, *Module Constraint Types*). Tra cứu ngày 06/12/2026.

## Trả lời ngắn

Cả 4 loại đều là "instance" trong netlist, nhưng khác nhau ở **kích thước, có layout sẵn hay chưa, và được đặt ở đâu**:

| | **Standard cell** | **Hard macro** | **Soft macro** | **IO pad** |
|---|---|---|---|---|
| Là gì | Cell logic nhỏ: INV, NAND, AND, OR, XOR, DFF... | Khối IP đã có layout: SRAM, ROM, PLL, ADC, PHY... | Khối logic (RTL / netlist), **chưa có layout cố định** | Cell giao tiếp chip ↔ bên ngoài (bond pad + ESD + pad logic) |
| Kích thước | **Cao cố định** (= row height), **rộng thay đổi** (bội số site) | **Cố định** (từ GDS / LEF) | **Linh hoạt**, có thể đổi hình dạng (reshape) | **Cố định** |
| Đặt ở đâu | Trên **site row** trong core | Trong **core**, đặt lúc floorplan rồi **fixed** | Một **vùng** trong core (fence / partition); bên trong là std cell | Trên **IO ring** quanh mép die |
| Ai đặt | Placer tự đặt (bước Placement) | Kỹ sư PD (tay hoặc auto) ở floorplan | Kỹ sư PD định hình dạng + vị trí ở floorplan | Kỹ sư PD theo yêu cầu package / pin-out |
| LEF `CLASS` | `CORE` | `BLOCK` | `BLOCK` (có subclass `SOFT`) hoặc chỉ là module | `PAD` |
| FC `design_type` (theo SolvNet) | `lib_cell` | `macro` | `module` (hoặc `macro` nếu dùng như macro) | `pad` |

Một câu để nhớ: **std cell = gạch nhỏ xếp hàng; hard macro = khối đúc sẵn; soft macro = khối "mềm" tự nặn hình được; IO pad = cửa ra vào của chip.**

---

## 1. Bốn loại nằm ở đâu trên chip

### Hình 1 — Vị trí của std cell, hard macro, soft macro, IO pad

![Std cell, hard macro, soft macro và IO pad trên chip](images/Q7_01_chip_overview.svg)

- **IO ring** (vòng ngoài die): IO pad, corner cell ở 4 góc, pad filler lấp khe hở giữa các pad.
- **Core** (bên trong, đường xanh nét đứt — xem [Q3](Q3_Die_Core_Size.md)):
  - **Hard macro** đặt trước tiên, thường sát cạnh core để chừa vùng giữa cho std cell.
  - **Soft macro** là một vùng được giới hạn (fence / partition). Std cell của khối đó chỉ được đặt bên trong vùng này.
  - **Std cell** lấp phần còn lại, nằm trên các row (xem [Q4](Q4_Site_Row_Track_Pitch.md)).

---

## 2. Standard cell

Theo slide 13.3 (Drive): std cell là các cell logic (AND, OR, XOR, NOT, flip-flop...) **xếp thẳng hàng trên site row**, **cao cố định, rộng thay đổi**.

### Hình 2 — Cấu trúc bên trong std cell

![Cấu trúc std cell: VDD, N-well, pMOS, gate, P-well, nMOS, VSS](images/Q7_02_stdcell_layout.svg)

- **Theo chiều dọc** (giống nhau ở mọi cell cùng thư viện), từ trên xuống:
  - **VDD rail**
  - **N-well**, chứa **pMOS**
  - **Gate** (poly)
  - **P-well**, chứa **nMOS**
  - **VSS rail**
- **Vì sao cao phải cố định?** Mọi cell có rail VDD / VSS ở cùng độ cao. Khi đặt sát nhau (abut), rail tự nối liền thành đường nguồn chạy dọc row. Bước PG chỉ cần nối rail này lên mesh.
- **Rộng thay đổi:**
  - Chiều rộng = số site × site width.
  - DFF rộng hơn INV. Drive mạnh hơn (X4, X8) cũng rộng hơn.
  - Cùng thư viện có thể có nhiều chiều cao (vd 6T / 7.5T / 9T track). Mỗi chiều cao cần **site riêng**, theo Cadence ASK.
- **Trong tool:**
  - Std cell **không được đặt ở bước floorplan**. Floorplan chỉ tạo row (`create_site_row` / `initialize_floorplan` trong FC, `createRow` / `floorPlan` trong Innovus).
  - Placer đặt cell ở bước Placement, rồi legalize về đúng site.
  - Theo Cadence ASK: phải có row thì std cell mới đặt được.

---

## 3. Hard macro và soft macro

Slide 13.2 (Drive):
- **IP** là thiết kế được bảo hộ về pháp lý. Có digital IP (program RAM, data RAM...) và analog IP (PLL...).
- IP được giao dưới dạng **hard macro** hoặc **soft macro**.

### Hình 3 — IO pad, và hard macro khác soft macro

![Cấu trúc IO pad; so sánh hard macro và soft macro](images/Q7_03_iopad_hard_soft.svg)

### 3.1 Hard macro

- **Layout có sẵn** (GDS). Thư viện cho PD có:
  - **LEF / NDM frame view**: kích thước, pin, blockage.
  - **.lib / .db**: timing.
- **Kích thước, hình dạng, vị trí pin cố định.** Gắn với **một node công nghệ**: muốn đổi node thì vendor phải làm lại.
- **Thuộc tính:**
  - Là **hộp đen** với tool: không tối ưu bên trong được.
  - Bù lại, timing và diện tích **biết trước, ổn định**.
- **Ở floorplan:**
  - Đặt macro **trước** std cell, thường sát cạnh core, pin quay vào trong.
  - Thêm **halo / keepout margin**, rồi chuyển status sang **fixed**.
  - Theo Cadence ASK, nên đặt dựa vào connectivity (gần logic nó nối tới). Macro analog / tốc độ cao cần cách ly nhiễu, đặt theo yêu cầu riêng.
  - Chi tiết sẽ có ở các câu Macro placement.
- **Lệnh FC** (SolvNet):
  - `create_placement -floorplan`: auto-place macro.
  - Hoặc đặt tay rồi set `physical_status fixed`.
  - `create_keepout_margin`: tạo halo.
- **Lệnh Innovus:**
  - Đặt tay: `placeInstance`.
  - Hoặc dùng *Guided Macro Placement* (theo Cadence ASK).
  - Cố định: `setInstancePlacementStatus -status fixed`.
  - Tạo halo: `addHaloToBlock`.

### 3.2 Soft macro

- **Chưa có layout.** Chỉ là RTL / netlist của một khối (vd CPU core, một sub-block).
- **Linh hoạt:**
  - Có thể **tổng hợp lại** cho node khác (technology-independent).
  - **Đổi hình dạng / diện tích** ở floorplan.
  - Tool **tối ưu được bên trong**.
- Đổi lại, timing / diện tích **chưa chắc chắn** cho tới khi implement xong.
- **Hai cách dùng soft macro:**
  1. **Flat:** khối vẫn nằm trong design hiện tại. Ở floorplan chỉ **giới hạn vùng** cho std cell của nó:
     - **Innovus** (theo Cadence ASK) có các **module constraint**:
       - **Guide**: gợi ý, cell đặt gần vùng.
       - **Soft guide**: gom cell lại gần nhau.
       - **Region**: cell của module phải ở trong vùng, cell khác vẫn được vào.
       - **Fence**: cứng nhất; cell của module phải ở trong, cell ngoài không được vào.
     - **FC**: dùng **bound** (`create_bound`, loại soft / hard...).
  2. **Hierarchical:** khối được làm riêng thành một block (partition).
     - FC dùng `shape_blocks` để định hình dạng và diện tích block, theo SolvNet.
     - Ở top-level, block được thay bằng **abstract** (pin + interface) hoặc **ETM** (timing model).
     - Khi block làm xong, abstract được cập nhật lên top. Lúc này với top, nó "cứng" lại giống một hard macro.

> Đây là chỗ hay nhầm: một **block** đã implement xong (có GDS / LEF / ETM) thì khi đưa lên top, top coi nó như **hard macro**. Nhưng khi đang ở giai đoạn định hình dạng thì nó là **soft macro**.

---

## 4. IO pad

Slide 13.1 (Drive): IO pad **nối core logic ra thế giới bên ngoài**. Đặt thành **IO ring** quanh die. Một signal pad gồm (xem Hình 3a):

| Phần | Vai trò |
|---|---|
| **Bonding pad** | Miếng kim loại lớn để hàn bond wire (wire-bond) hoặc nối bump (flip-chip) |
| **ESD** (PMOS lên IOVDD, NMOS xuống IOVSS) | Xả dòng tĩnh điện, bảo vệ transistor nhỏ trong core |
| **Điện trở** (PAD → PADNORES) | Hạn dòng, thêm một lớp bảo vệ |
| **Pad logic** | Buffer vào / ra (drive mạnh để lái tải ngoài chip), level shifter (IOVDD sang VDD core), pull-up / pull-down |

- **Các loại cell trên IO ring:**
  - **Signal pad**: input, output, bidirectional.
  - **Power pad**: VDD / VSS cho core, IOVDD / IOVSS cho IO.
  - **Corner cell** ở 4 góc.
  - **Pad filler / spacer** lấp khe để nối liền các rail của ring.
- **Kích thước cố định.** Vị trí theo **pin-out của package**.
- **Block-level:** không có IO pad, chỉ có **pin** (port) ở cạnh block (xem [Q2](Q2_INPUT_OUTPUT_of_Floorplan.md)).
- **Lệnh FC** (SolvNet):
  - `create_io_ring`: định nghĩa vùng IO ring.
  - `place_io`: đặt pad.
  - `get_cells -filter "design_type==pad"`: lấy danh sách pad.
- **Lệnh Innovus** (theo Cadence ASK):
  - Đặt pad bằng **IO file** (`loadIoFile`) hoặc đọc **DEF**.
  - IO file hỗ trợ thứ tự pad theo chiều kim đồng hồ, ngược chiều, hoặc trái → phải / dưới → trên.
  - Lấp khe bằng `addIoFiller`.

---

## 5. Lệnh tham khảo — lọc từng loại trong tool

| Việc | Fusion Compiler / ICC2 | Innovus |
|---|---|---|
| Lấy hard macro | `get_cells -hier -filter "design_type==macro"` | `dbGet [dbGet -p2 top.insts.cell.baseClass block].name` |
| Lấy IO pad | `get_cells -hier -filter "design_type==pad"` | `dbGet [dbGet -p2 top.insts.cell.baseClass pad].name` |
| Đặt macro | `create_placement -floorplan`, hoặc `set_cell_location` | `placeInstance`, *Guided Macro Placement* |
| Cố định macro | `set_attribute [get_cells ...] physical_status fixed` | `setInstancePlacementStatus -status fixed` |
| Halo / keepout | `create_keepout_margin` | `addHaloToBlock` |
| Soft macro (flat) | `create_bound` | `createGuide` / `createRegion` / `createFence` |
| Soft macro (hier) | `shape_blocks`, abstract / ETM | partition, ETM |
| IO pad | `create_io_ring`, `place_io` | `loadIoFile`, `addIoFiller` |

> **Chưa kiểm tra trên tool:** cú pháp `dbGet ... baseClass block/pad`, `set_cell_location`, `createGuide/createRegion/createFence`, `addHaloToBlock`, `loadIoFile`, `addIoFiller` lấy từ hiểu biết chung, không phải từ câu trả lời của SolvNet / ASK lần này. Cột FC lấy theo SolvNet. Kiểm tra lại bằng `man <lệnh>` trước khi dùng.

---

## Ghi nhớ

1. **Std cell:** nhỏ, **cao cố định / rộng thay đổi**, nằm trên **row**, placer tự đặt. LEF `CLASS CORE`.
2. **Hard macro:**
   - **Layout cố định** (GDS, LEF, .lib), là hộp đen, gắn với 1 node.
   - Đặt ở floorplan, thêm halo, rồi **fixed**. LEF `CLASS BLOCK`.
3. **Soft macro:**
   - **RTL / netlist**, hình dạng **linh hoạt**, tối ưu được.
   - Flat: dùng guide / region / fence / bound.
   - Hierarchical: dùng `shape_blocks`, abstract, ETM. Làm xong thì top coi như hard macro.
4. **IO pad:**
   - Gồm **bonding pad + ESD + pad logic**, nằm trên **IO ring** quanh die. LEF `CLASS PAD`.
   - Block-level không có pad, chỉ có pin.
5. Thứ tự ở floorplan: **IO pad / pin → hard macro (+ halo, fixed) → vùng cho soft macro → row cho std cell**. Std cell được đặt sau, ở bước Placement.
