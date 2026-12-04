# PhysicalDesignBasicToAdvanced

Repo học Physical Design từ cơ bản đến nâng cao, tập trung vào tool Synopsys (ICC2, Fusion Compiler, PrimeTime, Formality, ICV, SpyGlass).

Mỗi thành viên làm việc trên **nhánh riêng**. Nhánh `main` chỉ dùng để theo dõi: bảng thành viên và nhật ký bên dưới do GitHub Action tự cập nhật mỗi khi có người push.

## Thành viên & nhánh

<!-- AUTO:BRANCHES:START -->
| Nhánh | Commit gần nhất | Người commit | Nội dung | Số commit (so với main) |
|---|---|---|---|---|
| [`DaoTran_Test`](https://github.com/KNguyen260404/PhysicalDesignBasicToAdvanced/tree/DaoTran_Test) | 2026-12-04 22:29 | KNguyen260404 | Add member Trần Thị Đào (Test) | 1 |
| [`NguyenVo_QG`](https://github.com/KNguyen260404/PhysicalDesignBasicToAdvanced/tree/NguyenVo_QG) | 2026-12-04 21:28 | KNguyen260404 | Clone with plain git in Daily log workflow | 2 |
<!-- AUTO:BRANCHES:END -->

## Nhật ký push theo ngày (30 ngày gần nhất, giờ Việt Nam)

<!-- AUTO:LOG:START -->
### 2026-12-04 (Hôm nay)

| Giờ | Nhánh | Người commit | Nội dung | Commit |
|---|---|---|---|---|
| 22:29 | [`DaoTran_Test`](https://github.com/KNguyen260404/PhysicalDesignBasicToAdvanced/tree/DaoTran_Test) | KNguyen260404 | Add member Trần Thị Đào (Test) | [`4a660a3`](https://github.com/KNguyen260404/PhysicalDesignBasicToAdvanced/commit/4a660a334cff25549cc9e84a5a8d40ac86d32c32f17f1e077defc268b864a86e) |
| 21:28 | [`NguyenVo_QG`](https://github.com/KNguyen260404/PhysicalDesignBasicToAdvanced/tree/NguyenVo_QG) | KNguyen260404 | Clone with plain git in Daily log workflow | [`b2cc4f4`](https://github.com/KNguyen260404/PhysicalDesignBasicToAdvanced/commit/b2cc4f42cd250b3a008df51021958cfbefb6dc99b4701d5e6430d4b684b0f9a4) |
| 21:22 | [`NguyenVo_QG`](https://github.com/KNguyen260404/PhysicalDesignBasicToAdvanced/tree/NguyenVo_QG) | KNguyen260404 | Add Daily log workflow trigger | [`b21a841`](https://github.com/KNguyen260404/PhysicalDesignBasicToAdvanced/commit/b21a8419937a4f867e3e67578ee05b475f918392f9f6985163371da718ee265c) |
<!-- AUTO:LOG:END -->

## Cách tham gia

1. **Admin chạy `ADD_MEMBER`**: tab **Actions → ADD_MEMBER → Run workflow**, điền link GitHub, họ và tên, tổ chức. Nhánh `TenHo_ToChuc` (ví dụ `NguyenVo_QG`) được tạo tự động, có sẵn các thư mục Floorplan, CTS, STA, ... (rỗng) và README chào mừng.
2. Admin mời bạn làm collaborator (Settings → Collaborators), bạn chấp nhận lời mời qua email.
3. Clone repo và chuyển sang nhánh của bạn:

   ```bash
   git clone https://github.com/KNguyen260404/PhysicalDesignBasicToAdvanced
   cd PhysicalDesignBasicToAdvanced
   git checkout TenHo_ToChuc
   ```

4. Làm việc và push lên **nhánh của bạn**.
5. **Không push trực tiếp lên `main`**: phần bảng và nhật ký trong file này sẽ bị bot ghi đè.

> Nhật ký liệt kê các commit có trên nhánh thành viên mà chưa có trên `main`, theo ngày tạo commit.
