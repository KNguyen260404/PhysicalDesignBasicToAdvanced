# Q6 — Aspect ratio là gì? Ảnh hưởng thế nào đến routing (tỉ lệ track ngang / dọc)?

Câu 6 trong [danh sách câu hỏi Floorplan](README_FLOORPLAN_QUESTIONS.md) (mức Cơ bản). Câu trước: [Q5 — Utilization](Q5_Utilization.md)
Nguồn: Synopsys.ai Copilot (SolvNet, `initialize_floorplan -side_ratio`), Cadence ASK AI (Innovus Text Command Reference — `floorPlan`, *Guidelines and recommendations for macro placement*). Câu này gắn tag [SN]; trong slide Drive Week02 không có slide riêng về aspect ratio. Tra cứu ngày 06/12/2026.

## Trả lời ngắn

- **Aspect ratio (AR)** = tỉ lệ **chiều cao / chiều rộng** của core (hoặc die).
  - Innovus `floorPlan -r {AR density ...}`: AR = H / W. 1.0 là vuông, > 1 là cao, < 1 là rộng.
  - FC `initialize_floorplan -side_ratio` cho tỉ lệ các cạnh. Theo SolvNet, `-side_ratio {2.0 1.0}` nghĩa là rộng gấp đôi cao.
- **Ảnh hưởng tới routing:**
  - **Tài nguyên route trên mỗi µm²** (số track ngang / dọc) chỉ phụ thuộc **số layer và pitch** của mỗi hướng, **không** phụ thuộc hình dạng.
  - Hình dạng thay đổi **nhu cầu**:
    - Block **rộng**: net trải ngang, cần **nhiều dây ngang**, nên **layer ngang nghẽn trước**.
    - Block **cao**: ngược lại, cần nhiều dây dọc.
  - AR lệch xa: một hướng **hết track**, hướng kia còn dư. **Dây dài hơn** nên delay tăng.
- **Chọn AR:**
  - Mặc định **gần 1.0 (vuông)**: cân bằng 2 hướng. Cadence ASK nói vùng random logic vuông thì đạt **density cao nhất**, AR > 4 thì density giảm mạnh.
  - Chỉnh lệch khi:
    - Tài nguyên route ngang / dọc chênh nhau.
    - Top cho sẵn "slot" có hình dạng cố định.
    - Cần nhiều pin ở một phía.
    - Cần xếp macro cho nông (macro depth 1–2).

---

## 1. Aspect ratio là gì?

### Hình 1 — Cùng diện tích, 3 aspect ratio

![Aspect ratio shapes](images/Q6_01_aspect_ratio_shapes.svg)

| | Innovus | Fusion Compiler |
|---|---|---|
| Định nghĩa | AR = **H / W** | `-side_ratio`: tỉ lệ các cạnh. Theo SolvNet, `{2.0 1.0}` = **rộng gấp đôi cao** |
| Vuông | `floorPlan -r {1.0 0.7 ...}` | mặc định (không cho `-side_ratio`) |
| Rộng (W = 2H) | `floorPlan -r {0.5 0.7 ...}` | `initialize_floorplan -side_ratio {2.0 1.0} ...` |
| Áp cho core hay die | `-coreMarginsBy io / die` (xem Q3) | `-control_type core` (mặc định) / `die` |

> Khi đọc spec hay script, phải xem tool đó định nghĩa **H/W hay W/H**: cùng số 2.0 có thể là block cao hoặc block rộng.

**Liên hệ với Q5:** khi tạo floorplan theo utilization, tool tính **diện tích core** từ utilization (xem [Q5](Q5_Utilization.md)), sau đó dùng **AR** để chia ra W và H:

```
Core area = Std cell area / utilization
H / W = AR   →   W = √(Area / AR),   H = AR × W
```

Ví dụ: core area 120,000 µm², AR = 0.75 → W = √(120,000 / 0.75) = 400 µm, H = 300 µm (như ví dụ ở [Q3](Q3_Die_Core_Size.md)).

---

## 2. Aspect ratio ảnh hưởng routing thế nào?

### Hình 2 — Supply và demand của tài nguyên route

![Routing supply demand](images/Q6_02_routing_supply_demand.svg)

**Supply (tài nguyên route):**
- Mỗi metal layer có **1 hướng ưu tiên** (xem [Q4](Q4_Site_Row_Track_Pitch.md)), xen kẽ ngang / dọc.
- Số track trên **mỗi µm²** của hướng ngang ∝ `n_H / pitch_H` (n = số layer ngang), hướng dọc ∝ `n_V / pitch_V`.
  - Hai con số này **không đổi** dù block vuông, rộng hay cao.

**Demand (nhu cầu dây):**
- Với random logic, cell nối nhau trải khắp core. Chiều dài dây **ngang** trung bình tỉ lệ với **W**, dây **dọc** tỉ lệ với **H**.
  - Block **rộng** (W > H): nhu cầu dây **ngang** lớn hơn, **layer ngang nghẽn trước** (Hình 2).
  - Block **cao** (H > W): nhu cầu dây **dọc** lớn hơn, **layer dọc nghẽn trước**.

**Cân bằng congestion:**

```
W / H  ≈  (n_H / pitch_H) / (n_V / pitch_V)
```

- Tài nguyên ngang **nhiều hơn** (nhiều layer ngang hơn hoặc pitch nhỏ hơn): làm block **rộng hơn một chút**.
- Tài nguyên dọc nhiều hơn: làm block **cao hơn một chút**.
- Gần bằng nhau: giữ **vuông**.

**Ví dụ** (số giả định):
- Dùng cho signal: layer ngang M2, M4, M6 (pitch 0.080 µm); layer dọc M3, M5, M7 (pitch 0.064 µm).
- `(3 / 0.080) / (3 / 0.064) = 37.5 / 46.9 ≈ 0.8`, tức W / H ≈ 0.8, **AR (H/W) ≈ 1.25**: block hơi cao vì tài nguyên dọc nhiều hơn.

> **Lưu ý về câu trả lời của SolvNet:** SolvNet đưa ra hướng dẫn đúng: *tài nguyên ngang nhiều hơn thì làm block rộng hơn; mặc định vuông 1.0*. Nhưng có câu diễn đạt "block rộng có nhiều track ngang hơn, nghẽn layer dọc trước", ngược với cách tính supply / demand ở trên. Ở đây giải thích theo **supply / demand** để nhất quán với hướng dẫn chọn AR.
> Công thức chỉ là **ước lượng thô** cho random logic. Congestion thật còn phụ thuộc macro, pin, PG, M1 / local routing, và phải xem **congestion map** sau placement.

**Ảnh hưởng khác:**

| Yếu tố | Ảnh hưởng của AR |
|---|---|
| **Wirelength / timing** | AR lệch xa thì net nối 2 đầu theo chiều dài trở nên rất dài, delay và power tăng. Vuông thì khoảng cách xa nhất ngắn nhất. |
| **Density** | Theo Cadence ASK: random logic trong vùng **vuông** đạt density cao nhất. **AR > 4** thì density đạt được thấp hơn nhiều. |
| **Pin / IO** | Cạnh dài có nhiều chỗ đặt pin. Xem Hình 3a. |
| **Macro** | AR ảnh hưởng cách xếp macro (macro depth). Xem Hình 3b. |

### Hình 3 — Pin và macro

![Pins and macros](images/Q6_03_pins_macros.svg)

- **(a) Pin:**
  - Pin ở cạnh trên / dưới thường nằm trên layer **dọc**: số chỗ ≈ `W / pitch_V × số layer`.
  - Pin ở cạnh trái / phải nằm trên layer **ngang**: số chỗ ≈ `H / pitch_H × số layer`.
  - Phía nào có nhiều pin (theo top) thì cạnh đó phải đủ dài.
- **(b) Macro depth:**
  - Cadence ASK khuyên giữ **macro depth 1–2** (macro chỉ xếp 1–2 lớp từ cạnh vào) để CTS, tối ưu và DFT tốt.
  - Có thể **đổi AR** để macro xếp nông hơn.
  - Core quá hẹp thì macro phải chồng sâu, macro ở giữa bị kẹt, pin khó ra ngoài.

---

## 3. Chọn aspect ratio thế nào?

| Trường hợp | Cách chọn |
|---|---|
| Không có ràng buộc gì (random logic) | **AR ≈ 1.0** (SolvNet, Cadence ASK). |
| Tài nguyên route ngang / dọc chênh nhau | Chỉnh nhẹ theo công thức `W/H ≈ (n_H/p_H)/(n_V/p_V)`. |
| **Block-level, top cho sẵn slot** | AR **theo slot của top** (vd slot rộng gấp đôi cao thì FC `-side_ratio {2.0 1.0}`). Thường die cho sẵn luôn nên AR là cố định (xem [Q3](Q3_Die_Core_Size.md)). |
| Nhiều pin dồn về 1 phía | Kéo dài cạnh đó để đủ chỗ pin. |
| Nhiều macro / macro dài | Chọn hình dạng để xếp macro gọn, **macro depth 1–2**. |
| Tránh | **AR quá lệch** (> ~2–3, và nhất là > 4): density thấp, dây dài, nghẽn 1 hướng. |

> Cadence ASK cũng gợi ý: trước khi chốt, xem **data flow** của design để chọn kiểu floorplan (macro ở viền, island, doughnut), rồi chọn AR phù hợp với kiểu đó. Thử nhiều phương án prototype rồi so **congestion map**.

---

## Ghi nhớ

1. **AR = H / W** (Innovus `-r`). FC dùng `-side_ratio` (theo SolvNet, `{2.0 1.0}` = rộng gấp đôi cao). Đọc kỹ định nghĩa của từng tool.
2. Tài nguyên route / µm² **không đổi theo hình dạng**. AR thay đổi **nhu cầu**: block rộng cần nhiều dây ngang, block cao cần nhiều dây dọc.
3. Cân bằng: `W/H ≈ (n_H/pitch_H) / (n_V/pitch_V)`. Không có lý do đặc biệt thì **giữ ≈ 1.0**.
4. AR lệch xa thì nghẽn một hướng, dây dài, density thấp (AR > 4 rất xấu).
5. Block-level: AR thường **do top quyết định**. Kiểm tra đủ chỗ pin và xếp macro nông (depth 1–2).
