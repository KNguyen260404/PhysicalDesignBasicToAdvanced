# 02 — Kiểm chứng UVM (`CANBus_uvm`)

## 1. Kiến trúc testbench

```mermaid
flowchart LR
    SEQ["can_weight_load_seq<br/>can_frame_seq"] --> DRV["can_driver"]
    DRV --> IF["can_core_if"]
    IF --> DUT["rf_can_core_top"]
    IF --> MON["can_monitor"]
    MON --> SB["can_scoreboard<br/>so với golden_vectors.txt"]
    MON --> COV["can_coverage"]
```

| File | Vai trò |
|---|---|
| `can_seq_item.sv` | Transaction: khung CAN hoặc gói weight + kết quả kỳ vọng |
| `can_weight_load_seq.sv` | Phase 1: nạp 21 file `tree_*.mem` vào DUT |
| `can_frame_seq.sv` | Phase 2: phát 500 vector từ Golden Reference |
| `can_driver.sv` / `can_monitor.sv` | Lái / quan sát tín hiệu trên `can_core_if` |
| `can_scoreboard.sv` | So sánh `is_attack`, `attack_votes`, `normal_votes` với SW |
| `can_coverage.sv` | Covergroup cho Phase 1 (tree_id, addr) và Phase 2 (ID, DLC, nhãn) |
| `tb_top.sv` | Top module, clock/reset, khởi tạo UVM |

## 2. Golden Reference

- `golden_ref/gen_golden_ref.py` đọc model phần mềm (Random Forest đã huấn luyện, xuất CSV/JSON) và sinh **500 vector** (50 mẫu thực + 450 mẫu đa dạng) kèm nhãn và số phiếu từng lớp.
- Kết quả ghi vào `golden_vectors.txt`, scoreboard đọc trực tiếp.

## 3. Kết quả

| Chỉ số | Kết quả |
|---|---|
| Label Match | **500/500 (100.00%)** |
| Exact Vote Match | **500/500 (100.00%)** |
| UVM Error / Warning | 0 / 0 |
| Coverage Phase 1 | **100%** |
| Coverage Phase 2 | Cải thiện bằng `ignore_bins` (bin không thể xảy ra) + bổ sung mẫu Normal DLC=7 |

## 4. Lệnh chạy

```bash
cd CANBus_uvm/uvm
xrun -64bit -sv -uvm -uvmhome CDNS-1.2 -f filelist.f -top tb_top \
     -coverage all -covdut rf_can_core_top -covtest can_base_test -covoverwrite \
     +UVM_TESTNAME=can_base_test +UVM_VERBOSITY=UVM_LOW -l xrun_uvm.log

imc -execcmd "load -run cov_work/scope/can_base_test; report -summary -metrics all -out cov_summary.txt"
```
