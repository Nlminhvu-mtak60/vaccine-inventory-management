# VaxStock – Phần mềm quản lý nhập, xuất vắc xin

Web ASP.NET Core 8 (C#) + giao diện HTML/JS, nối cơ sở dữ liệu `QLNhapXuatVacXin` trên SQL Server.
Dùng lại các thủ tục, hàm, trigger đã viết ở Chương 3 của báo cáo.

## 1. Cần cài

- **.NET 8 SDK**: tải tại dotnet.microsoft.com, kiểm tra bằng `dotnet --version`.
- **SQL Server** (đã có). Các tệp SQL nằm trong thư mục `Sql/`.

## 2. Các bước chạy

1. Mở SSMS:
   - **Cài mới:** chạy lần lượt `Sql/01_ddl.sql` → `02_data.sql` → `03_thanhvien1.sql` → `04_thanhvien2.sql` → `05_phanmem.sql` (đã có sẵn cột và loại phiếu mới). Có thể chạy thêm `06_nangcap.sql` để có phiếu hoàn trả, trả nhà cung cấp mẫu.
   - **CSDL đã cài từ bản cũ:** chỉ cần chạy `Sql/06_nangcap.sql` (không xóa dữ liệu, chạy lại nhiều lần được).
   File này tạo: bảng `TAIKHOAN`, `NHATKY_AI`, các view `v_...`, thủ tục `sp_HuyPhieuXuat`, người dùng chỉ đọc `app_ai`.
2. Mở **`appsettings.json`**, sửa `Server=` trong 2 chuỗi kết nối cho đúng máy bạn:
   - SQL Server bản thường: `Server=localhost`
   - SQL Server Express: `Server=localhost\\SQLEXPRESS` (trong JSON phải viết 2 dấu `\`)
   - Đang dùng đăng nhập Windows (`Trusted_Connection=True`), không cần mật khẩu SQL.
3. (Tùy chọn) Bật trợ lý AI: điền khóa API Anthropic vào `"Anthropic": { "ApiKey": "..." }`
   hoặc đặt biến môi trường `ANTHROPIC_API_KEY`. Không có khóa thì các trang khác vẫn chạy bình thường.
4. Mở terminal trong thư mục dự án:
   ```
   dotnet restore
   dotnet run
   ```
5. Mở trình duyệt: **http://localhost:5080**

## 3. Tài khoản mẫu (mật khẩu chung `123456`)

| Tên đăng nhập | Nhân viên | Vai trò | Ghi sổ / hủy phiếu |
|---|---|---|---|
| admin | NV01 Trần Thị Bình – Trưởng kho | Quản trị | Có |
| nv02 | NV02 Lê Văn Cường – Thủ kho | Nhân viên | Không |
| nv03 | NV03 Phạm Thu Hà – NV kho | Nhân viên | Không |
| nv04 | NV04 Hoàng Minh Đức – Kế toán trưởng | Quản lý | Có |
| nv05 | NV05 Vũ Thị Lan – Giám đốc | Quản lý | Có |

Quyền ghi sổ lấy từ cột `NHANVIEN.DuocXacNhan`. Đổi mật khẩu: bấm vào tên người dùng ở góc phải.

## 4. Cấu trúc (OOP, phân tầng)

Mỗi yêu cầu đi qua 4 tầng, tầng trên chỉ gọi tầng dưới qua **interface**:

```
Giao diện (index.html)
   │  HTTP + JSON
Controllers/   nhận yêu cầu, lấy người dùng từ cookie, trả JSON        (không chứa SQL, không chứa nghiệp vụ)
   │  IxxxService
Services/      quy tắc nghiệp vụ: kiểm tra, quyền, quy đổi đơn vị, giá  (không chứa SQL)
   │  IxxxRepository
Repositories/  câu SQL, gọi thủ tục/hàm Chương 3 qua Dapper              (không chứa quy tắc nghiệp vụ)
   │
SQL Server     bảng, view, thủ tục, trigger
Models/        các lớp đối tượng dùng chung cho mọi tầng
```

```
VaxStock/
├─ Program.cs                      đăng ký DI (interface → lớp cài đặt), cookie, bắt lỗi → { loi }
├─ Models/
│   ├─ DanhMuc.cs                  DoiTuongDanhMuc (abstract) → VacXin, NhaSanXuat, NhaCungCap, Kho, DonViNhan, NhanVien
│   │                              DonViQuyDoi → DonViQuyDoiChiTiet; KhoVacXin
│   ├─ ChungTu.cs                  ChungTu (abstract) → ChungTu<TDong> → PhieuNhap, PhieuXuat
│   │                              DongChungTu (abstract) → DongPhieuNhap, DongPhieuXuat
│   ├─ LoVacXin.cs, TonKho.cs, BaoQuan.cs, BaoCao.cs, TaiKhoan.cs, NhatKy.cs, YeuCau.cs
│   └─ LoiNghiepVu.cs              LoiNghiepVu (Exception) → LoiKhongDuQuyen
├─ Data/
│   ├─ KetNoiCsdl.cs               IKetNoiCsdl → KetNoiSqlServer
│   ├─ RepositoryBase.cs           lớp cơ sở: đọc danh sách, gọi thủ tục, giao dịch, sinh mã, ghi nhật ký
│   └─ ThongBaoLoiSql.cs
├─ Repositories/
│   ├─ IRepositories.cs            toàn bộ interface của tầng dữ liệu
│   ├─ ChungTuRepository.cs        ChungTuRepository<TPhieu,TDong> (abstract) → PhieuNhapRepository, PhieuXuatRepository
│   └─ DanhMuc…, LoVacXin…, TonKho…, TongQuan…, BaoQuan…, BaoCao…, NhatKy…, TaiKhoan…, TroLyAi…Repository.cs
├─ Services/
│   ├─ ChungTuService.cs           ChungTuService<TPhieu,TDong> (abstract) → PhieuNhapService, PhieuXuatService
│   ├─ TaiKhoanService.cs          IBamMatKhau → BamMatKhauPbkdf2; TaiKhoanService
│   ├─ DanhMucService.cs, LoVacXinService.cs, TonKhoService.cs, BaoQuanService.cs
│   └─ TroLyAi/                    IMoHinhNgonNgu → AnthropicMoHinh; IBoKiemTraSql → BoKiemTraSql; TroLyAiService
├─ Controllers/
│   ├─ ApiControllerBase.cs        lớp cơ sở: [ApiController], [Authorize], thuộc tính NguoiDung
│   ├─ ChungTuController.cs        ChungTuControllerBase<TPhieu,TDong> (abstract) → PhieuNhapController, PhieuXuatController
│   └─ AuthController.cs, DanhMucController.cs, LoVacXinController.cs, KhoController.cs
├─ wwwroot/index.html              giao diện (không đổi)
├─ Sql/01..04_*.sql                tạo CSDL, dữ liệu mẫu, câu lệnh khai thác (như trong báo cáo)
├─ Sql/05_phanmem.sql              tài khoản, view, quyền cho trợ lý AI
└─ Sql/06_nangcap.sql              kết quả kiểm nhập, hoàn trả, trả nhà cung cấp
```

## 5. Bốn tính chất OOP nằm ở đâu

| Tính chất | Ví dụ trong mã |
|---|---|
| **Đóng gói** | `PhieuXuat.KiemTraRieng()` tự kiểm tra: cấp phát phải có đơn vị nhận, xuất hủy phải có số quyết định. `DonViQuyDoi.QuyDoiRaCoSo()` tự báo lỗi khi lượng quy đổi không nguyên. `LoVacXin.DuocCapPhat()`, `TonKhoLo.XacDinhTinhTrang()`. Nơi khác không tự viết lại các quy tắc này. |
| **Kế thừa** | `PhieuNhap`, `PhieuXuat` kế thừa `ChungTu<TDong>`; 6 loại danh mục kế thừa `DoiTuongDanhMuc`; mọi repository kế thừa `RepositoryBase`; mọi controller kế thừa `ApiControllerBase`; `LoiKhongDuQuyen` kế thừa `LoiNghiepVu`. |
| **Đa hình** | `ChungTu.KiemTraHopLe()` gọi `KiemTraRieng()` và `dong.KiemTra()` – chạy phiên bản của phiếu nhập hay phiếu xuất tùy đối tượng thật. `DanhMucService.LayDanhMuc()` gộp 6 loại vào một danh sách `DoiTuongDanhMuc` rồi gọi `ChuyenThanhMuc()`. `PhieuXuatService` ghi đè `XuLyThemDong()` để gán giá bình quân. |
| **Trừu tượng** | Service chỉ biết `IChungTuRepository`, `ILoVacXinRepository`…; trợ lý AI chỉ biết `IMoHinhNgonNgu`, `IBoKiemTraSql`; tài khoản chỉ biết `IBamMatKhau`. Đổi CSDL, đổi nhà cung cấp AI hay thuật toán băm chỉ cần viết lớp mới và sửa một dòng đăng ký trong `Program.cs`. |

Mẫu **Template Method**: `ChungTuRepository.Luu()` viết quy trình lưu phiếu một lần (sinh mã → ghi phần đầu → xóa dòng cũ → ghi dòng → nhật ký);
lớp con chỉ khai báo tên bảng, câu SQL riêng (`ThemPhanDau`, `SuaPhanDau`, `ThemDong`).

## 6. Màn hình dùng đối tượng nào của CSDL

| Màn hình | Đối tượng CSDL |
|---|---|
| Phiếu nhập – Ghi sổ / Hủy | `sp_GhiSoPhieuNhap`, `sp_HuyPhieuNhap`, trigger `trg_CTPN_KiemTra` |
| Phiếu xuất – Ghi sổ / Hủy / Gợi ý lô | `sp_GhiSoPhieuXuat` (tính giá bình quân), `sp_HuyPhieuXuat`, `sp_DeXuatFEFO`, trigger `trg_CTPX_KiemTra`, `trg_CTPX_TongTien` |
| Lô vắc xin | `fn_MucCanhBaoHan`, `sp_KhoaMoLo`, `v_DonGiaLo` |
| Điều kiện bảo quản | trigger `trg_NKBQ_CanhBao` tự điền ngưỡng và ghi cảnh báo |
| Báo cáo | `sp_BaoCaoNhapXuatTon`, `sp_ThongKeCapPhat`, `fn_GiaTriTonKho` |
| Thẻ kho | `fn_TheKho` |
| Trợ lý AI | các view `v_...`, người dùng `app_ai`, bảng `NHATKY_AI` |

## 7. An toàn của trợ lý AI

- AI chỉ sinh **một câu SELECT**. Ứng dụng kiểm tra và chặn từ khóa ghi/sửa, dấu `;`, chú thích, `sp_`/`xp_`.
- Câu lệnh chạy trên kết nối riêng sau lệnh `EXECUTE AS USER = 'app_ai' WITH NO REVERT`.
  `app_ai` chỉ có quyền SELECT trên 8 view, nên dù câu lệnh sai cũng không đọc được bảng gốc hay sửa dữ liệu.
- Mọi câu hỏi được lưu trong `NHATKY_AI`. AI không bao giờ ghi sổ, hủy phiếu hay khóa lô.

## 8. Nghiệp vụ theo quy trình kho thực tế (06_nangcap.sql)

Căn cứ các quy trình Khoa Dược – TTYT Hoàng Mai; chỉ lấy phần nhập – xuất. Không quản lý kiểm kê (theo nhận xét của giảng viên).

| Nghiệp vụ | Quy trình | Trong phần mềm |
|---|---|---|
| Tồn đầu | — | Kiểm tra chứng từ giấy (hóa đơn, sổ kho cũ) rồi lập phiếu nhập `KHOI_TAO`; ghi số biên bản ở "Số chứng từ giao", nguồn gốc từng lô ở ghi chú. |
| Kết quả kiểm nhập | QT.KD.15, QT.KD.01 | Mỗi dòng phiếu nhập: Đạt / Nghi ngờ. Dòng nghi ngờ: lô tự vào biệt trữ khi ghi sổ. |
| Biệt trữ | QT.KD.01 | Trạng thái lô `KHOA`, hiển thị là "Biệt trữ"; lô biệt trữ không được cấp phát. |
| Hoàn trả từ phòng tiêm | QT.KD.02 | Phiếu nhập loại `HOAN_TRA`, giá lấy theo giá đã cấp phát, không trả quá lượng đã cấp. |
| Trả nhà cung cấp | QT.KD.01 | Phiếu xuất loại `TRA_NCC`. |
| Hủy hàng | QT.KD.04 | Phiếu xuất `HUY_HANG` bắt buộc số quyết định (đã có từ trước). |
| Sổ quản lý theo lô | QT.KD.06 | Thẻ kho hiện số lô, hạn dùng. |

## 9. Lỗi thường gặp

| Hiện tượng | Cách xử lý |
|---|---|
| `A network-related or instance-specific error` | Sai tên máy chủ trong `Server=`; kiểm tra tên instance trong SSMS (ví dụ `localhost\SQLEXPRESS`) |
| `Invalid object name 'TAIKHOAN'` hoặc `v_TonKhoLo` | Chưa chạy `05_phanmem.sql` |
| `Invalid column name 'KetQuaKiemNhap'` hoặc `'MaDVN'` | CSDL cài từ bản cũ: chạy `06_nangcap.sql` |
| `Could not find stored procedure 'dbo.sp_GhiSoPhieuNhap'` | Chưa chạy `03_thanhvien1.sql` / `04_thanhvien2.sql` |
| Trợ lý AI báo chưa cấu hình khóa API | Điền `Anthropic:ApiKey` hoặc biến môi trường `ANTHROPIC_API_KEY` |
| `dotnet build` báo lỗi | Gửi nguyên dòng lỗi (tên file, số dòng) để sửa |
| `Cannot execute as the database principal` | Tài khoản Windows đang dùng phải là chủ sở hữu CSDL (db_owner) hoặc sysadmin |
