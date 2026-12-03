/* ==========================================================
   CHƯƠNG 3 – KHAI THÁC CƠ SỞ DỮ LIỆU
   Thành viên 1: [Họ và tên] – 40 yêu cầu
   Chạy sau 01_ddl.sql và 02_data.sql
   ========================================================== */
USE QLNhapXuatVacXin;
GO


-- ======================================================================
-- A) 20 YÊU CẦU SQL (DỮ LIỆU LẤY TỪ NHIỀU BẢNG)
-- ======================================================================

-- Yêu cầu 1. Liệt kê các vắc xin kèm tên và quốc gia của nhà sản xuất, sắp xếp theo nhà sản xuất.
SELECT v.MaVX, v.TenVX, v.PhongBenh, n.TenNSX, n.QuocGia
FROM VACXIN v
JOIN NHASANXUAT n ON v.MaNSX = n.MaNSX
ORDER BY n.TenNSX, v.TenVX;
GO

-- Yêu cầu 2. Liệt kê các lô vắc xin đang được phép sử dụng và còn hạn tại ngày 30/11/2026, kèm tên vắc xin, sắp xếp theo hạn dùng tăng dần (thứ tự FEFO).
SELECT l.MaLo, l.SoLo, v.TenVX, l.NgaySanXuat, l.HanSuDung
FROM LOVACXIN l
JOIN VACXIN v ON l.MaVX = v.MaVX
WHERE l.TrangThaiSuDung = 'CHO_PHEP' AND l.HanSuDung >= '2026-11-30'
ORDER BY l.HanSuDung, l.MaLo;
GO

-- Yêu cầu 3. Cho biết số lượng tồn của từng loại vắc xin tại từng kho (tên kho, tên vắc xin, số lượng tồn, đơn vị cơ sở).
SELECT k.TenKho, v.TenVX, kv.SoLuongTon, v.DonViCoSo
FROM KHO_VACXIN kv
JOIN KHO k    ON kv.MaKho = k.MaKho
JOIN VACXIN v ON kv.MaVX  = v.MaVX
ORDER BY k.MaKho, v.TenVX;
GO

-- Yêu cầu 4. Cảnh báo các loại vắc xin có số lượng tồn tại kho thấp hơn mức tồn tối thiểu và số lượng cần bổ sung.
SELECT k.TenKho, v.TenVX, kv.SoLuongTon, kv.MucTonToiThieu,
       kv.MucTonToiThieu - kv.SoLuongTon AS CanBoSung
FROM KHO_VACXIN kv
JOIN KHO k    ON kv.MaKho = k.MaKho
JOIN VACXIN v ON kv.MaVX  = v.MaVX
WHERE kv.SoLuongTon < kv.MucTonToiThieu
ORDER BY CanBoSung DESC;
GO

-- Yêu cầu 5. Liệt kê các phiếu nhập đã ghi sổ kèm tên nhà cung cấp (nếu có), họ tên người lập và tổng tiền.
SELECT pn.MaPN, pn.LoaiNhap, pn.NgayTiepNhan, ncc.TenNCC, nv.HoTen AS NguoiLap, pn.TongTien
FROM PHIEUNHAP pn
LEFT JOIN NHACUNGCAP ncc ON pn.MaNCC = ncc.MaNCC
JOIN NHANVIEN nv         ON pn.MaNVLap = nv.MaNV
WHERE pn.TrangThai = 'DA_GHI_SO'
ORDER BY pn.NgayTiepNhan;
GO

-- Yêu cầu 6. Xem chi tiết phiếu nhập PN003: tên vắc xin, số lô, đơn vị giao dịch, số lượng, đơn giá, thành tiền và kho nhận của từng dòng.
SELECT ct.SoDong, v.TenVX, l.SoLo, dv.TenDonVi, ct.SoLuongNhap, ct.DonGiaNhap, ct.ThanhTien, k.TenKho AS KhoNhan
FROM CHITIETPHIEUNHAP ct
JOIN LOVACXIN l     ON ct.MaLo = l.MaLo
JOIN VACXIN v       ON ct.MaVX = v.MaVX
JOIN DONVIQUYDOI dv ON ct.MaVX = dv.MaVX AND ct.MaDonVi = dv.MaDonVi
JOIN KHO k          ON ct.MaKho = k.MaKho
WHERE ct.MaPN = 'PN003'
ORDER BY ct.SoDong;
GO

-- Yêu cầu 7. Liệt kê các đơn vị quy đổi của từng vắc xin kèm đơn vị cơ sở và hệ số quy đổi.
SELECT v.TenVX, v.DonViCoSo, dv.MaDonVi, dv.TenDonVi, dv.HeSoQuyDoi
FROM DONVIQUYDOI dv
JOIN VACXIN v ON dv.MaVX = v.MaVX
ORDER BY v.TenVX, dv.HeSoQuyDoi;
GO

-- Yêu cầu 8. Liệt kê các phiếu cấp phát kèm tên đơn vị nhận, họ tên người xác nhận và trạng thái phiếu.
SELECT px.MaPX, px.NgayLap, dvn.TenDVN, nv.HoTen AS NguoiXacNhan, px.TrangThai, px.TongTien
FROM PHIEUXUAT px
JOIN DONVINHAN dvn    ON px.MaDVN = dvn.MaDVN
LEFT JOIN NHANVIEN nv ON px.MaNVXacNhan = nv.MaNV
WHERE px.LoaiXuat = 'CAP_PHAT'
ORDER BY px.NgayLap;
GO

-- Yêu cầu 9. Tính tổng số lượng (đơn vị cơ sở) đã nhập từ bên ngoài theo từng vắc xin, chỉ tính phiếu đã ghi sổ.
SELECT v.TenVX, v.DonViCoSo, SUM(ct.SoLuongCoSo) AS TongNhap
FROM CHITIETPHIEUNHAP ct
JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
JOIN VACXIN v     ON ct.MaVX = v.MaVX
WHERE pn.TrangThai = 'DA_GHI_SO' AND pn.LoaiNhap = 'NHAP_NGOAI'
GROUP BY v.TenVX, v.DonViCoSo
ORDER BY TongNhap DESC;
GO

-- Yêu cầu 10. Tính số phiếu nhập và tổng giá trị nhập (đã ghi sổ) theo từng nhà cung cấp.
SELECT ncc.MaNCC, ncc.TenNCC, COUNT(DISTINCT pn.MaPN) AS SoPhieu, SUM(ct.ThanhTien) AS TongGiaTri
FROM NHACUNGCAP ncc
JOIN PHIEUNHAP pn        ON pn.MaNCC = ncc.MaNCC
JOIN CHITIETPHIEUNHAP ct ON ct.MaPN  = pn.MaPN
WHERE pn.TrangThai = 'DA_GHI_SO'
GROUP BY ncc.MaNCC, ncc.TenNCC
ORDER BY TongGiaTri DESC;
GO

-- Yêu cầu 11. Thống kê số phiếu nhập mà mỗi nhân viên đã lập, kể cả nhân viên chưa lập phiếu nào.
SELECT nv.MaNV, nv.HoTen, nv.ChucVu, COUNT(pn.MaPN) AS SoPhieuNhapDaLap
FROM NHANVIEN nv
LEFT JOIN PHIEUNHAP pn ON pn.MaNVLap = nv.MaNV
GROUP BY nv.MaNV, nv.HoTen, nv.ChucVu
ORDER BY SoPhieuNhapDaLap DESC, nv.MaNV;
GO

-- Yêu cầu 12. Tìm các kho chưa được phân công quản lý loại vắc xin nào.
SELECT k.MaKho, k.TenKho, k.LoaiKho, k.TrangThaiKho
FROM KHO k
LEFT JOIN KHO_VACXIN kv ON k.MaKho = kv.MaKho
WHERE kv.MaKho IS NULL;
GO

-- Yêu cầu 13. Liệt kê các lần đo nhiệt độ vượt ngưỡng đã áp dụng, kèm tên kho, người ghi và biện pháp xử lý.
SELECT nk.NgayDo, nk.BuoiDo, k.TenKho, nk.NhietDo, nk.NhietDoMinApDung, nk.NhietDoMaxApDung,
       nv.HoTen AS NguoiGhi, nk.BienPhapXuLy
FROM NHATKYBAOQUAN nk
JOIN KHO k       ON nk.MaKho = k.MaKho
JOIN NHANVIEN nv ON nk.MaNVGhi = nv.MaNV
WHERE nk.NhietDo > nk.NhietDoMaxApDung OR nk.NhietDo < nk.NhietDoMinApDung
ORDER BY nk.NgayDo, nk.GioDo;
GO

-- Yêu cầu 14. Liệt kê các lô đang bị khóa kèm tên vắc xin, lý do khóa và họ tên người cập nhật trạng thái.
SELECT l.MaLo, l.SoLo, v.TenVX, l.LyDoTrangThai, l.ThoiDiemCapNhatTrangThai, nv.HoTen AS NguoiCapNhat
FROM LOVACXIN l
JOIN VACXIN v    ON l.MaVX = v.MaVX
JOIN NHANVIEN nv ON l.MaNVCapNhat = nv.MaNV
WHERE l.TrangThaiSuDung = 'KHOA';
GO

-- Yêu cầu 15. Tìm các lô vắc xin đã khai báo nhưng chưa từng được nhập kho bằng phiếu đã ghi sổ.
SELECT l.MaLo, l.SoLo, v.TenVX, l.HanSuDung
FROM LOVACXIN l
JOIN VACXIN v ON l.MaVX = v.MaVX
WHERE NOT EXISTS (SELECT 1
                  FROM CHITIETPHIEUNHAP ct
                  JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
                  WHERE ct.MaLo = l.MaLo AND pn.TrangThai = 'DA_GHI_SO');
GO

-- Yêu cầu 16. Tìm các nhà cung cấp chưa giao phiếu nhập nào được ghi sổ.
SELECT ncc.MaNCC, ncc.TenNCC, ncc.NguoiLienHe, ncc.DienThoai
FROM NHACUNGCAP ncc
WHERE ncc.MaNCC NOT IN (SELECT pn.MaNCC
                        FROM PHIEUNHAP pn
                        WHERE pn.TrangThai = 'DA_GHI_SO' AND pn.MaNCC IS NOT NULL);
GO

-- Yêu cầu 17. Xem thẻ kho của vắc xin Hexaxim tại kho K01: thời điểm, chứng từ, biến động và tồn sau biến động.
SELECT tk.ThoiDiem, tk.LoaiChungTu, tk.MaChungTu, tk.SoDong, tk.BienDong, tk.TonSau
FROM THEKHO tk
JOIN VACXIN v ON tk.MaVX = v.MaVX
JOIN KHO k    ON tk.MaKho = k.MaKho
WHERE v.TenVX = N'Hexaxim' AND k.MaKho = 'K01'
ORDER BY tk.ThoiDiem, tk.MaTK;
GO

-- Yêu cầu 18. Liệt kê các lô sẽ hết hạn trong 90 ngày tính từ 30/11/2026, kèm tên vắc xin và nhà sản xuất.
SELECT l.MaLo, l.SoLo, v.TenVX, n.TenNSX, l.HanSuDung, l.TrangThaiSuDung
FROM LOVACXIN l
JOIN VACXIN v     ON l.MaVX  = v.MaVX
JOIN NHASANXUAT n ON v.MaNSX = n.MaNSX
WHERE l.HanSuDung BETWEEN '2026-11-30' AND DATEADD(DAY, 90, '2026-11-30')
ORDER BY l.HanSuDung;
GO

-- Yêu cầu 19. Liệt kê các phiếu xuất hủy hàng: số quyết định, lô bị hủy, tên vắc xin, số lượng và giá trị hủy.
SELECT px.MaPX, px.SoQuyetDinhHuy, px.NguoiNhan, l.SoLo, v.TenVX, l.HanSuDung,
       ct.SoLuongCoSo AS SoLuongHuy, ct.ThanhTien AS GiaTriHuy
FROM PHIEUXUAT px
JOIN CHITIETPHIEUXUAT ct ON px.MaPX = ct.MaPX
JOIN LOVACXIN l          ON ct.MaLo = l.MaLo
JOIN VACXIN v            ON ct.MaVX = v.MaVX
WHERE px.LoaiXuat = 'HUY_HANG' AND px.TrangThai = 'DA_GHI_SO';
GO

-- Yêu cầu 20. Liệt kê các phiếu nhập đang ở trạng thái nháp kèm người lập, nhà cung cấp và số dòng chi tiết.
SELECT pn.MaPN, pn.NgayLap, nv.HoTen AS NguoiLap, ncc.TenNCC, COUNT(ct.SoDong) AS SoDong
FROM PHIEUNHAP pn
JOIN NHANVIEN nv              ON pn.MaNVLap = nv.MaNV
LEFT JOIN NHACUNGCAP ncc      ON pn.MaNCC = ncc.MaNCC
LEFT JOIN CHITIETPHIEUNHAP ct ON ct.MaPN = pn.MaPN
WHERE pn.TrangThai = 'NHAP'
GROUP BY pn.MaPN, pn.NgayLap, nv.HoTen, ncc.TenNCC;
GO

-- ======================================================================
-- B) 10 YÊU CẦU SQL PHỨC TẠP
-- ======================================================================

-- Yêu cầu 21. Tính tồn của từng lô tại từng kho từ chứng từ đã ghi sổ (nhập trừ xuất), chỉ hiển thị lô còn tồn, sắp theo kho và hạn dùng.
WITH Nhap AS (
    SELECT ct.MaKho, ct.MaLo, SUM(ct.SoLuongCoSo) AS SL
    FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
    WHERE pn.TrangThai = 'DA_GHI_SO'
    GROUP BY ct.MaKho, ct.MaLo
), Xuat AS (
    SELECT ct.MaKho, ct.MaLo, SUM(ct.SoLuongCoSo) AS SL
    FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
    WHERE px.TrangThai = 'DA_GHI_SO'
    GROUP BY ct.MaKho, ct.MaLo
)
SELECT n.MaKho, l.SoLo, v.TenVX, l.HanSuDung, l.TrangThaiSuDung,
       n.SL - ISNULL(x.SL, 0) AS TonLo
FROM Nhap n
LEFT JOIN Xuat x ON n.MaKho = x.MaKho AND n.MaLo = x.MaLo
JOIN LOVACXIN l  ON n.MaLo = l.MaLo
JOIN VACXIN v    ON l.MaVX = v.MaVX
WHERE n.SL - ISNULL(x.SL, 0) > 0
ORDER BY n.MaKho, l.HanSuDung;
GO

-- Yêu cầu 22. Tìm các cặp (đơn vị nhận, vắc xin) có tổng số lượng được cấp phát lớn hơn mức trung bình cấp phát của chính vắc xin đó cho các đơn vị.
WITH CapPhat AS (
    SELECT px.MaDVN, ct.MaVX, SUM(ct.SoLuongCoSo) AS TongCap
    FROM PHIEUXUAT px JOIN CHITIETPHIEUXUAT ct ON px.MaPX = ct.MaPX
    WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
    GROUP BY px.MaDVN, ct.MaVX
)
SELECT dvn.TenDVN, v.TenVX, c.TongCap
FROM CapPhat c
JOIN DONVINHAN dvn ON c.MaDVN = dvn.MaDVN
JOIN VACXIN v      ON c.MaVX  = v.MaVX
WHERE c.TongCap > (SELECT AVG(CAST(c2.TongCap AS DECIMAL(12,2)))
                   FROM CapPhat c2 WHERE c2.MaVX = c.MaVX)
ORDER BY v.TenVX, c.TongCap DESC;
GO

-- Yêu cầu 23. Tìm 3 vắc xin được cấp phát nhiều nhất trong tháng 11/2026 (lấy cả các vắc xin bằng số lượng với vị trí thứ 3).
SELECT TOP 3 WITH TIES v.TenVX, SUM(ct.SoLuongCoSo) AS TongCapPhat
FROM CHITIETPHIEUXUAT ct
JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
JOIN VACXIN v     ON ct.MaVX = v.MaVX
WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
  AND px.ThoiDiemGhiSo >= '2026-11-01' AND px.ThoiDiemGhiSo < '2026-12-01'
GROUP BY v.TenVX
ORDER BY TongCapPhat DESC;
GO

-- Yêu cầu 24. Tính tổng giá trị cấp phát theo từng tháng và tỷ lệ tăng (giảm) so với tháng trước.
WITH TheoThang AS (
    SELECT YEAR(px.ThoiDiemGhiSo) AS Nam, MONTH(px.ThoiDiemGhiSo) AS Thang, SUM(ct.ThanhTien) AS GiaTri
    FROM PHIEUXUAT px JOIN CHITIETPHIEUXUAT ct ON px.MaPX = ct.MaPX
    WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
    GROUP BY YEAR(px.ThoiDiemGhiSo), MONTH(px.ThoiDiemGhiSo)
)
SELECT Nam, Thang, GiaTri,
       LAG(GiaTri) OVER (ORDER BY Nam, Thang) AS GiaTriThangTruoc,
       CAST(100.0 * (GiaTri - LAG(GiaTri) OVER (ORDER BY Nam, Thang))
            / NULLIF(LAG(GiaTri) OVER (ORDER BY Nam, Thang), 0) AS DECIMAL(8,2)) AS TyLeThayDoi
FROM TheoThang
ORDER BY Nam, Thang;
GO

-- Yêu cầu 25. Tính lượng tồn, giá trị tồn và đơn giá cơ sở bình quân hiện tại của từng lô còn hàng (giá bình quân gia quyền liên hoàn), sắp xếp theo giá trị tồn giảm dần.
WITH Nhap AS (
    SELECT ct.MaLo, SUM(ct.SoLuongCoSo) AS SL, SUM(ct.ThanhTien) AS GT
    FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
    WHERE pn.TrangThai = 'DA_GHI_SO'
    GROUP BY ct.MaLo
), Xuat AS (
    SELECT ct.MaLo, SUM(ct.SoLuongCoSo) AS SL, SUM(ct.ThanhTien) AS GT
    FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
    WHERE px.TrangThai = 'DA_GHI_SO'
    GROUP BY ct.MaLo
)
SELECT l.SoLo, v.TenVX, v.DonViCoSo,
       n.SL - ISNULL(x.SL, 0) AS LuongTon,
       CAST(n.GT - ISNULL(x.GT, 0) AS DECIMAL(18,2)) AS GiaTriTon,
       CAST((n.GT - ISNULL(x.GT, 0)) / (n.SL - ISNULL(x.SL, 0)) AS DECIMAL(18,2)) AS DonGiaBinhQuan
FROM Nhap n
LEFT JOIN Xuat x ON n.MaLo = x.MaLo
JOIN LOVACXIN l  ON n.MaLo = l.MaLo
JOIN VACXIN v    ON l.MaVX = v.MaVX
WHERE n.SL - ISNULL(x.SL, 0) > 0
ORDER BY GiaTriTon DESC;
GO

-- Yêu cầu 26. Xếp hạng các nhà cung cấp theo tổng giá trị nhập đã ghi sổ và tính tỷ trọng (%) của từng nhà cung cấp.
SELECT ncc.TenNCC,
       SUM(ct.ThanhTien) AS TongGiaTri,
       RANK() OVER (ORDER BY SUM(ct.ThanhTien) DESC) AS XepHang,
       CAST(100.0 * SUM(ct.ThanhTien) / SUM(SUM(ct.ThanhTien)) OVER () AS DECIMAL(5,2)) AS TyTrongPhanTram
FROM NHACUNGCAP ncc
JOIN PHIEUNHAP pn        ON pn.MaNCC = ncc.MaNCC
JOIN CHITIETPHIEUNHAP ct ON ct.MaPN  = pn.MaPN
WHERE pn.TrangThai = 'DA_GHI_SO'
GROUP BY ncc.TenNCC
ORDER BY XepHang;
GO

-- Yêu cầu 27. Tìm các vắc xin được phân công lưu trữ ở tất cả các kho lạnh đang hoạt động (phép chia).
SELECT v.MaVX, v.TenVX
FROM VACXIN v
WHERE NOT EXISTS (SELECT 1
                  FROM KHO k
                  WHERE k.LoaiKho = 'KHO_LANH' AND k.TrangThaiKho = 'HOAT_DONG'
                    AND NOT EXISTS (SELECT 1
                                    FROM KHO_VACXIN kv
                                    WHERE kv.MaKho = k.MaKho AND kv.MaVX = v.MaVX));
GO

-- Yêu cầu 28. Lập bảng thống kê số lượng cấp phát (đơn vị cơ sở) theo đơn vị nhận và theo tháng 9, 10, 11 năm 2026 (bảng chéo PIVOT).
SELECT TenDVN,
       ISNULL([9], 0)  AS Thang9,
       ISNULL([10], 0) AS Thang10,
       ISNULL([11], 0) AS Thang11
FROM (SELECT dvn.TenDVN, MONTH(px.ThoiDiemGhiSo) AS Thang, ct.SoLuongCoSo
      FROM PHIEUXUAT px
      JOIN DONVINHAN dvn       ON px.MaDVN = dvn.MaDVN
      JOIN CHITIETPHIEUXUAT ct ON px.MaPX  = ct.MaPX
      WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
        AND YEAR(px.ThoiDiemGhiSo) = 2026) src
PIVOT (SUM(SoLuongCoSo) FOR Thang IN ([9], [10], [11])) p
ORDER BY TenDVN;
GO

-- Yêu cầu 29. Với mỗi vắc xin, cho biết số lượng cấp phát cho từng đơn vị nhận và tỷ lệ (%) so với tổng cấp phát của vắc xin đó.
SELECT v.TenVX, dvn.TenDVN,
       SUM(ct.SoLuongCoSo) AS SoLuong,
       CAST(100.0 * SUM(ct.SoLuongCoSo)
            / SUM(SUM(ct.SoLuongCoSo)) OVER (PARTITION BY v.TenVX) AS DECIMAL(5,2)) AS TyLePhanTram
FROM PHIEUXUAT px
JOIN CHITIETPHIEUXUAT ct ON px.MaPX  = ct.MaPX
JOIN VACXIN v            ON ct.MaVX  = v.MaVX
JOIN DONVINHAN dvn       ON px.MaDVN = dvn.MaDVN
WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
GROUP BY v.TenVX, dvn.TenDVN
ORDER BY v.TenVX, SoLuong DESC;
GO

-- Yêu cầu 30. Thống kê nhiệt độ theo kho và theo tháng: số lần đo, nhiệt độ trung bình, thấp nhất, cao nhất và số lần vượt ngưỡng.
SELECT k.TenKho, YEAR(nk.NgayDo) AS Nam, MONTH(nk.NgayDo) AS Thang,
       COUNT(*) AS SoLanDo,
       CAST(AVG(nk.NhietDo) AS DECIMAL(4,1)) AS NhietDoTB,
       MIN(nk.NhietDo) AS ThapNhat,
       MAX(nk.NhietDo) AS CaoNhat,
       SUM(CASE WHEN nk.NhietDo > nk.NhietDoMaxApDung OR nk.NhietDo < nk.NhietDoMinApDung
                THEN 1 ELSE 0 END) AS SoLanVuotNguong
FROM NHATKYBAOQUAN nk
JOIN KHO k ON nk.MaKho = k.MaKho
GROUP BY k.TenKho, YEAR(nk.NgayDo), MONTH(nk.NgayDo)
ORDER BY k.TenKho, Nam, Thang;
GO

-- ======================================================================
-- C) 10 YÊU CẦU LẬP TRÌNH T-SQL
-- ======================================================================

-- Yêu cầu 31. Viết hàm fn_TonLoTaiKho trả về số lượng tồn (đơn vị cơ sở) của một lô tại một kho, tính từ các chứng từ đã ghi sổ; dùng hàm để liệt kê các lô còn tồn tại kho K01.
CREATE OR ALTER FUNCTION dbo.fn_TonLoTaiKho (@MaKho VARCHAR(10), @MaLo VARCHAR(12))
RETURNS BIGINT
AS
BEGIN
    DECLARE @Nhap BIGINT, @Xuat BIGINT;

    SELECT @Nhap = ISNULL(SUM(ct.SoLuongCoSo), 0)
    FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
    WHERE ct.MaKho = @MaKho AND ct.MaLo = @MaLo AND pn.TrangThai = 'DA_GHI_SO';

    SELECT @Xuat = ISNULL(SUM(ct.SoLuongCoSo), 0)
    FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
    WHERE ct.MaKho = @MaKho AND ct.MaLo = @MaLo AND px.TrangThai = 'DA_GHI_SO';

    RETURN @Nhap - @Xuat;
END;
GO
-- Sử dụng
SELECT l.MaLo, l.SoLo, v.TenVX, l.HanSuDung, dbo.fn_TonLoTaiKho('K01', l.MaLo) AS TonTaiK01
FROM LOVACXIN l JOIN VACXIN v ON l.MaVX = v.MaVX
WHERE dbo.fn_TonLoTaiKho('K01', l.MaLo) > 0
ORDER BY l.HanSuDung;
GO

-- Yêu cầu 32. Viết thủ tục sp_GhiSoPhieuNhap ghi sổ một phiếu nhập: kiểm tra quyền người xác nhận và trạng thái phiếu; với phiếu hoàn trả, kiểm tra lượng trả không vượt lượng đã cấp phát cho đơn vị và lấy đơn giá bằng giá đã cấp phát; trong một giao dịch ghi thẻ kho, cộng số lượng tồn theo cặp kho – vắc xin, đưa lô có dòng kiểm nhập nghi ngờ vào biệt trữ, cập nhật trạng thái, tổng tiền phiếu và ghi nhật ký thao tác.
CREATE OR ALTER PROCEDURE dbo.sp_GhiSoPhieuNhap
    @MaPN        VARCHAR(12),
    @MaNVXacNhan VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Loai VARCHAR(12), @MaDVN VARCHAR(10);
    IF NOT EXISTS (SELECT 1 FROM NHANVIEN
                   WHERE MaNV = @MaNVXacNhan AND DuocXacNhan = 1 AND TrangThaiHoatDong = 1)
        THROW 50001, N'Nhân viên không có quyền xác nhận chứng từ.', 1;
    SELECT @Loai = LoaiNhap, @MaDVN = MaDVN FROM PHIEUNHAP WHERE MaPN = @MaPN AND TrangThai = 'NHAP';
    IF @Loai IS NULL
        THROW 50002, N'Phiếu nhập không tồn tại hoặc không ở trạng thái nháp.', 1;
    IF NOT EXISTS (SELECT 1 FROM CHITIETPHIEUNHAP WHERE MaPN = @MaPN)
        THROW 50003, N'Phiếu nhập chưa có dòng chi tiết.', 1;

    -- Hoàn trả: mỗi lô không được trả quá lượng đã cấp phát cho đơn vị đó (trừ các lần đã trả)
    IF @Loai = 'HOAN_TRA' AND EXISTS (
        SELECT 1
        FROM (SELECT MaLo, SUM(SoLuongCoSo) AS Tra FROM CHITIETPHIEUNHAP WHERE MaPN = @MaPN GROUP BY MaLo) r
        WHERE r.Tra > (SELECT ISNULL(SUM(cx.SoLuongCoSo), 0)
                       FROM CHITIETPHIEUXUAT cx JOIN PHIEUXUAT px ON cx.MaPX = px.MaPX
                       WHERE px.TrangThai = 'DA_GHI_SO' AND px.LoaiXuat = 'CAP_PHAT'
                         AND px.MaDVN = @MaDVN AND cx.MaLo = r.MaLo)
                    - (SELECT ISNULL(SUM(cn.SoLuongCoSo), 0)
                       FROM CHITIETPHIEUNHAP cn JOIN PHIEUNHAP pn ON cn.MaPN = pn.MaPN
                       WHERE pn.TrangThai = 'DA_GHI_SO' AND pn.LoaiNhap = 'HOAN_TRA'
                         AND pn.MaDVN = @MaDVN AND cn.MaLo = r.MaLo))
        THROW 50004, N'Lượng hoàn trả của lô vượt lượng đã cấp phát cho đơn vị này.', 1;

    DECLARE @Now DATETIME2(0) = SYSDATETIME();
    BEGIN TRY
        BEGIN TRANSACTION;
        -- 0. Hoàn trả nhập lại theo giá đã xuất cho đơn vị (bình quân các lần cấp phát lô đó;
        --    lượng trả không vượt lượng đã cấp nên luôn tìm được giá cấp phát)
        IF @Loai = 'HOAN_TRA'
            UPDATE ct
            SET DonGiaNhap = ROUND(ISNULL(g.GiaCoSo, 0) * ct.HeSoQuyDoi, 2)
            FROM CHITIETPHIEUNHAP ct
            OUTER APPLY (SELECT SUM(cx.ThanhTien) / NULLIF(SUM(cx.SoLuongCoSo), 0) AS GiaCoSo
                         FROM CHITIETPHIEUXUAT cx JOIN PHIEUXUAT px ON cx.MaPX = px.MaPX
                         WHERE px.TrangThai = 'DA_GHI_SO' AND px.LoaiXuat = 'CAP_PHAT'
                           AND px.MaDVN = @MaDVN AND cx.MaLo = ct.MaLo) g
            WHERE ct.MaPN = @MaPN;

        -- 1. Ghi thẻ kho: tồn sau = tồn hiện tại + lũy kế các dòng cùng kho – vắc xin của phiếu
        INSERT INTO THEKHO (MaKho, MaVX, ThoiDiem, LoaiChungTu, MaChungTu, SoDong, BienDong, TonSau)
        SELECT ct.MaKho, ct.MaVX, @Now, 'PN', ct.MaPN, ct.SoDong, ct.SoLuongCoSo,
               kv.SoLuongTon + SUM(ct.SoLuongCoSo) OVER (PARTITION BY ct.MaKho, ct.MaVX
                                                        ORDER BY ct.SoDong ROWS UNBOUNDED PRECEDING)
        FROM CHITIETPHIEUNHAP ct
        JOIN KHO_VACXIN kv WITH (UPDLOCK) ON kv.MaKho = ct.MaKho AND kv.MaVX = ct.MaVX
        WHERE ct.MaPN = @MaPN;

        -- 2. Cộng số lượng tồn theo cặp kho – vắc xin
        UPDATE kv
        SET kv.SoLuongTon  = kv.SoLuongTon + t.Tong,
            kv.NgayCapNhat = @Now
        FROM KHO_VACXIN kv
        JOIN (SELECT MaKho, MaVX, SUM(SoLuongCoSo) AS Tong
              FROM CHITIETPHIEUNHAP WHERE MaPN = @MaPN
              GROUP BY MaKho, MaVX) t ON kv.MaKho = t.MaKho AND kv.MaVX = t.MaVX;

        -- 3. Lô có dòng kiểm nhập "Nghi ngờ" chuyển sang biệt trữ (QT.KD.01)
        INSERT INTO NHATKYTHAOTAC (MaNV, ThoiDiem, HanhDong, LoaiDoiTuong, MaDoiTuong, NoiDungTruoc, NoiDungSau, LyDo)
        SELECT DISTINCT @MaNVXacNhan, @Now, 'KHOA_LO', 'LOVACXIN', l.MaLo,
               N'{"TrangThaiSuDung":"CHO_PHEP"}', N'{"TrangThaiSuDung":"KHOA"}',
               N'Biệt trữ: nghi ngờ khi kiểm nhập phiếu ' + @MaPN
        FROM CHITIETPHIEUNHAP ct JOIN LOVACXIN l ON ct.MaLo = l.MaLo
        WHERE ct.MaPN = @MaPN AND ct.KetQuaKiemNhap = 'NGHI_NGO' AND l.TrangThaiSuDung = 'CHO_PHEP';

        UPDATE l
        SET TrangThaiSuDung = 'KHOA',
            LyDoTrangThai = N'Biệt trữ: nghi ngờ khi kiểm nhập phiếu ' + @MaPN,
            ThoiDiemCapNhatTrangThai = @Now, MaNVCapNhat = @MaNVXacNhan
        FROM LOVACXIN l
        WHERE l.TrangThaiSuDung = 'CHO_PHEP'
          AND l.MaLo IN (SELECT MaLo FROM CHITIETPHIEUNHAP WHERE MaPN = @MaPN AND KetQuaKiemNhap = 'NGHI_NGO');

        -- 4. Cập nhật phiếu và nhật ký
        UPDATE PHIEUNHAP
        SET TrangThai = 'DA_GHI_SO', MaNVXacNhan = @MaNVXacNhan, ThoiDiemGhiSo = @Now,
            TongTien = (SELECT SUM(ThanhTien) FROM CHITIETPHIEUNHAP WHERE MaPN = @MaPN)
        WHERE MaPN = @MaPN;

        INSERT INTO NHATKYTHAOTAC (MaNV, ThoiDiem, HanhDong, LoaiDoiTuong, MaDoiTuong, NoiDungTruoc, NoiDungSau)
        VALUES (@MaNVXacNhan, @Now, 'GHI_SO', 'PHIEUNHAP', @MaPN,
                N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}');
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
-- Sử dụng: ghi sổ phiếu nháp PN007
EXEC dbo.sp_GhiSoPhieuNhap @MaPN = 'PN007', @MaNVXacNhan = 'NV01';
SELECT MaKho, MaVX, SoLuongTon FROM KHO_VACXIN WHERE MaKho = 'K01' AND MaVX IN ('VX04', 'VX06');
GO

-- Yêu cầu 33. Viết thủ tục sp_DeXuatFEFO đề xuất các lô để xuất một số lượng vắc xin tại một kho theo nguyên tắc hết hạn trước – xuất trước (chỉ lấy lô được phép sử dụng, còn hạn, còn tồn tại kho), kèm đơn giá bình quân dự kiến; thông báo khi không đủ hàng.
CREATE OR ALTER PROCEDURE dbo.sp_DeXuatFEFO
    @MaKho      VARCHAR(10),
    @MaVX       VARCHAR(10),
    @SoLuongCan BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Ngay DATE = CAST(GETDATE() AS DATE);
    DECLARE @Lo TABLE (MaLo VARCHAR(12), SoLo VARCHAR(30), HanSuDung DATE, TonTaiKho BIGINT, DonGiaBQ DECIMAL(18,4));

    -- Tồn của từng lô tại kho (chứng từ đã ghi sổ) và đơn giá bình quân hiện tại của lô
    INSERT INTO @Lo
    SELECT l.MaLo, l.SoLo, l.HanSuDung,
           ISNULL(t.Ton, 0),
           g.GiaTri / NULLIF(g.SoLuong, 0)
    FROM LOVACXIN l
    LEFT JOIN (SELECT MaLo, SUM(SL) AS Ton
               FROM (SELECT ct.MaLo, ct.SoLuongCoSo AS SL
                     FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
                     WHERE pn.TrangThai = 'DA_GHI_SO' AND ct.MaKho = @MaKho
                     UNION ALL
                     SELECT ct.MaLo, -ct.SoLuongCoSo
                     FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
                     WHERE px.TrangThai = 'DA_GHI_SO' AND ct.MaKho = @MaKho) a
               GROUP BY MaLo) t ON t.MaLo = l.MaLo
    LEFT JOIN (SELECT MaLo, SUM(SL) AS SoLuong, SUM(GT) AS GiaTri
               FROM (SELECT ct.MaLo, ct.SoLuongCoSo AS SL, ct.ThanhTien AS GT
                     FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
                     WHERE pn.TrangThai = 'DA_GHI_SO'
                     UNION ALL
                     SELECT ct.MaLo, -ct.SoLuongCoSo, -ct.ThanhTien
                     FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
                     WHERE px.TrangThai = 'DA_GHI_SO') b
               GROUP BY MaLo) g ON g.MaLo = l.MaLo
    WHERE l.MaVX = @MaVX AND l.TrangThaiSuDung = 'CHO_PHEP' AND l.HanSuDung >= @Ngay;
    DELETE FROM @Lo WHERE TonTaiKho <= 0;

    DECLARE @TongCo BIGINT = (SELECT ISNULL(SUM(TonTaiKho), 0) FROM @Lo);
    IF @TongCo < @SoLuongCan
        PRINT CONCAT(N'Không đủ hàng: cần ', @SoLuongCan, N', hiện chỉ có ', @TongCo, N'.');

    WITH LuyKe AS (
        SELECT *, SUM(TonTaiKho) OVER (ORDER BY HanSuDung, MaLo ROWS UNBOUNDED PRECEDING) AS LuyKeSau
        FROM @Lo
    )
    SELECT MaLo, SoLo, HanSuDung, TonTaiKho,
           CASE WHEN LuyKeSau <= @SoLuongCan THEN TonTaiKho
                ELSE @SoLuongCan - (LuyKeSau - TonTaiKho) END AS LuongDeXuat,
           CAST(DonGiaBQ AS DECIMAL(15,2)) AS DonGiaCoSoDuKien
    FROM LuyKe
    WHERE LuyKeSau - TonTaiKho < @SoLuongCan
    ORDER BY HanSuDung, MaLo;
END;
GO
-- Sử dụng: cần xuất 30 bơm tiêm Vaxigrip Tetra tại kho K01
EXEC dbo.sp_DeXuatFEFO @MaKho = 'K01', @MaVX = 'VX02', @SoLuongCan = 30;
GO

-- Yêu cầu 34. Viết trigger trg_CTPN_KiemTra trên bảng CHITIETPHIEUNHAP: không cho thêm, sửa, xóa dòng của phiếu đã ghi sổ hoặc đã hủy, và không cho nhập từ bên ngoài lô đã hết hạn tại ngày tiếp nhận.
CREATE OR ALTER TRIGGER dbo.trg_CTPN_KiemTra
ON CHITIETPHIEUNHAP
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM (SELECT MaPN FROM inserted UNION SELECT MaPN FROM deleted) d
               JOIN PHIEUNHAP pn ON pn.MaPN = d.MaPN
               WHERE pn.TrangThai <> 'NHAP')
    BEGIN
        RAISERROR (N'Không được thêm, sửa, xóa dòng của phiếu nhập đã ghi sổ hoặc đã hủy.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN PHIEUNHAP pn ON pn.MaPN = i.MaPN
               JOIN LOVACXIN l   ON l.MaLo  = i.MaLo
               WHERE pn.LoaiNhap = 'NHAP_NGOAI'
                 AND l.HanSuDung < ISNULL(pn.NgayTiepNhan, pn.NgayLap))
    BEGIN
        RAISERROR (N'Không được nhập lô đã hết hạn tại ngày tiếp nhận.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
-- Kiểm tra (bỏ chú thích để chạy, câu lệnh sẽ bị từ chối vì PN002 đã ghi sổ):
-- UPDATE CHITIETPHIEUNHAP SET GhiChu = N'Sửa thử' WHERE MaPN = 'PN002' AND SoDong = 1;

-- Yêu cầu 35. Viết hàm trả về bảng fn_TheKho cho biết thẻ kho của một vắc xin tại một kho trong một khoảng thời gian (diễn giải, số lô, hạn dùng, lượng nhập, lượng xuất, tồn sau).
CREATE OR ALTER FUNCTION dbo.fn_TheKho
    (@MaKho VARCHAR(10), @MaVX VARCHAR(10), @TuNgay DATE, @DenNgay DATE)
RETURNS TABLE
AS
RETURN (
    SELECT t.ThoiDiem, t.LoaiChungTu, t.MaChungTu, t.SoDong,
           COALESCE(pn.LyDoNhap, px.LyDoXuat) AS DienGiai,
           l.SoLo, l.HanSuDung,
           CASE WHEN t.BienDong > 0 THEN t.BienDong ELSE 0 END  AS Nhap,
           CASE WHEN t.BienDong < 0 THEN -t.BienDong ELSE 0 END AS Xuat,
           t.TonSau
    FROM THEKHO t
    LEFT JOIN PHIEUNHAP pn        ON t.LoaiChungTu = 'PN' AND t.MaChungTu = pn.MaPN
    LEFT JOIN PHIEUXUAT px        ON t.LoaiChungTu = 'PX' AND t.MaChungTu = px.MaPX
    LEFT JOIN CHITIETPHIEUNHAP cn ON t.LoaiChungTu = 'PN' AND cn.MaPN = t.MaChungTu AND cn.SoDong = t.SoDong
    LEFT JOIN CHITIETPHIEUXUAT cx ON t.LoaiChungTu = 'PX' AND cx.MaPX = t.MaChungTu AND cx.SoDong = t.SoDong
    LEFT JOIN LOVACXIN l          ON l.MaLo = COALESCE(cn.MaLo, cx.MaLo)
    WHERE t.MaKho = @MaKho AND t.MaVX = @MaVX
      AND t.ThoiDiem >= @TuNgay AND t.ThoiDiem < DATEADD(DAY, 1, @DenNgay)
);
GO
-- Sử dụng
SELECT * FROM dbo.fn_TheKho('K01', 'VX02', '2026-09-01', '2026-11-30') ORDER BY ThoiDiem, SoDong;
GO

-- Yêu cầu 36. Viết thủ tục sp_KhoaMoLo khóa hoặc mở khóa một lô vắc xin: kiểm tra dữ liệu đầu vào, bắt buộc lý do khi khóa, cập nhật trạng thái lô và ghi nhật ký thao tác trong một giao dịch, sau đó cho biết lượng tồn của lô tại các kho.
CREATE OR ALTER PROCEDURE dbo.sp_KhoaMoLo
    @MaLo  VARCHAR(12),
    @MaNV  VARCHAR(10),
    @Khoa  BIT = 1,
    @LyDo  NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Cu VARCHAR(10);
    DECLARE @Moi VARCHAR(10) = CASE WHEN @Khoa = 1 THEN 'KHOA' ELSE 'CHO_PHEP' END;

    SELECT @Cu = TrangThaiSuDung FROM LOVACXIN WHERE MaLo = @MaLo;
    IF @Cu IS NULL
        THROW 50011, N'Lô vắc xin không tồn tại.', 1;
    IF NOT EXISTS (SELECT 1 FROM NHANVIEN WHERE MaNV = @MaNV AND TrangThaiHoatDong = 1)
        THROW 50012, N'Nhân viên không hợp lệ hoặc đã ngừng hoạt động.', 1;
    IF @Cu = @Moi
    BEGIN
        PRINT N'Lô đã ở trạng thái ' + @Moi + N', không cần cập nhật.';
        RETURN;
    END
    IF @Khoa = 1 AND (@LyDo IS NULL OR LTRIM(RTRIM(@LyDo)) = N'')
        THROW 50013, N'Khóa lô phải ghi lý do.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE LOVACXIN
        SET TrangThaiSuDung = @Moi, LyDoTrangThai = @LyDo,
            ThoiDiemCapNhatTrangThai = SYSDATETIME(), MaNVCapNhat = @MaNV
        WHERE MaLo = @MaLo;

        INSERT INTO NHATKYTHAOTAC (MaNV, HanhDong, LoaiDoiTuong, MaDoiTuong, NoiDungTruoc, NoiDungSau, LyDo)
        VALUES (@MaNV, CASE WHEN @Khoa = 1 THEN 'KHOA_LO' ELSE 'MO_KHOA_LO' END, 'LOVACXIN', @MaLo,
                N'{"TrangThaiSuDung":"' + @Cu + N'"}', N'{"TrangThaiSuDung":"' + @Moi + N'"}', @LyDo);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH

    -- Lượng tồn của lô tại các kho (dùng hàm fn_TonLoTaiKho ở yêu cầu 31)
    SELECT k.MaKho, k.TenKho, dbo.fn_TonLoTaiKho(k.MaKho, @MaLo) AS TonCuaLo
    FROM KHO k
    WHERE dbo.fn_TonLoTaiKho(k.MaKho, @MaLo) > 0;
END;
GO
-- Sử dụng: mở khóa rồi khóa lại lô LO12
EXEC dbo.sp_KhoaMoLo @MaLo = 'LO12', @MaNV = 'NV01', @Khoa = 0;
EXEC dbo.sp_KhoaMoLo @MaLo = 'LO12', @MaNV = 'NV01', @Khoa = 1,
                     @LyDo = N'Nghi ngờ đứt chuỗi lạnh khi vận chuyển';
GO

-- Yêu cầu 37. Viết thủ tục sp_CanhBaoHanDung dùng con trỏ duyệt các lô đã hết hạn hoặc sẽ hết hạn trong @SoNgay ngày tới, in cảnh báo cho các lô còn tồn tại từng kho.
CREATE OR ALTER PROCEDURE dbo.sp_CanhBaoHanDung
    @SoNgay INT = 60
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Ngay DATE = CAST(GETDATE() AS DATE);
    DECLARE @MaKho VARCHAR(10), @MaLo VARCHAR(12), @SoLo VARCHAR(30),
            @TenVX NVARCHAR(150), @HSD DATE, @Ton BIGINT, @Dem INT = 0;

    DECLARE cur CURSOR LOCAL FAST_FORWARD FOR
        SELECT DISTINCT ct.MaKho, l.MaLo, l.SoLo, v.TenVX, l.HanSuDung
        FROM CHITIETPHIEUNHAP ct
        JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
        JOIN LOVACXIN l   ON ct.MaLo = l.MaLo
        JOIN VACXIN v     ON l.MaVX  = v.MaVX
        WHERE pn.TrangThai = 'DA_GHI_SO'
          AND l.HanSuDung <= DATEADD(DAY, @SoNgay, @Ngay)
        ORDER BY l.HanSuDung;

    OPEN cur;
    FETCH NEXT FROM cur INTO @MaKho, @MaLo, @SoLo, @TenVX, @HSD;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @Ton = dbo.fn_TonLoTaiKho(@MaKho, @MaLo);
        IF @Ton > 0
        BEGIN
            SET @Dem += 1;
            PRINT CONCAT(CASE WHEN @HSD < @Ngay THEN N'[ĐÃ HẾT HẠN] ' ELSE N'[SẮP HẾT HẠN] ' END,
                         @TenVX, N' – lô ', @SoLo, N' tại ', @MaKho, N': còn ', @Ton,
                         N', hạn dùng ', CONVERT(VARCHAR(10), @HSD, 103),
                         N' (còn ', DATEDIFF(DAY, @Ngay, @HSD), N' ngày)');
        END
        FETCH NEXT FROM cur INTO @MaKho, @MaLo, @SoLo, @TenVX, @HSD;
    END
    CLOSE cur;
    DEALLOCATE cur;
    PRINT CONCAT(N'Tổng số lô cần chú ý: ', @Dem);
END;
GO
-- Sử dụng
EXEC dbo.sp_CanhBaoHanDung @SoNgay = 90;
GO

-- Yêu cầu 38. Viết trigger trg_NKBQ_CanhBao trên bảng NHATKYBAOQUAN: khi thêm lần đo, tự điền ngưỡng áp dụng từ cấu hình của kho nếu để trống; nếu kết quả vượt ngưỡng thì ghi cảnh báo vào nhật ký thao tác.
CREATE OR ALTER TRIGGER dbo.trg_NKBQ_CanhBao
ON NHATKYBAOQUAN
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    -- 1. Lưu bản chụp ngưỡng của kho tại thời điểm đo
    UPDATE nk
    SET NhietDoMinApDung = ISNULL(nk.NhietDoMinApDung, k.NhietDoMin),
        NhietDoMaxApDung = ISNULL(nk.NhietDoMaxApDung, k.NhietDoMax),
        DoAmMaxApDung    = ISNULL(nk.DoAmMaxApDung, k.DoAmMax)
    FROM NHATKYBAOQUAN nk
    JOIN inserted i ON nk.MaNKBQ = i.MaNKBQ
    JOIN KHO k      ON nk.MaKho  = k.MaKho;

    -- 2. Ghi cảnh báo cho các lần đo vượt ngưỡng
    INSERT INTO NHATKYTHAOTAC (MaNV, HanhDong, LoaiDoiTuong, MaDoiTuong, NoiDungSau, LyDo)
    SELECT nk.MaNVGhi, 'CANH_BAO_NHIET', 'NHATKYBAOQUAN', nk.MaNKBQ,
           CONCAT(N'{"NhietDo":', nk.NhietDo, N',"NguongMin":', nk.NhietDoMinApDung,
                  N',"NguongMax":', nk.NhietDoMaxApDung, N'}'),
           N'Kết quả đo ngoài ngưỡng bảo quản'
    FROM NHATKYBAOQUAN nk
    JOIN inserted i ON nk.MaNKBQ = i.MaNKBQ
    WHERE nk.NhietDo > nk.NhietDoMaxApDung OR nk.NhietDo < nk.NhietDoMinApDung
       OR (nk.DoAm IS NOT NULL AND nk.DoAm > nk.DoAmMaxApDung);

    IF @@ROWCOUNT > 0
        PRINT N'Cảnh báo: có lần đo vượt ngưỡng, đã ghi vào nhật ký thao tác.';
END;
GO
-- Sử dụng: ghi một lần đo 8,8°C tại K01 (ngưỡng 2–8°C) không nhập ngưỡng áp dụng
INSERT INTO NHATKYBAOQUAN (MaNKBQ, MaKho, NgayDo, GioDo, BuoiDo, NhietDo, DoAm, MaNVGhi)
VALUES ('NK9001', 'K01', '2026-11-30', '08:00', 'SANG', 8.8, 62, 'NV02');
SELECT MaNKBQ, NhietDo, NhietDoMinApDung, NhietDoMaxApDung FROM NHATKYBAOQUAN WHERE MaNKBQ = 'NK9001';
SELECT TOP 1 * FROM NHATKYTHAOTAC ORDER BY MaNKTT DESC;
GO

-- Yêu cầu 39. Viết thủ tục sp_BaoCaoNhapXuatTon lập báo cáo nhập – xuất – tồn theo kho và vắc xin trong một khoảng thời gian (dùng biến bảng), có cột kiểm tra công thức Tồn cuối = Tồn đầu + Nhập − Xuất.
CREATE OR ALTER PROCEDURE dbo.sp_BaoCaoNhapXuatTon
    @TuNgay  DATE,
    @DenNgay DATE,
    @MaKho   VARCHAR(10) = NULL      -- NULL: tất cả các kho
AS
BEGIN
    SET NOCOUNT ON;
    IF @TuNgay > @DenNgay
        THROW 50021, N'Khoảng thời gian không hợp lệ.', 1;
    DECLARE @Den DATETIME2(0) = DATEADD(DAY, 1, CAST(@DenNgay AS DATETIME2(0)));
    DECLARE @KQ TABLE (MaKho VARCHAR(10), MaVX VARCHAR(10),
                       TonDau BIGINT, Nhap BIGINT, Xuat BIGINT, TonCuoi BIGINT);

    INSERT INTO @KQ
    SELECT kv.MaKho, kv.MaVX,
           ISNULL(SUM(CASE WHEN t.ThoiDiem < @TuNgay THEN t.BienDong END), 0),
           ISNULL(SUM(CASE WHEN t.ThoiDiem >= @TuNgay AND t.ThoiDiem < @Den AND t.BienDong > 0
                           THEN t.BienDong END), 0),
           ISNULL(SUM(CASE WHEN t.ThoiDiem >= @TuNgay AND t.ThoiDiem < @Den AND t.BienDong < 0
                           THEN -t.BienDong END), 0),
           ISNULL(SUM(CASE WHEN t.ThoiDiem < @Den THEN t.BienDong END), 0)
    FROM KHO_VACXIN kv
    LEFT JOIN THEKHO t ON t.MaKho = kv.MaKho AND t.MaVX = kv.MaVX
    WHERE @MaKho IS NULL OR kv.MaKho = @MaKho
    GROUP BY kv.MaKho, kv.MaVX;

    SELECT k.TenKho, v.TenVX, v.DonViCoSo, q.TonDau, q.Nhap, q.Xuat, q.TonCuoi,
           CASE WHEN q.TonDau + q.Nhap - q.Xuat = q.TonCuoi THEN N'Khớp' ELSE N'Lệch' END AS KiemTra
    FROM @KQ q
    JOIN KHO k    ON q.MaKho = k.MaKho
    JOIN VACXIN v ON q.MaVX  = v.MaVX
    WHERE q.TonDau <> 0 OR q.Nhap <> 0 OR q.Xuat <> 0
    ORDER BY k.MaKho, v.TenVX;
END;
GO
-- Sử dụng: báo cáo tháng 11/2026 của kho K01
EXEC dbo.sp_BaoCaoNhapXuatTon @TuNgay = '2026-11-01', @DenNgay = '2026-11-30', @MaKho = 'K01';
GO

-- Yêu cầu 40. Viết thủ tục sp_PhanCongVacXinChoKho phân công một loại vắc xin cho một kho: kiểm tra kho đang hoạt động, vắc xin đang sử dụng, chưa được phân công và khoảng nhiệt độ của kho nằm trong khoảng bảo quản của vắc xin; sau đó thêm vào KHO_VACXIN và ghi nhật ký.
CREATE OR ALTER PROCEDURE dbo.sp_PhanCongVacXinChoKho
    @MaKho          VARCHAR(10),
    @MaVX           VARCHAR(10),
    @MucTonToiThieu BIGINT = 0,
    @MucTonToiDa    BIGINT = NULL,
    @MaNV           VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @KMin DECIMAL(4,1), @KMax DECIMAL(4,1), @TrangThai VARCHAR(15),
            @VMin DECIMAL(4,1), @VMax DECIMAL(4,1), @Msg NVARCHAR(400);

    SELECT @KMin = NhietDoMin, @KMax = NhietDoMax, @TrangThai = TrangThaiKho
    FROM KHO WHERE MaKho = @MaKho;
    IF @TrangThai IS NULL
        THROW 50031, N'Kho không tồn tại.', 1;
    IF @TrangThai <> 'HOAT_DONG'
        THROW 50032, N'Kho đã ngừng sử dụng.', 1;
    IF NOT EXISTS (SELECT 1 FROM VACXIN WHERE MaVX = @MaVX AND TrangThaiHoatDong = 1)
        THROW 50033, N'Vắc xin không tồn tại hoặc đã ngừng sử dụng.', 1;
    IF EXISTS (SELECT 1 FROM KHO_VACXIN WHERE MaKho = @MaKho AND MaVX = @MaVX)
        THROW 50034, N'Vắc xin đã được phân công cho kho này.', 1;

    SELECT @VMin = NhietDoBaoQuanMin, @VMax = NhietDoBaoQuanMax FROM VACXIN WHERE MaVX = @MaVX;
    IF @KMin < @VMin OR @KMax > @VMax
    BEGIN
        SET @Msg = CONCAT(N'Kho bảo quản ', @KMin, N'–', @KMax, N'°C không phù hợp với yêu cầu ',
                          @VMin, N'–', @VMax, N'°C của vắc xin.');
        THROW 50035, @Msg, 1;
    END

    BEGIN TRY
        BEGIN TRANSACTION;
        INSERT INTO KHO_VACXIN (MaKho, MaVX, SoLuongTon, MucTonToiThieu, MucTonToiDa, NgayCapNhat)
        VALUES (@MaKho, @MaVX, 0, @MucTonToiThieu, @MucTonToiDa, SYSDATETIME());
        INSERT INTO NHATKYTHAOTAC (MaNV, HanhDong, LoaiDoiTuong, MaDoiTuong, KhoaChiTiet, NoiDungSau)
        VALUES (@MaNV, 'PHAN_CONG', 'KHO_VACXIN', @MaKho, CONCAT(@MaKho, '-', @MaVX),
                CONCAT(N'{"MucTonToiThieu":', @MucTonToiThieu, N',"MucTonToiDa":', ISNULL(CAST(@MucTonToiDa AS VARCHAR(20)), 'null'), N'}'));
        COMMIT TRANSACTION;
        PRINT CONCAT(N'Đã phân công vắc xin ', @MaVX, N' cho kho ', @MaKho, N'.');
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
-- Sử dụng: phân công Influvac Tetra (VX08) cho tủ lạnh phòng tiêm K02
EXEC dbo.sp_PhanCongVacXinChoKho @MaKho = 'K02', @MaVX = 'VX08', @MucTonToiThieu = 10, @MucTonToiDa = 40, @MaNV = 'NV01';
-- Trường hợp bị từ chối (kho mát 8–15°C không phù hợp vắc xin 2–8°C):
-- EXEC dbo.sp_PhanCongVacXinChoKho @MaKho = 'K03', @MaVX = 'VX01', @MaNV = 'NV01';
GO
