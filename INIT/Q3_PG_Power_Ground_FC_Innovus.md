# Q3 — PG là gì? Build PG thế nào? Có theo rule tech node (5nm, 7nm...) không? (Fusion Compiler & Innovus)

PG (Power/Ground) — bước cuối của Floorplan: dựng mạng nguồn cho toàn bộ design.
Nguồn: slide training Power Planning (`PD_fundamental_answer_v1.pdf`, Week07), Synopsys.ai Copilot (SolvNet) và Cadence ASK — 05/12/2026.

Ký hiệu nguồn: **[Slide]** slide training · **[SN]** SolvNet (FC) · **[CA]** Cadence ASK (Innovus) · **[KT]** kiến thức chung, chưa được SolvNet / Cadence ASK xác nhận.

> Hình minh họa được vẽ lại (SVG) theo nội dung slide, không dùng ảnh chụp slide.

---

## 1. PG là gì?

![Power planning overview](images/Q3_01_power_planning_overview.svg)

**PG network** là toàn bộ mạng dây nguồn **VDD** và đất **VSS**, cấp điện cho mọi macro, standard cell và IO trong design.

Theo [Slide]:
- PG (Power Planning) là **bước cuối của Floorplan phase**.
- Mạng nguồn gồm: **Power Ring, Stripe/Strap, Rail, Trunk**.
- **Mục tiêu:** cấp nguồn cho mọi cell, **giảm IR drop**, **tránh EM** (electromigration).

Đọc hình:
- **Pad** (hai bên die): nơi VDD/VSS từ ngoài chip đi vào.
- **Trunk**: đoạn dây dày nối pad vào ring.
- **Ring**: vòng VSS (ngoài) và VDD (trong) chạy quanh core.
- **Stripe**: lưới dây ngang (Mn) và dọc (Mn+1) phủ toàn core, nối vào ring → tạo **mesh**.
- **Rail**: dây mảnh trên M1 chạy theo từng row standard cell, nhận nguồn từ stripe qua via.
- Dòng điện đi: **Pad → Trunk → Ring → Stripe (mesh) → Via stack → Rail (M1) → Std cell**.

---

## 2. Cấu trúc Ring – Stripe – Trunk

![Ring Stripe Trunk](images/Q3_02_ring_stripe_trunk.svg)

- **Ring** (2 vòng VSS / VDD): phân phối nguồn đều quanh core.
- **Horizontal stripe** và **vertical stripe** nằm trên **hai metal layer khác nhau** (ngang trên Mn, dọc trên Mn+1).
- **Via array** đặt tại giao điểm **cùng net** (VDD–VDD, VSS–VSS) và chỗ stripe chạm ring → ring + stripe thành **PG mesh**. Giao điểm khác net thì không có via.
- **Trunk**: nối PWR pad / GND pad vào ring.

---

## 3. Power Rail — standard cell lấy nguồn từ PG mesh như thế nào?

![Power Rail](images/Q3_03_power_rail.svg)

- **Rail** nằm trên **metal thấp (M1)**, chạy **ngang** theo mỗi row standard cell.
- Standard cell có **VDD ở cạnh trên, VSS ở cạnh dưới**. Các row được lật xen kẽ (N / FS) nên **2 row kề nhau dùng chung 1 rail**.
- Rail nối lên **power stripe ở metal trên** bằng **via stack** — nguồn được "thả" từ metal trên cùng xuống M1 (hình bên phải).

---

## 4. Build PG như thế nào? (các bước)

Theo [Slide]:
1. **Tạo net Power/Ground** (VDD, VSS).
2. **Nối pin PG của cell vào VDD/VSS** (logical connection).
3. **Tạo VDD/VSS cấp cho Core và Macro** (ring, nối macro).
4. **Tạo stripe để cấp cho cell bên trong** (mesh + rail).

Lệnh tương ứng:

| Bước | Fusion Compiler [SN] | Innovus |
|---|---|---|
| 1–2. Tạo net PG, nối pin | `create_net -power VDD`, `create_net -ground VSS`, `connect_pg_net` (có UPF: `connect_pg_net -automatic`) | `connect_global_net` [CA] |
| 3. Ring | `create_pg_ring_pattern` + `set_pg_strategy` | Power > Power Planning > Add Ring [CA]; lệnh `add_rings` [KT] |
| 3. Nối PG macro | `create_pg_macro_conn_pattern` + `set_pg_strategy` | `route_special` [KT] |
| 4. Mesh / stripe | `create_pg_mesh_pattern` + `set_pg_strategy` | `add_stripes` [KT] |
| 4. Std-cell rail | `create_pg_std_cell_conn_pattern` + `set_pg_strategy` | `route_special` (sroute) [KT] |
| Via (tùy chọn) | `set_pg_via_master_rule` | via rule trong `add_stripes` / `route_special` [KT] |
| Tạo PG | `compile_pg -strategies {...}` | (các lệnh trên vẽ trực tiếp) |
| Kiểm tra | `check_pg_drc`, `check_pg_connectivity`, `check_pg_missing_vias` | `check_drc`, `check_connectivity` [KT] |

Trong FC: **pattern** (hình dạng: layer, width, pitch) → **strategy** (đặt pattern vào vùng nào, net nào) → **`compile_pg`** (vẽ ra thật).

---

## 5. Có nên tuân theo rule của tech node (5nm, 7nm...) không?

**Có — bắt buộc** [SN]. PG phải theo rule của foundry cho node đang làm:
- **Width / pitch** của strap trên từng layer (rule EM/IR khác nhau theo node).
- **Via**: loại via, kích thước via array, via stack.
- **Track alignment**: strap nằm đúng track, khớp row cell và pin macro.
- **Coloring / double patterning** (bắt buộc ở 7nm, 5nm).
- **EM rule**: width tối thiểu, dòng tối đa.

Các rule này nằm trong **tech file**; tool kiểm tra theo đó. Không theo → PG bị DRC, EM, hoặc IR drop không qua signoff.

## Nguyen's Answer : 
- PG thì build từ dưới lên , càng lên cao thanh metal , VIA càng lớn ra . PG là một checklist item quan trọng , phải check từng metal một , xem có bị miss chỗ nào không . CÓ một số tech node có layer là VIA . Nên phải check cẩn thận Rule từ Tech Node (đa số dự án sẽ luôn có docs để define con số cho từng layers) và phải check kĩ width , height , spacing , ... Đôi khi đường data define default , nhưng đường clock thì sẽ có thể dính NDR rules (Ex:2w3s --> double witdh , triple spacing) nên có thể cùng layer nhưng đường này to hơn đường kia là bình thường .(Chờ Nguyên lên senior , rồi build PG . Rồi lúc đó quay lại đây cho thêm lời khuyên . Hẹn 2029!!!!).
