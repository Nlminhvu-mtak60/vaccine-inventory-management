/* ==========================================================
   DỮ LIỆU MẪU (dữ liệu giả lập phục vụ khai thác)
   ========================================================== */

USE QLNhapXuatVacXin;

GO

INSERT INTO NHASANXUAT (MaNSX, TenNSX, QuocGia, DiaChi, DienThoai, Email) VALUES
    ('NSX01', N'Sanofi Pasteur', N'Pháp', N'14 Espace Henry Vallée, Lyon', '+33 437370100', 'contact@sanofi.com'),
    ('NSX02', N'Merck Sharp & Dohme (MSD)', N'Mỹ', N'Rahway, New Jersey', '+1 9087404000', NULL),
    ('NSX03', N'GlaxoSmithKline Biologicals', N'Bỉ', N'Rixensart', '+32 26568111', NULL),
    ('NSX04', N'Pfizer', N'Mỹ', N'New York', '+1 2127332323', NULL),
    ('NSX05', N'VABIOTECH', N'Việt Nam', N'135 Lò Đúc, Hai Bà Trưng, Hà Nội', '02439717712', 'vabiotech@vabiotech.com.vn'),
    ('NSX06', N'Abbott Biologicals', N'Hà Lan', N'Olst', NULL, NULL),
    ('NSX07', N'IVAC', N'Việt Nam', N'9 Pasteur, Nha Trang, Khánh Hòa', '02583822408', NULL);

INSERT INTO NHACUNGCAP (MaNCC, TenNCC, MaSoThue, DiaChi, DienThoai, Email, NguoiLienHe) VALUES
    ('NCC01', N'Công ty TNHH Dược phẩm An Phát', '0101234567', N'25 Nguyễn Trãi, Thanh Xuân, Hà Nội', '02438581111', 'kinhdoanh@anphat.vn', N'Nguyễn Văn Phát'),
    ('NCC02', N'Công ty CP Thiết bị Y tế Minh Long', '0302345678', N'112 Lý Thường Kiệt, Quận 10, TP. Hồ Chí Minh', '02838652222', 'sales@minhlong.vn', N'Trần Minh Long'),
    ('NCC03', N'Công ty Dược Hưng Thịnh', '0103456789', N'8 Phạm Hùng, Cầu Giấy, Hà Nội', '02437683333', NULL, N'Lê Thị Thịnh'),
    ('NCC04', N'Công ty Vắc xin Sao Mai', NULL, N'41 Trần Phú, Hải Châu, Đà Nẵng', '02363824444', NULL, N'Phan Văn Mai');

INSERT INTO NHANVIEN (MaNV, HoTen, ChucVu, DienThoai, Email, DuocXacNhan, TrangThaiHoatDong) VALUES
    ('NV01', N'Trần Thị Bình', N'Trưởng kho', '0912000001', 'binh.tt@vacxin.vn', 1, 1),
    ('NV02', N'Lê Văn Cường', N'Thủ kho', '0912000002', 'cuong.lv@vacxin.vn', 0, 1),
    ('NV03', N'Phạm Thu Hà', N'Nhân viên kho', '0912000003', 'ha.pt@vacxin.vn', 0, 1),
    ('NV04', N'Hoàng Minh Đức', N'Kế toán trưởng', '0912000004', 'duc.hm@vacxin.vn', 1, 1),
    ('NV05', N'Vũ Thị Lan', N'Giám đốc', '0912000005', 'lan.vt@vacxin.vn', 1, 1),
    ('NV06', N'Đỗ Quang Huy', N'Nhân viên kho', '0912000006', NULL, 0, 0);

INSERT INTO VACXIN (MaVX, TenVX, SoDangKy, MaVach, PhongBenh, DangBaoChe, QuyCach, DonViCoSo, SoLieuDanhDinh, NhietDoBaoQuanMin, NhietDoBaoQuanMax, MaNSX) VALUES
    ('VX01', N'Hexaxim', 'QLVX-1028-17', '3664798032147', N'Bạch hầu, ho gà, uốn ván, bại liệt, Hib, viêm gan B', N'Hỗn dịch tiêm', N'Hộp 10 bơm tiêm 0,5 ml', N'Bơm tiêm', 1, 2, 8, 'NSX01'),
    ('VX02', N'Vaxigrip', 'QLVX-1113-18', '3664798035544', N'Cúm mùa (vắc xin 3 chủng)', N'Hỗn dịch tiêm', N'Hộp 10 bơm tiêm 0,5 ml', N'Bơm tiêm', 1, 2, 8, 'NSX01'),
    ('VX03', N'Gardasil 9', 'QLVX-1179-19', '0006409480123', N'HPV', N'Hỗn dịch tiêm', N'Hộp 1 bơm tiêm 0,5 ml', N'Bơm tiêm', 1, 2, 8, 'NSX02'),
    ('VX04', N'Rotateq', 'QLVX-0957-16', '0006404721017', N'Tiêu chảy do Rotavirus', N'Dung dịch uống', N'Hộp 10 tuýp 2 ml', N'Tuýp', 1, 2, 8, 'NSX02'),
    ('VX05', N'Boostrix', 'QLVX-1045-17', NULL, N'Bạch hầu, ho gà, uốn ván', N'Hỗn dịch tiêm', N'Hộp 1 bơm tiêm 0,5 ml', N'Bơm tiêm', 1, 2, 8, 'NSX03'),
    ('VX06', N'Prevenar 13', 'QLVX-0874-15', '5415062330912', N'Phế cầu khuẩn', N'Hỗn dịch tiêm', N'Hộp 10 bơm tiêm 0,5 ml', N'Bơm tiêm', 1, 2, 8, 'NSX04'),
    ('VX07', N'Gene-HBvax', 'QLVX-H03-1121-17', NULL, N'Viêm gan B', N'Hỗn dịch tiêm', N'Hộp 20 lọ 1 ml', N'Lọ', 1, 2, 8, 'NSX05'),
    ('VX08', N'Influvac Tetra', 'QLVX-1210-19', '8710537041124', N'Cúm mùa (vắc xin tứ giá)', N'Hỗn dịch tiêm', N'Hộp 10 bơm tiêm 0,5 ml', N'Bơm tiêm', 1, 2, 8, 'NSX06');

INSERT INTO DONVIQUYDOI (MaVX, MaDonVi, TenDonVi, HeSoQuyDoi, TrangThaiHoatDong) VALUES
    ('VX01', 'BT', N'Bơm tiêm', 1, 1),
    ('VX02', 'BT', N'Bơm tiêm', 1, 1),
    ('VX03', 'BT', N'Bơm tiêm', 1, 1),
    ('VX04', 'TUYP', N'Tuýp', 1, 1),
    ('VX05', 'BT', N'Bơm tiêm', 1, 1),
    ('VX06', 'BT', N'Bơm tiêm', 1, 1),
    ('VX07', 'LO', N'Lọ', 1, 1),
    ('VX08', 'BT', N'Bơm tiêm', 1, 1),
    ('VX01', 'HOP', N'Hộp 10 bơm tiêm', 10, 1),
    ('VX02', 'HOP', N'Hộp 10 bơm tiêm', 10, 1),
    ('VX04', 'HOP', N'Hộp 10 tuýp', 10, 1),
    ('VX06', 'HOP', N'Hộp 10 bơm tiêm', 10, 1),
    ('VX07', 'HOP', N'Hộp 20 lọ', 20, 1),
    ('VX08', 'HOP', N'Hộp 10 bơm tiêm', 10, 1);

INSERT INTO KHO (MaKho, TenKho, ViTri, LoaiKho, NhietDoMin, NhietDoMax, DoAmMax, MoTaDieuKienBaoQuan, TrangThaiKho) VALUES
    ('K01', N'Kho lạnh trung tâm', N'Tầng 1 – nhà A', 'KHO_LANH', 2, 8, 75, N'Tủ lạnh chuyên dụng 2–8°C, có nhiệt kế tự ghi', 'HOAT_DONG'),
    ('K02', N'Tủ lạnh phòng tiêm', N'Tầng 2 – nhà A', 'KHO_LANH', 2, 8, 75, N'Tủ lạnh 2–8°C đặt tại khu tiêm', 'HOAT_DONG'),
    ('K03', N'Kho mát dự phòng', N'Tầng 1 – nhà B', 'KHO_MAT', 8, 15, 70, N'Phòng mát dùng cho vật tư cần bảo quản 8–15°C', 'HOAT_DONG'),
    ('K04', N'Kho vật tư thường', N'Tầng 1 – nhà B', 'KHO_THUONG', 15, 25, 75, N'Kho vật tư tiêu hao', 'NGUNG_SU_DUNG');

INSERT INTO KHO_VACXIN (MaKho, MaVX, SoLuongTon, MucTonToiThieu, MucTonToiDa, NgayCapNhat) VALUES
    ('K01', 'VX01', 160, 50, 300, '2026-11-10 09:30:00'),
    ('K01', 'VX02', 145, 60, 300, '2026-11-05 07:30:00'),
    ('K01', 'VX03', 55, 30, 200, '2026-11-10 09:30:00'),
    ('K01', 'VX04', 35, 40, 150, '2026-10-10 07:30:00'),
    ('K01', 'VX05', 52, 20, 150, '2026-10-26 08:30:00'),
    ('K01', 'VX06', 28, 20, 150, '2026-11-05 07:30:00'),
    ('K01', 'VX07', 30, 20, 200, '2026-09-20 07:30:00'),
    ('K01', 'VX08', 50, 30, 200, '2026-10-25 07:30:00'),
    ('K02', 'VX01', 14, 20, 60, '2026-11-20 08:00:00'),
    ('K02', 'VX02', 18, 20, 60, '2026-11-20 08:00:00'),
    ('K02', 'VX03', 12, 10, 40, '2026-11-20 08:00:00'),
    ('K02', 'VX06', 10, 5, 30, '2026-11-12 15:00:00'),
    ('K02', 'VX07', 15, 10, 40, '2026-11-20 08:00:00');

INSERT INTO DONVINHAN (MaDVN, TenDVN, LoaiDonVi, DiaChi, NguoiLienHe, DienThoai, TrangThaiHoatDong) VALUES
    ('DVN01', N'Phòng tiêm số 1', N'Phòng tiêm', N'Tầng 2 – nhà A', N'Nguyễn Thị Mai', '0913100001', 1),
    ('DVN02', N'Phòng tiêm số 2', N'Phòng tiêm', N'Tầng 2 – nhà A', N'Bùi Văn Nam', '0913100002', 1),
    ('DVN03', N'Phòng tiêm trẻ em', N'Phòng tiêm', N'Tầng 3 – nhà A', N'Đặng Thu Trang', '0913100003', 1),
    ('DVN04', N'Điểm tiêm lưu động', N'Điểm tiêm ngoài cơ sở', N'Theo kế hoạch', N'Ngô Văn Khoa', '0913100004', 1);

INSERT INTO LOVACXIN (MaLo, MaVX, SoLo, NgaySanXuat, HanSuDung, TrangThaiSuDung, LyDoTrangThai, ThoiDiemCapNhatTrangThai, MaNVCapNhat) VALUES
    ('LO01', 'VX01', 'X3A121', '2025-02-10', '2027-08-31', 'CHO_PHEP', NULL, '2026-09-15 09:00:00', 'NV02'),
    ('LO02', 'VX01', 'X3B204', '2025-06-01', '2027-01-31', 'CHO_PHEP', NULL, '2026-09-01 08:00:00', 'NV02'),
    ('LO03', 'VX02', 'V26F01', '2026-05-15', '2027-06-30', 'CHO_PHEP', NULL, '2026-09-15 09:00:00', 'NV02'),
    ('LO04', 'VX03', 'Y013544', '2025-03-01', '2028-02-28', 'CHO_PHEP', NULL, '2026-10-05 10:00:00', 'NV03'),
    ('LO05', 'VX03', 'Y009871', '2024-01-20', '2026-10-15', 'CHO_PHEP', NULL, '2026-09-01 08:00:00', 'NV02'),
    ('LO06', 'VX04', 'R020311', '2025-10-01', '2027-09-30', 'CHO_PHEP', NULL, '2026-09-15 09:00:00', 'NV02'),
    ('LO07', 'VX05', 'AC37B501', '2025-04-01', '2027-03-31', 'CHO_PHEP', NULL, '2026-10-20 14:00:00', 'NV03'),
    ('LO08', 'VX06', 'LL4492', '2025-08-01', '2028-07-31', 'CHO_PHEP', NULL, '2026-10-05 10:00:00', 'NV03'),
    ('LO09', 'VX07', 'HB2607', '2026-01-10', '2029-01-09', 'CHO_PHEP', NULL, '2026-09-01 08:00:00', 'NV02'),
    ('LO10', 'VX08', 'K19A', '2026-06-01', '2027-06-30', 'CHO_PHEP', NULL, '2026-10-20 14:00:00', 'NV03'),
    ('LO11', 'VX02', 'V25E09', '2025-05-20', '2026-12-31', 'CHO_PHEP', NULL, '2026-09-01 08:00:00', 'NV02'),
    ('LO12', 'VX05', 'AC37B488', '2024-09-01', '2027-01-15', 'KHOA', N'Nghi ngờ đứt chuỗi lạnh khi vận chuyển', '2026-09-20 16:30:00', 'NV01'),
    ('LO13', 'VX06', 'LL4610', '2026-03-01', '2029-02-28', 'CHO_PHEP', NULL, '2026-11-25 09:00:00', 'NV03');

INSERT INTO PHIEUNHAP (MaPN, LoaiNhap, MaNCC, NgayLap, NgayTiepNhan, SoChungTuGiao, NguoiGiao, LyDoNhap, TrangThai, ThoiDiemGhiSo, MaNVLap, MaNVXacNhan, MaNVThuKho, MaNVKeToan, MaNVLanhDao, LyDoHuy, ThoiDiemHuy, GhiChu, TongTien) VALUES
    ('PN001', 'KHOI_TAO', NULL, '2026-09-01', '2026-09-01', 'BB-TD-01', NULL, N'Tồn đầu khi đưa hệ thống vào sử dụng: đã kiểm tra hóa đơn và sổ kho giấy (biên bản BB-TD-01)', 'DA_GHI_SO', '2026-09-01 08:00:00', 'NV02', 'NV01', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 91860000.00),
    ('PN002', 'NHAP_NGOAI', 'NCC01', '2026-09-15', '2026-09-15', 'HĐ-AP-0915', N'Nguyễn Văn Phát', N'Nhập hàng theo đơn đặt tháng 9', 'DA_GHI_SO', '2026-09-15 09:00:00', 'NV02', 'NV01', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 145000000.00),
    ('PN003', 'NHAP_NGOAI', 'NCC02', '2026-10-05', '2026-10-05', 'ML-2026-1005', N'Trần Minh Long', N'Nhập hàng theo đơn đặt tháng 10', 'DA_GHI_SO', '2026-10-05 10:00:00', 'NV03', 'NV01', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 242000000.00),
    ('PN004', 'NHAP_NGOAI', 'NCC01', '2026-10-20', '2026-10-20', 'HĐ-AP-1020', N'Nguyễn Văn Phát', N'Bổ sung vắc xin cúm mùa', 'DA_GHI_SO', '2026-10-20 14:00:00', 'NV03', 'NV01', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 68600000.00),
    ('PN005', 'NHAP_NGOAI', 'NCC03', '2026-11-10', '2026-11-10', 'HT-1110', N'Lê Thị Thịnh', N'Nhập hàng theo đơn đặt tháng 11', 'DA_GHI_SO', '2026-11-10 09:30:00', 'NV02', 'NV04', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 106950000.00),
    ('PN006', 'NHAP_NGOAI', 'NCC01', '2026-11-12', '2026-11-12', 'HĐ-AP-1112', N'Nguyễn Văn Phát', N'Nhập thẳng vào tủ phòng tiêm', 'DA_GHI_SO', '2026-11-12 15:00:00', 'NV03', 'NV01', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 37600000.00),
    ('PN007', 'NHAP_NGOAI', 'NCC02', '2026-11-28', '2026-11-28', 'ML-2026-1128', N'Trần Minh Long', N'Nhập bổ sung Rotateq và Prevenar 13', 'NHAP', NULL, 'NV03', NULL, NULL, NULL, NULL, NULL, NULL, N'Chờ kiểm tra số lượng thực nhận', 38300000.00),
    ('PN008', 'NHAP_NGOAI', 'NCC03', '2026-10-25', '2026-10-25', 'HT-1025', N'Lê Thị Thịnh', N'Nhập Boostrix', 'HUY', '2026-10-25 10:00:00', 'NV02', 'NV01', 'NV02', 'NV04', 'NV05', N'Nhập trùng chứng từ giao hàng HĐ-AP-1020', '2026-10-26 08:30:00', NULL, 6400000.00);

INSERT INTO CHITIETPHIEUNHAP (MaPN, SoDong, MaLo, MaVX, MaDonVi, MaKho, SoLuongNhap, HeSoQuyDoi, SoLuongCoSo, DonGiaNhap, GhiChu) VALUES
    ('PN001', 1, 'LO02', 'VX01', 'BT', 'K01', 40, 1, 40, 880000, N'Nguồn gốc: Công ty TNHH Dược phẩm An Phát, HĐ AP-0805'),
    ('PN001', 2, 'LO05', 'VX03', 'BT', 'K01', 15, 1, 15, 2450000, N'Nguồn gốc: Công ty CP Thiết bị Y tế Minh Long, HĐ ML-0610'),
    ('PN001', 3, 'LO11', 'VX02', 'BT', 'K01', 30, 1, 30, 285000, N'Nguồn gốc: Công ty TNHH Dược phẩm An Phát, HĐ AP-0805'),
    ('PN001', 4, 'LO12', 'VX05', 'BT', 'K01', 12, 1, 12, 630000, N'Nguồn gốc: Công ty Dược Hưng Thịnh, HĐ HT-0812'),
    ('PN001', 5, 'LO09', 'VX07', 'HOP', 'K01', 2, 20, 40, 1900000, N'Nguồn gốc: Công ty Vắc xin Sao Mai, HĐ SM-0720'),
    ('PN002', 1, 'LO01', 'VX01', 'HOP', 'K01', 10, 10, 100, 8800000, NULL),
    ('PN002', 2, 'LO03', 'VX02', 'HOP', 'K01', 10, 10, 100, 2900000, NULL),
    ('PN002', 3, 'LO06', 'VX04', 'HOP', 'K01', 5, 10, 50, 5600000, NULL),
    ('PN003', 1, 'LO04', 'VX03', 'BT', 'K01', 60, 1, 60, 2500000, NULL),
    ('PN003', 2, 'LO04', 'VX03', 'BT', 'K02', 20, 1, 20, 2500000, N'Nhập thẳng vào tủ phòng tiêm'),
    ('PN003', 3, 'LO08', 'VX06', 'HOP', 'K01', 4, 10, 40, 10500000, NULL),
    ('PN004', 1, 'LO07', 'VX05', 'BT', 'K01', 50, 1, 50, 640000, NULL),
    ('PN004', 2, 'LO10', 'VX08', 'HOP', 'K01', 8, 10, 80, 2700000, NULL),
    ('PN004', 3, 'LO03', 'VX02', 'HOP', 'K01', 5, 10, 50, 3000000, N'Giá tăng so với lần nhập 15/09'),
    ('PN005', 1, 'LO01', 'VX01', 'HOP', 'K01', 6, 10, 60, 9000000, NULL),
    ('PN005', 2, 'LO09', 'VX07', 'HOP', 'K02', 1, 20, 20, 1950000, NULL),
    ('PN005', 3, 'LO04', 'VX03', 'BT', 'K01', 20, 1, 20, 2550000, NULL),
    ('PN006', 1, 'LO01', 'VX01', 'HOP', 'K02', 2, 10, 20, 9000000, NULL),
    ('PN006', 2, 'LO03', 'VX02', 'HOP', 'K02', 3, 10, 30, 3000000, NULL),
    ('PN006', 3, 'LO08', 'VX06', 'HOP', 'K02', 1, 10, 10, 10600000, NULL),
    ('PN007', 1, 'LO06', 'VX04', 'HOP', 'K01', 3, 10, 30, 5700000, NULL),
    ('PN007', 2, 'LO13', 'VX06', 'HOP', 'K01', 2, 10, 20, 10600000, NULL),
    ('PN008', 1, 'LO07', 'VX05', 'BT', 'K01', 10, 1, 10, 640000, NULL);

-- DonGiaXuat: giá bình quân gia quyền liên hoàn của lô tại thời điểm ghi sổ (phiếu nháp: giá tạm tính tại ngày lập)

INSERT INTO PHIEUXUAT (MaPX, LoaiXuat, MaDVN, NgayLap, NguoiNhan, LyDoXuat, SoQuyetDinhHuy, TrangThai, ThoiDiemGhiSo, MaNVLap, MaNVXacNhan, MaNVThuKho, MaNVKeToan, MaNVLanhDao, LyDoHuyPhieu, ThoiDiemHuyPhieu, GhiChu, TongTien) VALUES
    ('PX001', 'CAP_PHAT', 'DVN01', '2026-09-20', N'Nguyễn Thị Mai', N'Cấp phát cho buổi tiêm tuần 3/9', NULL, 'DA_GHI_SO', '2026-09-20 07:30:00', 'NV02', 'NV01', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 17000000.00),
    ('PX002', 'CAP_PHAT', 'DVN03', '2026-10-10', N'Đặng Thu Trang', N'Cấp phát tiêm chủng trẻ em', NULL, 'DA_GHI_SO', '2026-10-10 07:30:00', 'NV03', 'NV01', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 26000000.00),
    ('PX003', 'CAP_PHAT', 'DVN02', '2026-10-25', N'Bùi Văn Nam', N'Cấp phát cho buổi tiêm cuối tuần', NULL, 'DA_GHI_SO', '2026-10-25 07:30:00', 'NV02', 'NV01', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 81275000.00),
    ('PX004', 'CAP_PHAT', 'DVN01', '2026-11-05', N'Nguyễn Thị Mai', N'Cấp phát đầu tháng 11', NULL, 'DA_GHI_SO', '2026-11-05 07:30:00', 'NV03', 'NV01', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 19933333.33),
    ('PX005', 'CAP_PHAT', 'DVN02', '2026-11-20', N'Bùi Văn Nam', N'Cấp phát từ tủ phòng tiêm', NULL, 'DA_GHI_SO', '2026-11-20 08:00:00', 'NV03', 'NV04', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 29454117.65),
    ('PX006', 'HUY_HANG', NULL, '2026-10-20', N'Công ty Môi trường Xanh', N'Hủy lô Gardasil 9 hết hạn 15/10/2026', 'QĐ-15/2026', 'DA_GHI_SO', '2026-10-20 16:00:00', 'NV02', 'NV05', 'NV02', 'NV04', 'NV05', NULL, NULL, NULL, 36750000.00),
    ('PX007', 'CAP_PHAT', 'DVN03', '2026-11-28', N'Đặng Thu Trang', N'Cấp phát cuối tháng 11', NULL, 'NHAP', NULL, 'NV03', NULL, NULL, NULL, NULL, NULL, NULL, N'Chờ xác nhận', 11588888.89),
    ('PX008', 'CAP_PHAT', 'DVN02', '2026-11-01', N'Bùi Văn Nam', N'Cấp phát Boostrix', NULL, 'HUY', NULL, 'NV02', NULL, NULL, NULL, NULL, N'Lập nhầm đơn vị nhận', '2026-11-01 10:00:00', NULL, 3200000.00);

INSERT INTO CHITIETPHIEUXUAT (MaPX, SoDong, MaLo, MaVX, MaDonVi, MaKho, SoLuongXuat, HeSoQuyDoi, SoLuongCoSo, DonGiaXuat, LyDoChonLo, GhiChu) VALUES
    ('PX001', 1, 'LO02', 'VX01', 'BT', 'K01', 15, 1, 15, 880000.0000, NULL, NULL),
    ('PX001', 2, 'LO11', 'VX02', 'BT', 'K01', 10, 1, 10, 285000.0000, NULL, NULL),
    ('PX001', 3, 'LO09', 'VX07', 'LO', 'K01', 10, 1, 10, 95000.0000, NULL, NULL),
    ('PX002', 1, 'LO02', 'VX01', 'BT', 'K01', 20, 1, 20, 880000.0000, NULL, NULL),
    ('PX002', 2, 'LO06', 'VX04', 'TUYP', 'K01', 15, 1, 15, 560000.0000, NULL, NULL),
    ('PX003', 1, 'LO04', 'VX03', 'BT', 'K01', 25, 1, 25, 2500000.0000, NULL, NULL),
    ('PX003', 2, 'LO07', 'VX05', 'BT', 'K01', 10, 1, 10, 640000.0000, NULL, NULL),
    ('PX003', 3, 'LO10', 'VX08', 'BT', 'K01', 30, 1, 30, 270000.0000, NULL, NULL),
    ('PX003', 4, 'LO11', 'VX02', 'BT', 'K01', 15, 1, 15, 285000.0000, NULL, NULL),
    ('PX004', 1, 'LO03', 'VX02', 'HOP', 'K01', 1, 10, 10, 2933333.3333, N'Giữ lô V25E09 cho điểm tiêm lưu động', NULL),
    ('PX004', 2, 'LO08', 'VX06', 'BT', 'K01', 12, 1, 12, 1050000.0000, NULL, NULL),
    ('PX004', 3, 'LO02', 'VX01', 'BT', 'K01', 5, 1, 5, 880000.0000, NULL, NULL),
    ('PX005', 1, 'LO04', 'VX03', 'BT', 'K02', 8, 1, 8, 2513333.3333, NULL, NULL),
    ('PX005', 2, 'LO01', 'VX01', 'BT', 'K02', 6, 1, 6, 888888.8889, NULL, NULL),
    ('PX005', 3, 'LO03', 'VX02', 'BT', 'K02', 12, 1, 12, 294509.8039, NULL, NULL),
    ('PX005', 4, 'LO09', 'VX07', 'LO', 'K02', 5, 1, 5, 96000.0000, NULL, NULL),
    ('PX006', 1, 'LO05', 'VX03', 'BT', 'K01', 15, 1, 15, 2450000.0000, NULL, NULL),
    ('PX007', 1, 'LO01', 'VX01', 'BT', 'K01', 10, 1, 10, 888888.8889, NULL, NULL),
    ('PX007', 2, 'LO10', 'VX08', 'BT', 'K01', 10, 1, 10, 270000.0000, NULL, NULL),
    ('PX008', 1, 'LO07', 'VX05', 'BT', 'K01', 5, 1, 5, 640000.0000, NULL, NULL);

INSERT INTO NHATKYBAOQUAN (MaNKBQ, MaKho, NgayDo, GioDo, BuoiDo, NhietDo, DoAm, NhietDoMinApDung, NhietDoMaxApDung, DoAmMaxApDung, MaNVGhi, BienPhapXuLy, ThoiDiemXuLy, MaNVXuLy, GhiChu) VALUES
    ('NK0001', 'K01', '2026-10-14', '08:00:00', 'SANG', 4.5, 57, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0002', 'K01', '2026-10-14', '15:00:00', 'CHIEU', 5.0, 56, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0003', 'K02', '2026-10-14', '08:00:00', 'SANG', 3.8, 63, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0004', 'K02', '2026-10-14', '15:00:00', 'CHIEU', 4.1, 56, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0005', 'K01', '2026-10-15', '08:00:00', 'SANG', 6.1, 58, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0006', 'K01', '2026-10-15', '15:00:00', 'CHIEU', 3.9, 68, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0007', 'K02', '2026-10-15', '08:00:00', 'SANG', 4.8, 58, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0008', 'K02', '2026-10-15', '15:00:00', 'CHIEU', 4.1, 68, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0009', 'K01', '2026-10-16', '08:00:00', 'SANG', 3.8, 64, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0010', 'K01', '2026-10-16', '15:00:00', 'CHIEU', 4.2, 62, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0011', 'K02', '2026-10-16', '08:00:00', 'SANG', 5.4, 64, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0012', 'K02', '2026-10-16', '15:00:00', 'CHIEU', 6.6, 67, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0013', 'K01', '2026-10-17', '08:00:00', 'SANG', 3.7, 58, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0014', 'K01', '2026-10-17', '15:00:00', 'CHIEU', 3.9, 59, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0015', 'K02', '2026-10-17', '08:00:00', 'SANG', 4.4, 57, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0016', 'K02', '2026-10-17', '15:00:00', 'CHIEU', 5.4, 64, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0017', 'K01', '2026-11-01', '08:00:00', 'SANG', 5.0, 58, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0018', 'K01', '2026-11-01', '15:00:00', 'CHIEU', 5.9, 61, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0019', 'K02', '2026-11-01', '08:00:00', 'SANG', 4.5, 57, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0020', 'K02', '2026-11-01', '15:00:00', 'CHIEU', 5.5, 56, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0021', 'K01', '2026-11-02', '08:00:00', 'SANG', 5.2, 68, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0022', 'K01', '2026-11-02', '15:00:00', 'CHIEU', 5.4, 65, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0023', 'K02', '2026-11-02', '08:00:00', 'SANG', 4.8, 66, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0024', 'K02', '2026-11-02', '15:00:00', 'CHIEU', 6.7, 64, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0025', 'K01', '2026-11-03', '08:00:00', 'SANG', 4.2, 62, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0026', 'K01', '2026-11-03', '15:00:00', 'CHIEU', 9.2, 57, 2, 8, 75, 'NV03', N'Kiểm tra gioăng cửa tủ, chuyển hàng sang tủ dự phòng 30 phút', '2026-11-03 15:40:00', 'NV01', NULL),
    ('NK0027', 'K01', '2026-11-03', '16:30:00', 'BO_SUNG', 6.1, 63, 2, 8, 75, 'NV03', NULL, NULL, NULL, N'Đo lại sau khi xử lý'),
    ('NK0028', 'K02', '2026-11-03', '08:00:00', 'SANG', 5.1, 65, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0029', 'K02', '2026-11-03', '15:00:00', 'CHIEU', 5.5, 69, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0030', 'K01', '2026-11-04', '08:00:00', 'SANG', 4.3, 58, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0031', 'K01', '2026-11-04', '15:00:00', 'CHIEU', 6.8, 71, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0032', 'K02', '2026-11-04', '08:00:00', 'SANG', 4.6, 59, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0033', 'K02', '2026-11-04', '15:00:00', 'CHIEU', 6.2, 70, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0034', 'K01', '2026-11-05', '08:00:00', 'SANG', 4.6, 57, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0035', 'K01', '2026-11-05', '15:00:00', 'CHIEU', 6.8, 72, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0036', 'K02', '2026-11-05', '08:00:00', 'SANG', 8.6, 65, 2, 8, 75, 'NV02', NULL, NULL, NULL, N'Cửa tủ mở lâu khi lấy hàng'),
    ('NK0037', 'K02', '2026-11-05', '15:00:00', 'CHIEU', 6.5, 65, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0038', 'K01', '2026-11-06', '08:00:00', 'SANG', 5.4, 69, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0039', 'K01', '2026-11-06', '15:00:00', 'CHIEU', 5.7, 57, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0040', 'K02', '2026-11-06', '08:00:00', 'SANG', 5.8, 70, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0041', 'K02', '2026-11-06', '15:00:00', 'CHIEU', 6.7, 57, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0042', 'K01', '2026-11-07', '08:00:00', 'SANG', 3.7, 69, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0043', 'K01', '2026-11-07', '15:00:00', 'CHIEU', 6.0, 64, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0044', 'K02', '2026-11-07', '08:00:00', 'SANG', 5.4, 66, 2, 8, 75, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0045', 'K02', '2026-11-07', '15:00:00', 'CHIEU', 6.6, 55, 2, 8, 75, 'NV03', NULL, NULL, NULL, NULL),
    ('NK0046', 'K03', '2026-11-04', '08:00:00', 'SANG', 13.5, 66, 8, 15, 70, 'NV02', NULL, NULL, NULL, NULL),
    ('NK0047', 'K03', '2026-11-04', '15:00:00', 'CHIEU', 16.2, 74, 8, 15, 70, 'NV02', N'Bật thêm máy lạnh phòng mát', '2026-11-04 15:30:00', 'NV01', NULL);

INSERT INTO NHATKYTHAOTAC (MaNV, ThoiDiem, HanhDong, LoaiDoiTuong, MaDoiTuong, KhoaChiTiet, NoiDungTruoc, NoiDungSau, LyDo, DiaChiTruyCap) VALUES
    ('NV01', '2026-09-01 08:00:00', 'GHI_SO', 'PHIEUNHAP', 'PN001', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV01', '2026-09-15 09:00:00', 'GHI_SO', 'PHIEUNHAP', 'PN002', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV01', '2026-09-20 07:30:00', 'GHI_SO', 'PHIEUXUAT', 'PX001', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV01', '2026-09-20 16:30:00', 'KHOA_LO', 'LOVACXIN', 'LO12', NULL, N'{"TrangThaiSuDung":"CHO_PHEP"}', N'{"TrangThaiSuDung":"KHOA"}', N'Nghi ngờ đứt chuỗi lạnh khi vận chuyển', '192.168.1.21'),
    ('NV01', '2026-10-05 10:00:00', 'GHI_SO', 'PHIEUNHAP', 'PN003', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV01', '2026-10-10 07:30:00', 'GHI_SO', 'PHIEUXUAT', 'PX002', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV01', '2026-10-20 14:00:00', 'GHI_SO', 'PHIEUNHAP', 'PN004', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV05', '2026-10-20 16:00:00', 'GHI_SO', 'PHIEUXUAT', 'PX006', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV01', '2026-10-25 07:30:00', 'GHI_SO', 'PHIEUXUAT', 'PX003', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV02', '2026-10-25 09:15:00', 'SUA', 'CHITIETPHIEUNHAP', 'PN008', 'PN008-1', N'{"SoLuongNhap":12}', N'{"SoLuongNhap":10}', N'Sửa số lượng theo thực nhận', '192.168.1.23'),
    ('NV01', '2026-10-25 10:00:00', 'GHI_SO', 'PHIEUNHAP', 'PN008', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV01', '2026-10-26 08:30:00', 'HUY', 'PHIEUNHAP', 'PN008', NULL, N'{"TrangThai":"DA_GHI_SO"}', N'{"TrangThai":"HUY"}', N'Nhập trùng chứng từ giao hàng HĐ-AP-1020', '192.168.1.21'),
    ('NV01', '2026-11-01 10:00:00', 'HUY', 'PHIEUXUAT', 'PX008', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"HUY"}', N'Lập nhầm đơn vị nhận', '192.168.1.22'),
    ('NV01', '2026-11-05 07:30:00', 'GHI_SO', 'PHIEUXUAT', 'PX004', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV04', '2026-11-10 09:30:00', 'GHI_SO', 'PHIEUNHAP', 'PN005', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV01', '2026-11-12 15:00:00', 'GHI_SO', 'PHIEUNHAP', 'PN006', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21'),
    ('NV04', '2026-11-20 08:00:00', 'GHI_SO', 'PHIEUXUAT', 'PX005', NULL, N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}', NULL, '192.168.1.21');

INSERT INTO THEKHO (MaKho, MaVX, ThoiDiem, LoaiChungTu, MaChungTu, SoDong, BienDong, TonSau) VALUES
    ('K01', 'VX01', '2026-09-01 08:00:00', 'PN', 'PN001', 1, 40, 40),
    ('K01', 'VX03', '2026-09-01 08:00:00', 'PN', 'PN001', 2, 15, 15),
    ('K01', 'VX02', '2026-09-01 08:00:00', 'PN', 'PN001', 3, 30, 30),
    ('K01', 'VX05', '2026-09-01 08:00:00', 'PN', 'PN001', 4, 12, 12),
    ('K01', 'VX07', '2026-09-01 08:00:00', 'PN', 'PN001', 5, 40, 40),
    ('K01', 'VX01', '2026-09-15 09:00:00', 'PN', 'PN002', 1, 100, 140),
    ('K01', 'VX02', '2026-09-15 09:00:00', 'PN', 'PN002', 2, 100, 130),
    ('K01', 'VX04', '2026-09-15 09:00:00', 'PN', 'PN002', 3, 50, 50),
    ('K01', 'VX01', '2026-09-20 07:30:00', 'PX', 'PX001', 1, -15, 125),
    ('K01', 'VX02', '2026-09-20 07:30:00', 'PX', 'PX001', 2, -10, 120),
    ('K01', 'VX07', '2026-09-20 07:30:00', 'PX', 'PX001', 3, -10, 30),
    ('K01', 'VX03', '2026-10-05 10:00:00', 'PN', 'PN003', 1, 60, 75),
    ('K02', 'VX03', '2026-10-05 10:00:00', 'PN', 'PN003', 2, 20, 20),
    ('K01', 'VX06', '2026-10-05 10:00:00', 'PN', 'PN003', 3, 40, 40),
    ('K01', 'VX01', '2026-10-10 07:30:00', 'PX', 'PX002', 1, -20, 105),
    ('K01', 'VX04', '2026-10-10 07:30:00', 'PX', 'PX002', 2, -15, 35),
    ('K01', 'VX05', '2026-10-20 14:00:00', 'PN', 'PN004', 1, 50, 62),
    ('K01', 'VX08', '2026-10-20 14:00:00', 'PN', 'PN004', 2, 80, 80),
    ('K01', 'VX02', '2026-10-20 14:00:00', 'PN', 'PN004', 3, 50, 170),
    ('K01', 'VX03', '2026-10-20 16:00:00', 'PX', 'PX006', 1, -15, 60),
    ('K01', 'VX03', '2026-10-25 07:30:00', 'PX', 'PX003', 1, -25, 35),
    ('K01', 'VX05', '2026-10-25 07:30:00', 'PX', 'PX003', 2, -10, 52),
    ('K01', 'VX08', '2026-10-25 07:30:00', 'PX', 'PX003', 3, -30, 50),
    ('K01', 'VX02', '2026-10-25 07:30:00', 'PX', 'PX003', 4, -15, 155),
    ('K01', 'VX05', '2026-10-25 10:00:00', 'PN', 'PN008', 1, 10, 62),
    ('K01', 'VX05', '2026-10-26 08:30:00', 'PN', 'PN008', 1, -10, 52),
    ('K01', 'VX02', '2026-11-05 07:30:00', 'PX', 'PX004', 1, -10, 145),
    ('K01', 'VX06', '2026-11-05 07:30:00', 'PX', 'PX004', 2, -12, 28),
    ('K01', 'VX01', '2026-11-05 07:30:00', 'PX', 'PX004', 3, -5, 100),
    ('K01', 'VX01', '2026-11-10 09:30:00', 'PN', 'PN005', 1, 60, 160),
    ('K02', 'VX07', '2026-11-10 09:30:00', 'PN', 'PN005', 2, 20, 20),
    ('K01', 'VX03', '2026-11-10 09:30:00', 'PN', 'PN005', 3, 20, 55),
    ('K02', 'VX01', '2026-11-12 15:00:00', 'PN', 'PN006', 1, 20, 20),
    ('K02', 'VX02', '2026-11-12 15:00:00', 'PN', 'PN006', 2, 30, 30),
    ('K02', 'VX06', '2026-11-12 15:00:00', 'PN', 'PN006', 3, 10, 10),
    ('K02', 'VX03', '2026-11-20 08:00:00', 'PX', 'PX005', 1, -8, 12),
    ('K02', 'VX01', '2026-11-20 08:00:00', 'PX', 'PX005', 2, -6, 14),
    ('K02', 'VX02', '2026-11-20 08:00:00', 'PX', 'PX005', 3, -12, 18),
    ('K02', 'VX07', '2026-11-20 08:00:00', 'PX', 'PX005', 4, -5, 15);

GO
