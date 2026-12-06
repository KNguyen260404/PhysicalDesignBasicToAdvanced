# Q2 — Input và Output của bước Floorplan là gì? Ý nghĩa của từng file input?

Câu 2 trong [danh sách câu hỏi Floorplan](README_FLOORPLAN_QUESTIONS.md) (mức Cơ bản). Câu trước: [Q1 — Floorplan là gì?](Q1_What_is_Floorplan.md)
Nguồn: tài liệu Drive `PD_fundamental_answer_v1.pdf` (Week02 — *Input and Output of FloorPlanning*, LEF / tech file / DEF / SDC / UPF), Synopsys.ai Copilot (SolvNet, Fusion Compiler), Cadence ASK AI (Innovus User Guide — *Saving and Loading Floorplan Data*). Tra cứu ngày 06/12/2026.

## Trả lời ngắn

- **Input** của floorplan gồm 5 nhóm (giống slide Week02 trên Drive):
  1. **Logic:** gate-level netlist (`.v`), constraint (`.sdc`).
  2. **Thư viện vật lý:** tech file (`.tf`) / tech LEF, cell & macro LEF (FC dùng NDM frame view).
  3. **Timing / RC:** timing lib (`.lib` / `.db`), RC model (TLU+ cho FC, QRC tech / cap table cho Innovus).
  4. **Power intent:** UPF (`.upf`) hoặc CPF.
  5. **Ràng buộc từ top:** DEF từ top đẩy xuống (`.def`), IO file (`.io`).
- **Output** của floorplan:
  - **DEF** chứa die/core, rows, tracks, IO pin đã đặt, macro đã đặt (FIXED), blockage, region.
  - **Floorplan script / file** (FC `write_floorplan`, Innovus `saveFPlan` / `writeFPlanScript`) lưu thêm những thứ DEF không chứa hết (keepout margin, bound, voltage area...).
  - **Database đã lưu** để bước PG mở lại chạy tiếp.
  - **Report check floorplan** sạch lỗi.

### Hình 1 — Input → Floorplan → Output

![Floorplan input output detail](images/Q2_01_floorplan_io_detail.svg)

---

## 1. Ý nghĩa của từng file input

| File | Tool | Bên trong có gì | Floorplan dùng để làm gì | Bắt buộc? |
|---|---|---|---|---|
| **Gate-level netlist** (`.v`) | Cả 2 | Output của Synthesis: danh sách instance (std cell, macro), port, net nối giữa chúng. | Biết **có những macro / pin nào** cần đặt và **ai nối với ai** (flyline) để quyết định đặt macro gần IO hay gần macro khác. | Có |
| **Tech file** (`.tf`, FC) / **Tech LEF** (Innovus) | FC: `.tf` · Innovus: tech LEF | Unit, manufacturing grid, layer (tên, routing/cut, **hướng ưu tiên**, **pitch**, width, spacing), via, **site**. | Tạo **row / site** cho std cell, **routing track**, kiểm tra grid. Phải có trước khi tạo die/core. | Có |
| **Cell / Macro LEF** (Innovus) · **NDM frame view** (FC) | Cả 2 | Mỗi cell/macro: `CLASS` (CORE, BLOCK, PAD), `SIZE` (rộng × cao), `SYMMETRY`, **pin** (tên, hướng, layer, toạ độ), `OBS` (vùng cấm route bên trong). | Biết **kích thước macro** để xếp, **vị trí pin macro** để chọn orientation (pin quay vào core), blockage bên trong macro. | Có |
| **Timing lib** (`.lib` / `.db`) | Cả 2 | Delay, transition, setup/hold, power của từng cell theo PVT corner. FC đóng gói vào NDM khi làm lib prep. | **Gián tiếp:** ước lượng timing khi đặt pin / macro theo timing. Không cần để dựng die/core. | Gián tiếp |
| **RC model:** TLU+ (FC) / QRC tech, cap table (Innovus) | Cả 2 | Điện trở, tụ của dây theo từng layer và độ rộng / khoảng cách. | **Gián tiếp:** ước lượng delay dây khi đánh giá vị trí macro, pin. | Gián tiếp |
| **SDC** (`.sdc`) | Cả 2 | `create_clock`, `set_input_delay` / `set_output_delay`, false path, multicycle, max transition / cap / fanout. | Biết **path nào critical** để đặt pin / macro liên quan gần nhau. Dùng khi đặt macro / pin theo timing. | Có (cho timing) |
| **UPF** (`.upf`) / **CPF** | Cả 2 (CPF chỉ Innovus) | Power domain, supply port / net, isolation, level shifter, retention, power switch. | Tạo **voltage area** cho từng power domain, chuẩn bị cho PG nhiều nguồn. | Có nếu nhiều domain |
| **DEF từ top** (`.def`) | Cả 2 | `DIEAREA`, `PINS` (vị trí pin), có thể có `COMPONENTS` (macro đặt sẵn), `BLOCKAGES`, `ROWS`, `TRACKS`. | **Kích thước block và vị trí pin** do top quyết định. Block phải khớp với top. | Có ở block-level |
| **IO file** (`.io`) | Chủ yếu Innovus | Thứ tự / vị trí IO pad, pin quanh chip. | Đặt IO pad (chip-level) hoặc pin theo file. | Tùy design |

> **Ghi chú:**
> - Theo SolvNet: netlist, tech file, NDM, DEF, UPF, SDC được lệnh floorplan dùng **trực tiếp**. `.db` và TLU+ chỉ dùng **gián tiếp** (ước lượng timing / RC), không bắt buộc để dựng die/core.
> - Theo Cadence ASK: input của Innovus gồm netlist (Verilog / OA), tech LEF + cell/macro LEF, `.lib`, QRC tech / cap table, SDC, CPF/UPF, IO file. Floorplan có thể tạo mới trong Innovus hoặc đọc vào từ `.fp` / DEF.
> - **Tech LEF vs tech file:** theo slide Drive, tech LEF dùng cho PnR (Innovus). Tech file `.tf` của Synopsys cũng chứa layer, pitch, rule..., còn bộ rule đầy đủ cho DRC / LVS / extraction nằm ở rule deck riêng của foundry.

### Hình 2 — Mỗi file cho floorplan biết phần nào

![File to floorplan map](images/Q2_02_file_to_floorplan_map.svg)

---

## 2. Ví dụ nội dung file (rút gọn, minh họa)

**Tech LEF:** cho biết site (để tạo row) và layer (để tạo track):

```
SITE core
  CLASS CORE ;
  SIZE 0.054 BY 0.270 ;      # 1 site: rộng 0.054um, cao = 1 row
END core

LAYER M2
  TYPE ROUTING ;
  DIRECTION VERTICAL ;       # hướng route ưu tiên
  PITCH 0.064 ;              # khoảng cách 2 track
  WIDTH 0.032 ;
END M2
```

**Macro LEF:** cho biết kích thước và vị trí pin của macro:

```
MACRO SRAM_512x32
  CLASS BLOCK ;
  SIZE 120.5 BY 80.2 ;       # kích thước macro (um)
  PIN A[0]
    DIRECTION INPUT ;
    PORT
      LAYER M4 ;
        RECT 10.00 0.00 10.10 0.50 ;   # pin nằm ở cạnh dưới
    END
  END A[0]
  OBS                        # vùng cấm route bên trong macro
    LAYER M1 ; RECT 0 0 120.5 80.2 ;
  END
END SRAM_512x32
```

**DEF từ top:** cho biết die size và vị trí pin của block:

```
DIEAREA ( 0 0 ) ( 800000 600000 ) ;      # đơn vị DB, vd 1000 = 1um
PINS 1 ;
  - clk + NET clk + DIRECTION INPUT + USE CLOCK
    + LAYER M5 ( -50 0 ) ( 50 200 )
    + PLACED ( 400000 600000 ) S ;       # pin clk ở giữa cạnh trên
END PINS
```

**UPF:** cho biết power domain để tạo voltage area:

```
create_power_domain PD_TOP
create_power_domain PD_LOW -elements {u_core_low}
```

---

## 3. Output của bước Floorplan

| Output | FC | Innovus | Chứa gì | Dùng để làm gì |
|---|---|---|---|---|
| **DEF** | `write_def` | `defOut` / `write_def` | `DIEAREA`, `ROWS`, `TRACKS`, `PINS` (IO đã đặt), `COMPONENTS` (macro **FIXED**), `BLOCKAGES`, `REGIONS`. | Trao đổi với tool khác, gửi lên top, đọc lại khi chạy lại flow. |
| **Floorplan script / file** | `write_floorplan` → thư mục gồm `floorplan.def` + `floorplan.tcl` | `saveFPlan` (`.fp`), `writeFPlanScript` (Tcl) | Phần DEF không diễn tả hết: keepout margin, bound, voltage area, blockage đặc biệt, net attribute... | Tái tạo floorplan ở session khác, chạy lại nhanh không cần làm tay. |
| **Database đã lưu** | `save_block` (NDM block, đặt label kiểu `floorplan`) | `saveDesign` / `write_db` | Toàn bộ design ở trạng thái sau floorplan. | Bước **PG** mở lại để chạy tiếp. |
| **Report check** | `check_floorplan_rules`, `check_design -checks dp_pre_*` | `checkFPlan` / `check_floorplan` | Lỗi macro out-of-core, overlap, off-grid, narrow channel, tCIC... | Phải sạch (hoặc waive có lý do) trước khi qua PG. |

> **Khác biệt so với slide Drive:** slide Week02 ghi output DEF có cả *Power Grid Designed* và *Power Pre-Routing*, vì ở đó power planning được tính là một phần của floorplan.
> Trong flow chia bước `INIT → Floorplan → PG`, **DEF sau floorplan chưa có PG**. PG (ring, stripe, rail) chỉ xuất hiện trong DEF sau bước PG. Xem [INIT/Q3](../INIT/Q3_PG_Power_Ground_FC_Innovus.md).

---

## 4. Lệnh đọc input và ghi output (tham khảo nhanh)

| Việc | Fusion Compiler | Innovus (legacy / Stylus) |
|---|---|---|
| Tech + thư viện vật lý | `create_lib -technology <x.tf> -ref_libs {<cell.ndm> <macro.ndm>}` | `set init_lef_file {tech.lef cell.lef macro.lef}` / `read_physical -lef {...}` |
| Netlist | `read_verilog -top <top> <x.v>`, rồi `link_block` | `set init_verilog` / `read_netlist`, rồi `init_design` |
| Timing lib + RC + SDC | `.db` nằm trong NDM. `read_parasitic_tech -tlup ... -layermap ...`. `read_sdc` (theo mode / scenario) | Khai báo trong MMMC file (lib, QRC tech, SDC): `set init_mmmc_file` / `read_mmmc` |
| UPF | `load_upf`, `commit_upf` | `read_power_intent -1801 <x.upf>`, `commit_power_intent` |
| DEF từ top | `read_def` | `defIn` / `read_def` |
| IO file | (thường dùng `place_pins` + constraint) | `loadIoFile` / `read_io_file` |
| Ghi output | `write_def`, `write_floorplan`, `save_block` | `defOut`, `saveFPlan`, `writeFPlanScript`, `saveDesign` / `write_db` |

---

## Ghi nhớ

1. Input = **logic** (netlist, SDC) + **thư viện vật lý** (tech, LEF/NDM) + **timing / RC** (lib, TLU+/QRC) + **power intent** (UPF) + **ràng buộc từ top** (DEF, IO).
2. Để **dựng die/core và xếp macro** thì bắt buộc có: netlist, tech, LEF/NDM, DEF top (block-level). Lib và RC dùng gián tiếp để đặt theo timing.
3. Output = **DEF** + **floorplan script / file** + **database** + **report check sạch**.
4. DEF không lưu hết mọi thứ: FC dùng `write_floorplan` (DEF + Tcl), Innovus dùng `saveFPlan` / `writeFPlanScript` để giữ đủ keepout, bound, voltage area.
5. Trong flow chia bước, output floorplan **chưa có PG**. PG làm ở bước sau.

Danh sách đầy đủ file IN/OUT của cả flow PnR: xem [INIT/Q1](../INIT/Q1_Inputs&Outputs_FC_Innovus.md).
