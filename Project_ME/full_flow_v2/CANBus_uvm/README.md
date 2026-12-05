# CANBus UVM Verification (`full_flow/CANBus_uvm`)

Môi trường kiểm thử **UVM (SystemVerilog)** kết nối trực tiếp vào IP Core **`rf_can_core_top`** (không qua AXI4-Stream), hỗ trợ **Functional Coverage**, **Code Coverage (Xcelium)** và đối chiếu đầu ra phần cứng với **Golden Reference từ phần mềm** (`forest_structure.json`).

## 1. Cấu trúc thư mục

```text
CANBus_uvm/
├── README.md
├── golden_ref/
│   ├── gen_golden_ref.py        # Script Python sinh Golden Reference từ model SW
│   └── golden_vectors.txt       # 500 vector CAN (50 mẫu thực + 450 mẫu đa dạng) kèm kết quả SW
└── uvm/
    ├── filelist.f               # Danh sách biên dịch RTL (.sv) + UVM (DUT: rf_can_core_top)
    ├── can_core_if.sv           # Interface trực tiếp cho rf_can_core_top (wt_* + valid_in/done)
    ├── can_seq_item.sv          # Transaction hỗ trợ TX_WEIGHT_LOAD & TX_CAN_FRAME
    ├── can_weight_load_seq.sv   # Pha 1: Nạp 21 file tree_*.mem vào bộ nhớ DUT (wt_wr_en)
    ├── can_frame_seq.sv         # Pha 2: Đọc golden_vectors.txt và gửi CAN frame (valid_in)
    ├── can_driver.sv            # Driver lái trực tiếp handshake ready/valid_in & wt_wr_en
    ├── can_monitor.sv           # Monitor bắt valid_in&&ready, đếm cycle và bắt done
    ├── can_agent.sv             # Agent bọc Sequencer, Driver, Monitor
    ├── can_scoreboard.sv        # Đối chiếu DUT vs SW Golden Reference + in bảng chứng minh
    ├── can_coverage.sv          # Functional Coverage cho Pha 1 (Weight) & Pha 2 (CAN Frame)
    ├── can_env.sv               # Môi trường UVM (Agent + Scoreboard + Coverage)
    ├── can_base_test.sv         # Test chạy tuần tự Pha 1 -> Pha 2
    ├── can_uvm_pkg.sv           # Package UVM
    └── tb_top.sv                # Top testbench khởi tạo rf_can_core_top và chạy UVM
```

## 2. Chạy trên server Cadence Xcelium (`xrun`)

```bash
cd /home/thangdtc.23ce/full_flow/CANBus_uvm/uvm

xrun -64bit -sv -uvm -uvmhome CDNS-1.2 \
    -f filelist.f \
    -top tb_top \
    -coverage all \
    -covdut rf_can_core_top \
    -covtest can_base_test \
    -covoverwrite \
    +UVM_TESTNAME=can_base_test \
    +UVM_VERBOSITY=UVM_LOW \
    -l xrun_uvm.log
```

Xuất báo cáo Code Coverage + Functional Coverage bằng `imc`:

```bash
imc -execcmd "load -run cov_work/scope/can_base_test; report -summary -metrics all -out cov_summary.txt; report -detail -metrics block:expr:fsm:toggle:functional -out cov_detail.txt"
```
