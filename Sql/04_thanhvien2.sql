/* ==========================================================
   CHƯƠNG 3 – KHAI THÁC CƠ SỞ DỮ LIỆU
   Thành viên 2: [Họ và tên] – 40 yêu cầu
   Chạy sau 01_ddl.sql và 02_data.sql
   ========================================================== */
USE QLNhapXuatVacXin;
GO


-- ======================================================================
-- A) 20 YÊU CẦU SQL (DỮ LIỆU LẤY TỪ NHIỀU BẢNG)
-- ======================================================================

-- Yêu cầu 1. Liệt kê các lô vắc xin phòng cúm mùa kèm tên vắc xin, nhà sản xuất và hạn sử dụng.
SELECT l.MaLo, l.SoLo, v.TenVX, n.TenNSX, l.HanSuDung
FROM LOVACXIN l
JOIN VACXIN v     ON l.MaVX  = v.MaVX
JOIN NHASANXUAT n ON v.MaNSX = n.MaNSX
WHERE v.PhongBenh LIKE N'%Cúm%'
ORDER BY l.HanSuDung;
GO

-- Yêu cầu 2. Liệt kê tất cả các kho kèm số loại vắc xin được phân công và tổng số lượng tồn, kể cả kho chưa được phân công.
SELECT k.MaKho, k.TenKho, k.LoaiKho, COUNT(kv.MaVX) AS SoLoaiVacXin, ISNULL(SUM(kv.SoLuongTon), 0) AS TongTon
FROM KHO k
LEFT JOIN KHO_VACXIN kv ON k.MaKho = kv.MaKho
GROUP BY k.MaKho, k.TenKho, k.LoaiKho
ORDER BY k.MaKho;
GO

-- Yêu cầu 3. Xem chi tiết phiếu xuất PX003: tên vắc xin, số lô, hạn dùng, đơn vị, số lượng, đơn giá xuất, thành tiền và kho xuất.
SELECT ct.SoDong, v.TenVX, l.SoLo, l.HanSuDung, dv.TenDonVi, ct.SoLuongXuat, ct.DonGiaXuat, ct.ThanhTien, k.TenKho AS KhoXuat
FROM CHITIETPHIEUXUAT ct
JOIN VACXIN v       ON ct.MaVX = v.MaVX
JOIN LOVACXIN l     ON ct.MaLo = l.MaLo
JOIN DONVIQUYDOI dv ON ct.MaVX = dv.MaVX AND ct.MaDonVi = dv.MaDonVi
JOIN KHO k          ON ct.MaKho = k.MaKho
WHERE ct.MaPX = 'PX003'
ORDER BY ct.SoDong;
GO

-- Yêu cầu 4. Liệt kê các phiếu nhập kèm họ tên người lập và họ tên người xác nhận (bảng NHANVIEN tham gia với hai vai trò).
SELECT pn.MaPN, pn.NgayLap, pn.TrangThai,
       nl.HoTen AS NguoiLap, nx.HoTen AS NguoiXacNhan
FROM PHIEUNHAP pn
JOIN NHANVIEN nl      ON pn.MaNVLap = nl.MaNV
LEFT JOIN NHANVIEN nx ON pn.MaNVXacNhan = nx.MaNV
ORDER BY pn.MaPN;
GO

-- Yêu cầu 5. Liệt kê tất cả các đơn vị nhận kèm số phiếu cấp phát đã nhận (đã ghi sổ) và ngày nhận gần nhất, kể cả đơn vị chưa nhận lần nào.
SELECT dvn.MaDVN, dvn.TenDVN, dvn.LoaiDonVi,
       COUNT(px.MaPX) AS SoPhieuDaNhan,
       MAX(px.ThoiDiemGhiSo) AS LanNhanGanNhat
FROM DONVINHAN dvn
LEFT JOIN PHIEUXUAT px ON px.MaDVN = dvn.MaDVN
                      AND px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
GROUP BY dvn.MaDVN, dvn.TenDVN, dvn.LoaiDonVi
ORDER BY SoPhieuDaNhan DESC, dvn.MaDVN;
GO

-- Yêu cầu 6. Liệt kê các vắc xin của nhà sản xuất Mỹ đang có tồn tại các kho, kèm tên kho và số lượng tồn.
SELECT n.TenNSX, v.TenVX, k.TenKho, kv.SoLuongTon
FROM NHASANXUAT n
JOIN VACXIN v      ON v.MaNSX  = n.MaNSX
JOIN KHO_VACXIN kv ON kv.MaVX  = v.MaVX
JOIN KHO k         ON kv.MaKho = k.MaKho
WHERE n.QuocGia = N'Mỹ' AND kv.SoLuongTon > 0
ORDER BY n.TenNSX, v.TenVX, k.TenKho;
GO

-- Yêu cầu 7. Liệt kê nội dung phiếu ghi nhận tồn đầu (loại KHOI_TAO): lô, tên vắc xin, kho, số lượng cơ sở và giá trị ghi nhận ban đầu.
SELECT pn.MaPN, pn.NgayTiepNhan, l.SoLo, v.TenVX, k.TenKho, ct.SoLuongCoSo, v.DonViCoSo, ct.ThanhTien AS GiaTri
FROM PHIEUNHAP pn
JOIN CHITIETPHIEUNHAP ct ON ct.MaPN = pn.MaPN
JOIN LOVACXIN l          ON ct.MaLo = l.MaLo
JOIN VACXIN v            ON ct.MaVX = v.MaVX
JOIN KHO k               ON ct.MaKho = k.MaKho
WHERE pn.LoaiNhap = 'KHOI_TAO' AND pn.TrangThai = 'DA_GHI_SO'
ORDER BY ct.SoDong;
GO

-- Yêu cầu 8. Đối chiếu giá: với mỗi dòng cấp phát đã ghi sổ, cho biết đơn giá cơ sở xuất (bình quân) và đơn giá cơ sở thấp nhất, cao nhất trong các lần nhập đã ghi sổ của cùng lô.
SELECT ctx.MaPX, ctx.SoDong, l.SoLo, v.TenVX,
       CAST(ctx.DonGiaXuat / ctx.HeSoQuyDoi AS DECIMAL(15,2)) AS DonGiaCoSoXuat,
       CAST(MIN(ctn.DonGiaNhap / ctn.HeSoQuyDoi) AS DECIMAL(15,2)) AS GiaNhapThapNhat,
       CAST(MAX(ctn.DonGiaNhap / ctn.HeSoQuyDoi) AS DECIMAL(15,2)) AS GiaNhapCaoNhat
FROM CHITIETPHIEUXUAT ctx
JOIN PHIEUXUAT px        ON ctx.MaPX = px.MaPX
JOIN LOVACXIN l          ON ctx.MaLo = l.MaLo
JOIN VACXIN v            ON ctx.MaVX = v.MaVX
JOIN CHITIETPHIEUNHAP ctn ON ctn.MaLo = ctx.MaLo
JOIN PHIEUNHAP pn        ON ctn.MaPN = pn.MaPN
WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO' AND pn.TrangThai = 'DA_GHI_SO'
GROUP BY ctx.MaPX, ctx.SoDong, l.SoLo, v.TenVX, ctx.DonGiaXuat, ctx.HeSoQuyDoi
ORDER BY ctx.MaPX, ctx.SoDong;
GO

-- Yêu cầu 9. Liệt kê các lần đo nhiệt độ của kho K02 trong tháng 11/2026 kèm họ tên người ghi và người xử lý (nếu có).
SELECT nk.NgayDo, nk.BuoiDo, nk.GioDo, nk.NhietDo, nk.DoAm,
       ng.HoTen AS NguoiGhi, nx.HoTen AS NguoiXuLy, nk.GhiChu
FROM NHATKYBAOQUAN nk
JOIN NHANVIEN ng      ON nk.MaNVGhi  = ng.MaNV
LEFT JOIN NHANVIEN nx ON nk.MaNVXuLy = nx.MaNV
WHERE nk.MaKho = 'K02' AND nk.NgayDo BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY nk.NgayDo, nk.GioDo;
GO

-- Yêu cầu 10. Tra cứu nhật ký các thao tác ghi sổ: thời điểm, họ tên người thực hiện, loại và mã chứng từ.
SELECT nk.ThoiDiem, nv.HoTen, nv.ChucVu, nk.LoaiDoiTuong, nk.MaDoiTuong
FROM NHATKYTHAOTAC nk
JOIN NHANVIEN nv ON nk.MaNV = nv.MaNV
WHERE nk.HanhDong = 'GHI_SO'
ORDER BY nk.ThoiDiem;
GO

-- Yêu cầu 11. Cho biết các nhà cung cấp đã giao vắc xin Gardasil 9 (phiếu đã ghi sổ) và ngày tiếp nhận.
SELECT DISTINCT ncc.TenNCC, pn.MaPN, pn.NgayTiepNhan
FROM NHACUNGCAP ncc
JOIN PHIEUNHAP pn        ON pn.MaNCC = ncc.MaNCC
JOIN CHITIETPHIEUNHAP ct ON ct.MaPN  = pn.MaPN
JOIN VACXIN v            ON ct.MaVX  = v.MaVX
WHERE v.TenVX = N'Gardasil 9' AND pn.TrangThai = 'DA_GHI_SO'
ORDER BY pn.NgayTiepNhan;
GO

-- Yêu cầu 12. Tìm các vắc xin chưa từng được cấp phát cho Phòng tiêm trẻ em.
SELECT v.MaVX, v.TenVX
FROM VACXIN v
WHERE v.MaVX NOT IN (SELECT ct.MaVX
                     FROM CHITIETPHIEUXUAT ct
                     JOIN PHIEUXUAT px  ON ct.MaPX  = px.MaPX
                     JOIN DONVINHAN dvn ON px.MaDVN = dvn.MaDVN
                     WHERE dvn.TenDVN = N'Phòng tiêm trẻ em'
                       AND px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO');
GO

-- Yêu cầu 13. Thống kê theo nhà sản xuất: số vắc xin, số lô và số lô đang bị khóa (kể cả nhà sản xuất chưa có vắc xin).
SELECT n.TenNSX,
       COUNT(DISTINCT v.MaVX) AS SoVacXin,
       COUNT(l.MaLo) AS SoLo,
       SUM(CASE WHEN l.TrangThaiSuDung = 'KHOA' THEN 1 ELSE 0 END) AS SoLoBiKhoa
FROM NHASANXUAT n
LEFT JOIN VACXIN v   ON v.MaNSX = n.MaNSX
LEFT JOIN LOVACXIN l ON l.MaVX  = v.MaVX
GROUP BY n.TenNSX
ORDER BY SoLo DESC;
GO

-- Yêu cầu 14. Liệt kê các phiếu nhập từ bên ngoài đã ghi sổ có tổng tiền trên 100 triệu đồng kèm tên nhà cung cấp.
SELECT pn.MaPN, pn.NgayTiepNhan, ncc.TenNCC, pn.TongTien
FROM PHIEUNHAP pn
JOIN NHACUNGCAP ncc ON pn.MaNCC = ncc.MaNCC
WHERE pn.LoaiNhap = 'NHAP_NGOAI' AND pn.TrangThai = 'DA_GHI_SO' AND pn.TongTien > 100000000
ORDER BY pn.TongTien DESC;
GO

-- Yêu cầu 15. Tìm các đơn vị quy đổi chưa từng được sử dụng trên phiếu xuất.
SELECT v.TenVX, dv.MaDonVi, dv.TenDonVi, dv.HeSoQuyDoi
FROM DONVIQUYDOI dv
JOIN VACXIN v ON dv.MaVX = v.MaVX
WHERE NOT EXISTS (SELECT 1 FROM CHITIETPHIEUXUAT ct
                  WHERE ct.MaVX = dv.MaVX AND ct.MaDonVi = dv.MaDonVi)
ORDER BY v.TenVX;
GO

-- Yêu cầu 16. Tính tổng số lượng và tổng giá trị đã nhập từ bên ngoài (phiếu đã ghi sổ) theo từng nhà sản xuất.
SELECT n.TenNSX, n.QuocGia, SUM(ct.SoLuongCoSo) AS TongSoLuong, SUM(ct.ThanhTien) AS TongGiaTri
FROM NHASANXUAT n
JOIN VACXIN v            ON v.MaNSX = n.MaNSX
JOIN CHITIETPHIEUNHAP ct ON ct.MaVX = v.MaVX
JOIN PHIEUNHAP pn        ON ct.MaPN = pn.MaPN
WHERE pn.TrangThai = 'DA_GHI_SO' AND pn.LoaiNhap = 'NHAP_NGOAI'
GROUP BY n.TenNSX, n.QuocGia
ORDER BY TongGiaTri DESC;
GO

-- Yêu cầu 17. Tìm các nhân viên có quyền xác nhận nhưng chưa xác nhận phiếu nhập nào (phép trừ EXCEPT).
SELECT nv.MaNV, nv.HoTen
FROM NHANVIEN nv
WHERE nv.DuocXacNhan = 1
EXCEPT
SELECT nv.MaNV, nv.HoTen
FROM NHANVIEN nv
JOIN PHIEUNHAP pn ON pn.MaNVXacNhan = nv.MaNV;
GO

-- Yêu cầu 18. Tìm các vắc xin vừa được nhập theo đơn vị hộp vừa được xuất theo đơn vị hộp (phép giao INTERSECT).
SELECT v.MaVX, v.TenVX
FROM VACXIN v JOIN CHITIETPHIEUNHAP ct ON ct.MaVX = v.MaVX
WHERE ct.MaDonVi = 'HOP'
INTERSECT
SELECT v.MaVX, v.TenVX
FROM VACXIN v JOIN CHITIETPHIEUXUAT ct ON ct.MaVX = v.MaVX
WHERE ct.MaDonVi = 'HOP';
GO

-- Yêu cầu 19. Gợi ý phân công: liệt kê các cặp (kho lạnh, vắc xin) có khoảng nhiệt độ phù hợp nhưng vắc xin chưa được phân công cho kho đó (tích Đề-các CROSS JOIN).
SELECT k.MaKho, k.TenKho, v.MaVX, v.TenVX
FROM KHO k
CROSS JOIN VACXIN v
WHERE k.LoaiKho = 'KHO_LANH' AND k.TrangThaiKho = 'HOAT_DONG'
  AND k.NhietDoMin >= v.NhietDoBaoQuanMin AND k.NhietDoMax <= v.NhietDoBaoQuanMax
  AND NOT EXISTS (SELECT 1 FROM KHO_VACXIN kv WHERE kv.MaKho = k.MaKho AND kv.MaVX = v.MaVX)
ORDER BY k.MaKho, v.MaVX;
GO

-- Yêu cầu 20. Lập danh sách các chứng từ (phiếu nhập và phiếu xuất) đã bị hủy hiệu lực, kèm lý do, thời điểm hủy và người lập (phép hợp UNION ALL).
SELECT N'Phiếu nhập' AS LoaiChungTu, pn.MaPN AS MaChungTu, pn.LyDoHuy AS LyDo, pn.ThoiDiemHuy, nv.HoTen AS NguoiLap
FROM PHIEUNHAP pn JOIN NHANVIEN nv ON pn.MaNVLap = nv.MaNV
WHERE pn.TrangThai = 'HUY'
UNION ALL
SELECT N'Phiếu xuất', px.MaPX, px.LyDoHuyPhieu, px.ThoiDiemHuyPhieu, nv.HoTen
FROM PHIEUXUAT px JOIN NHANVIEN nv ON px.MaNVLap = nv.MaNV
WHERE px.TrangThai = 'HUY'
ORDER BY ThoiDiemHuy;
GO

-- ======================================================================
-- B) 10 YÊU CẦU SQL PHỨC TẠP
-- ======================================================================

-- Yêu cầu 21. Tính tỷ lệ hao hụt (lượng xuất hủy so với tổng lượng nhập từ bên ngoài và tồn đầu) theo từng vắc xin.
WITH Nhap AS (
    SELECT ct.MaVX, SUM(ct.SoLuongCoSo) AS TongNhap
    FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
    WHERE pn.TrangThai = 'DA_GHI_SO' AND pn.LoaiNhap IN ('NHAP_NGOAI', 'KHOI_TAO')
    GROUP BY ct.MaVX
), Huy AS (
    SELECT ct.MaVX, SUM(ct.SoLuongCoSo) AS TongHuy
    FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
    WHERE px.TrangThai = 'DA_GHI_SO' AND px.LoaiXuat = 'HUY_HANG'
    GROUP BY ct.MaVX
)
SELECT v.TenVX, n.TongNhap, ISNULL(h.TongHuy, 0) AS TongHuy,
       CAST(100.0 * ISNULL(h.TongHuy, 0) / NULLIF(n.TongNhap, 0) AS DECIMAL(5,2)) AS TyLeHaoHutPhanTram
FROM Nhap n
JOIN VACXIN v  ON n.MaVX = v.MaVX
LEFT JOIN Huy h ON n.MaVX = h.MaVX
ORDER BY TyLeHaoHutPhanTram DESC, v.TenVX;
GO

-- Yêu cầu 22. Kiểm tra thẻ kho: tính lũy kế biến động theo thời gian cho từng cặp kho – vắc xin và so sánh với cột tồn sau đã ghi.
SELECT tk.MaKho, v.TenVX, tk.ThoiDiem, tk.MaChungTu, tk.BienDong, tk.TonSau,
       SUM(tk.BienDong) OVER (PARTITION BY tk.MaKho, tk.MaVX ORDER BY tk.ThoiDiem, tk.MaTK
                              ROWS UNBOUNDED PRECEDING) AS LuyKe,
       CASE WHEN tk.TonSau = SUM(tk.BienDong) OVER (PARTITION BY tk.MaKho, tk.MaVX ORDER BY tk.ThoiDiem, tk.MaTK
                                                    ROWS UNBOUNDED PRECEDING)
            THEN N'Đúng' ELSE N'Sai' END AS KiemTra
FROM THEKHO tk
JOIN VACXIN v ON tk.MaVX = v.MaVX
ORDER BY tk.MaKho, v.TenVX, tk.ThoiDiem, tk.MaTK;
GO

-- Yêu cầu 23. Tìm các đơn vị nhận đã được cấp phát từ 4 loại vắc xin khác nhau trở lên, kèm số loại và tổng số lượng.
SELECT dvn.TenDVN, COUNT(DISTINCT ct.MaVX) AS SoLoaiVacXin, SUM(ct.SoLuongCoSo) AS TongSoLuong
FROM DONVINHAN dvn
JOIN PHIEUXUAT px        ON px.MaDVN = dvn.MaDVN
JOIN CHITIETPHIEUXUAT ct ON ct.MaPX  = px.MaPX
WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
GROUP BY dvn.TenDVN
HAVING COUNT(DISTINCT ct.MaVX) >= 4
ORDER BY SoLoaiVacXin DESC;
GO

-- Yêu cầu 24. Với mỗi vắc xin tại kho K01, cho biết lô còn tồn có hạn dùng sớm nhất (lô cần xuất trước theo FEFO).
WITH TonLo AS (
    SELECT ct.MaKho, ct.MaLo,
           SUM(ct.SoLuongCoSo) - ISNULL((SELECT SUM(x.SoLuongCoSo)
                                        FROM CHITIETPHIEUXUAT x JOIN PHIEUXUAT px ON x.MaPX = px.MaPX
                                        WHERE px.TrangThai = 'DA_GHI_SO'
                                          AND x.MaKho = ct.MaKho AND x.MaLo = ct.MaLo), 0) AS Ton
    FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
    WHERE pn.TrangThai = 'DA_GHI_SO' AND ct.MaKho = 'K01'
    GROUP BY ct.MaKho, ct.MaLo
), XepHang AS (
    SELECT t.MaKho, v.TenVX, l.SoLo, l.HanSuDung, t.Ton,
           ROW_NUMBER() OVER (PARTITION BY l.MaVX ORDER BY l.HanSuDung, l.MaLo) AS ThuTu
    FROM TonLo t
    JOIN LOVACXIN l ON t.MaLo = l.MaLo
    JOIN VACXIN v   ON l.MaVX = v.MaVX
    WHERE t.Ton > 0 AND l.TrangThaiSuDung = 'CHO_PHEP'
)
SELECT MaKho, TenVX, SoLo, HanSuDung, Ton
FROM XepHang
WHERE ThuTu = 1
ORDER BY HanSuDung;
GO

-- Yêu cầu 25. So sánh đơn giá cơ sở giữa các lần nhập liên tiếp của cùng một vắc xin và tính mức chênh lệch (%).
WITH GiaNhap AS (
    SELECT v.TenVX, pn.NgayTiepNhan, pn.MaPN,
           CAST(ct.DonGiaNhap / ct.HeSoQuyDoi AS DECIMAL(15,2)) AS DonGiaCoSo
    FROM CHITIETPHIEUNHAP ct
    JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
    JOIN VACXIN v     ON ct.MaVX = v.MaVX
    WHERE pn.TrangThai = 'DA_GHI_SO' AND pn.LoaiNhap IN ('NHAP_NGOAI', 'KHOI_TAO')
)
SELECT TenVX, NgayTiepNhan, MaPN, DonGiaCoSo,
       LAG(DonGiaCoSo) OVER (PARTITION BY TenVX ORDER BY NgayTiepNhan, MaPN) AS GiaLanTruoc,
       CAST(100.0 * (DonGiaCoSo - LAG(DonGiaCoSo) OVER (PARTITION BY TenVX ORDER BY NgayTiepNhan, MaPN))
            / NULLIF(LAG(DonGiaCoSo) OVER (PARTITION BY TenVX ORDER BY NgayTiepNhan, MaPN), 0)
            AS DECIMAL(6,2)) AS ChenhLechPhanTram
FROM GiaNhap
ORDER BY TenVX, NgayTiepNhan, MaPN;
GO

-- Yêu cầu 26. Tìm các kho có lần đo vượt ngưỡng nhưng chưa ghi nhận biện pháp xử lý, kèm số lần và nhiệt độ cao nhất.
SELECT k.MaKho, k.TenKho,
       COUNT(*) AS SoLanChuaXuLy,
       MAX(nk.NhietDo) AS NhietDoCaoNhat,
       MIN(nk.NgayDo) AS TuNgay
FROM KHO k
JOIN NHATKYBAOQUAN nk ON nk.MaKho = k.MaKho
WHERE (nk.NhietDo > nk.NhietDoMaxApDung OR nk.NhietDo < nk.NhietDoMinApDung)
  AND nk.BienPhapXuLy IS NULL
GROUP BY k.MaKho, k.TenKho
HAVING COUNT(*) >= 1;
GO

-- Yêu cầu 27. Tìm nhân viên đã xác nhận nhiều chứng từ nhất (cả phiếu nhập và phiếu xuất đã ghi sổ hoặc đã hủy sau ghi sổ).
SELECT TOP 1 WITH TIES nv.MaNV, nv.HoTen, nv.ChucVu, COUNT(*) AS SoChungTuDaXacNhan
FROM (SELECT MaNVXacNhan AS MaNV FROM PHIEUNHAP WHERE MaNVXacNhan IS NOT NULL
      UNION ALL
      SELECT MaNVXacNhan FROM PHIEUXUAT WHERE MaNVXacNhan IS NOT NULL) x
JOIN NHANVIEN nv ON x.MaNV = nv.MaNV
GROUP BY nv.MaNV, nv.HoTen, nv.ChucVu
ORDER BY COUNT(*) DESC;
GO

-- Yêu cầu 28. Tìm các vắc xin có tổng tồn toàn cơ sở thấp hơn tổng mức tồn tối thiểu đã đặt ở các kho.
SELECT v.MaVX, v.TenVX,
       SUM(kv.SoLuongTon) AS TongTon,
       SUM(kv.MucTonToiThieu) AS TongMucToiThieu,
       COUNT(*) AS SoKhoLuuTru
FROM VACXIN v
JOIN KHO_VACXIN kv ON kv.MaVX = v.MaVX
GROUP BY v.MaVX, v.TenVX
HAVING SUM(kv.SoLuongTon) < SUM(kv.MucTonToiThieu);
GO

-- Yêu cầu 29. Thống kê số phiếu và số lượng cấp phát theo tuần (tuần bắt đầu từ thứ Hai) để theo dõi nhu cầu.
WITH CapPhat AS (
    SELECT px.MaPX, ct.SoLuongCoSo,
           -- 01/01/1900 là thứ Hai => lùi về thứ Hai đầu tuần
           DATEADD(DAY, -(DATEDIFF(DAY, '1900-01-01', px.ThoiDiemGhiSo) % 7),
                   CAST(px.ThoiDiemGhiSo AS DATE)) AS TuanBatDau
    FROM PHIEUXUAT px
    JOIN CHITIETPHIEUXUAT ct ON px.MaPX = ct.MaPX
    WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
)
SELECT TuanBatDau, DATEADD(DAY, 6, TuanBatDau) AS TuanKetThuc,
       COUNT(DISTINCT MaPX) AS SoPhieu, SUM(SoLuongCoSo) AS TongSoLuong
FROM CapPhat
GROUP BY TuanBatDau
ORDER BY TuanBatDau;
GO

-- Yêu cầu 30. Tổng hợp giá trị nhập đã ghi sổ theo nhà cung cấp và theo tháng, có dòng tổng con cho từng nhà cung cấp và dòng tổng cộng (ROLLUP).
SELECT CASE WHEN GROUPING(ncc.TenNCC) = 1 THEN N'TỔNG CỘNG' ELSE ncc.TenNCC END AS NhaCungCap,
       CASE WHEN GROUPING(MONTH(pn.NgayTiepNhan)) = 1 AND GROUPING(ncc.TenNCC) = 0 THEN N'Cộng'
            ELSE CAST(MONTH(pn.NgayTiepNhan) AS NVARCHAR(10)) END AS Thang,
       SUM(ct.ThanhTien) AS GiaTriNhap
FROM NHACUNGCAP ncc
JOIN PHIEUNHAP pn        ON pn.MaNCC = ncc.MaNCC
JOIN CHITIETPHIEUNHAP ct ON ct.MaPN  = pn.MaPN
WHERE pn.TrangThai = 'DA_GHI_SO'
GROUP BY ROLLUP (ncc.TenNCC, MONTH(pn.NgayTiepNhan))
ORDER BY GROUPING(ncc.TenNCC), ncc.TenNCC, GROUPING(MONTH(pn.NgayTiepNhan)), MONTH(pn.NgayTiepNhan);
GO

-- ======================================================================
-- C) 10 YÊU CẦU LẬP TRÌNH T-SQL
-- ======================================================================

-- Yêu cầu 31. Viết thủ tục sp_GhiSoPhieuXuat ghi sổ phiếu cấp phát, xuất hủy hoặc trả nhà cung cấp: kiểm tra quyền, trạng thái phiếu, lô bị khóa/hết hạn (với cấp phát), tồn của từng lô tại kho và số tồn của cặp kho – vắc xin; trong một giao dịch tính đơn giá xuất theo bình quân gia quyền liên hoàn của lô, ghi thẻ kho, trừ tồn, cập nhật phiếu và ghi nhật ký.
CREATE OR ALTER PROCEDURE dbo.sp_GhiSoPhieuXuat
    @MaPX        VARCHAR(12),
    @MaNVXacNhan VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Loai VARCHAR(12), @Now DATETIME2(0) = SYSDATETIME();

    IF NOT EXISTS (SELECT 1 FROM NHANVIEN
                   WHERE MaNV = @MaNVXacNhan AND DuocXacNhan = 1 AND TrangThaiHoatDong = 1)
        THROW 50041, N'Nhân viên không có quyền xác nhận chứng từ.', 1;
    SELECT @Loai = LoaiXuat FROM PHIEUXUAT WHERE MaPX = @MaPX AND TrangThai = 'NHAP';
    IF @Loai IS NULL
        THROW 50042, N'Phiếu xuất không tồn tại hoặc không ở trạng thái nháp.', 1;
    IF NOT EXISTS (SELECT 1 FROM CHITIETPHIEUXUAT WHERE MaPX = @MaPX)
        THROW 50043, N'Phiếu xuất chưa có dòng chi tiết.', 1;
    IF @Loai = 'CAP_PHAT' AND EXISTS (
            SELECT 1 FROM CHITIETPHIEUXUAT ct JOIN LOVACXIN l ON ct.MaLo = l.MaLo
            WHERE ct.MaPX = @MaPX
              AND (l.TrangThaiSuDung = 'KHOA' OR l.HanSuDung < CAST(@Now AS DATE)))
        THROW 50044, N'Phiếu cấp phát có lô bị khóa hoặc đã hết hạn.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        -- 1. Tồn của từng lô tại kho xuất phải đủ
        IF EXISTS (
            SELECT 1
            FROM (SELECT MaKho, MaLo, SUM(SoLuongCoSo) AS Can
                  FROM CHITIETPHIEUXUAT WHERE MaPX = @MaPX GROUP BY MaKho, MaLo) c
            WHERE c.Can > (SELECT ISNULL(SUM(ct.SoLuongCoSo), 0)
                           FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
                           WHERE pn.TrangThai = 'DA_GHI_SO' AND ct.MaKho = c.MaKho AND ct.MaLo = c.MaLo)
                        - (SELECT ISNULL(SUM(ct.SoLuongCoSo), 0)
                           FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
                           WHERE px.TrangThai = 'DA_GHI_SO' AND ct.MaKho = c.MaKho AND ct.MaLo = c.MaLo))
            THROW 50045, N'Tồn của lô tại kho xuất không đủ.', 1;
        -- 2. Số tồn của cặp kho – vắc xin phải đủ (khóa dòng để tránh xuất trùng)
        IF EXISTS (
            SELECT 1
            FROM (SELECT MaKho, MaVX, SUM(SoLuongCoSo) AS Can
                  FROM CHITIETPHIEUXUAT WHERE MaPX = @MaPX GROUP BY MaKho, MaVX) c
            JOIN KHO_VACXIN kv WITH (UPDLOCK, HOLDLOCK) ON kv.MaKho = c.MaKho AND kv.MaVX = c.MaVX
            WHERE c.Can > kv.SoLuongTon)
            THROW 50046, N'Số lượng tồn của kho không đủ để xuất.', 1;

        -- 3. Đơn giá xuất = giá trị tồn của lô ÷ lượng tồn của lô (bình quân gia quyền liên hoàn) × hệ số
        WITH GiaTriLo AS (
            SELECT MaLo, SUM(SL) AS SoLuong, SUM(GT) AS GiaTri
            FROM (SELECT ct.MaLo, ct.SoLuongCoSo AS SL, ct.ThanhTien AS GT
                  FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
                  WHERE pn.TrangThai = 'DA_GHI_SO'
                  UNION ALL
                  SELECT ct.MaLo, -ct.SoLuongCoSo, -ct.ThanhTien
                  FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
                  WHERE px.TrangThai = 'DA_GHI_SO') t
            GROUP BY MaLo
        )
        UPDATE ct
        SET DonGiaXuat = ROUND(g.GiaTri / g.SoLuong * ct.HeSoQuyDoi, 4)
        FROM CHITIETPHIEUXUAT ct
        JOIN GiaTriLo g ON g.MaLo = ct.MaLo
        WHERE ct.MaPX = @MaPX;

        -- 4. Thẻ kho và số tồn của cặp kho – vắc xin
        INSERT INTO THEKHO (MaKho, MaVX, ThoiDiem, LoaiChungTu, MaChungTu, SoDong, BienDong, TonSau)
        SELECT ct.MaKho, ct.MaVX, @Now, 'PX', ct.MaPX, ct.SoDong, -ct.SoLuongCoSo,
               kv.SoLuongTon - SUM(ct.SoLuongCoSo) OVER (PARTITION BY ct.MaKho, ct.MaVX
                                                        ORDER BY ct.SoDong ROWS UNBOUNDED PRECEDING)
        FROM CHITIETPHIEUXUAT ct
        JOIN KHO_VACXIN kv ON kv.MaKho = ct.MaKho AND kv.MaVX = ct.MaVX
        WHERE ct.MaPX = @MaPX;

        UPDATE kv
        SET kv.SoLuongTon = kv.SoLuongTon - t.Tong, kv.NgayCapNhat = @Now
        FROM KHO_VACXIN kv
        JOIN (SELECT MaKho, MaVX, SUM(SoLuongCoSo) AS Tong
              FROM CHITIETPHIEUXUAT WHERE MaPX = @MaPX GROUP BY MaKho, MaVX) t
          ON kv.MaKho = t.MaKho AND kv.MaVX = t.MaVX;

        -- 5. Cập nhật phiếu và nhật ký
        UPDATE PHIEUXUAT
        SET TrangThai = 'DA_GHI_SO', MaNVXacNhan = @MaNVXacNhan, ThoiDiemGhiSo = @Now,
            TongTien = (SELECT SUM(ThanhTien) FROM CHITIETPHIEUXUAT WHERE MaPX = @MaPX)
        WHERE MaPX = @MaPX;

        INSERT INTO NHATKYTHAOTAC (MaNV, ThoiDiem, HanhDong, LoaiDoiTuong, MaDoiTuong, NoiDungTruoc, NoiDungSau)
        VALUES (@MaNVXacNhan, @Now, 'GHI_SO', 'PHIEUXUAT', @MaPX,
                N'{"TrangThai":"NHAP"}', N'{"TrangThai":"DA_GHI_SO"}');
        COMMIT TRANSACTION;
        PRINT N'Đã ghi sổ phiếu xuất ' + @MaPX;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
-- Sử dụng: ghi sổ phiếu cấp phát nháp PX007, xem đơn giá xuất vừa tính và số tồn sau khi xuất
EXEC dbo.sp_GhiSoPhieuXuat @MaPX = 'PX007', @MaNVXacNhan = 'NV04';
SELECT SoDong, MaLo, SoLuongXuat, DonGiaXuat, ThanhTien FROM CHITIETPHIEUXUAT WHERE MaPX = 'PX007';
SELECT MaKho, MaVX, SoLuongTon FROM KHO_VACXIN WHERE MaKho = 'K01' AND MaVX IN ('VX01', 'VX08');
GO

-- Yêu cầu 32. Viết thủ tục sp_HuyPhieuNhap hủy hiệu lực một phiếu nhập: phiếu nháp thì chỉ đổi trạng thái; phiếu đã ghi sổ thì kiểm tra tồn của từng lô tại kho và số tồn của cặp kho – vắc xin còn đủ để hoàn tác (hàng chưa bị xuất), sau đó trừ tồn, ghi thẻ kho âm, cập nhật lý do hủy và ghi nhật ký trong một giao dịch.
CREATE OR ALTER PROCEDURE dbo.sp_HuyPhieuNhap
    @MaPN VARCHAR(12),
    @MaNV VARCHAR(10),
    @LyDo NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @TrangThai VARCHAR(10), @Now DATETIME2(0) = SYSDATETIME();

    IF NOT EXISTS (SELECT 1 FROM NHANVIEN WHERE MaNV = @MaNV AND DuocXacNhan = 1 AND TrangThaiHoatDong = 1)
        THROW 50051, N'Nhân viên không có quyền hủy chứng từ.', 1;
    IF @LyDo IS NULL OR LTRIM(RTRIM(@LyDo)) = N''
        THROW 50052, N'Phải ghi lý do hủy phiếu.', 1;
    SELECT @TrangThai = TrangThai FROM PHIEUNHAP WHERE MaPN = @MaPN;
    IF @TrangThai IS NULL
        THROW 50053, N'Phiếu nhập không tồn tại.', 1;
    IF @TrangThai = 'HUY'
        THROW 50054, N'Phiếu nhập đã bị hủy trước đó.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        IF @TrangThai = 'DA_GHI_SO'
        BEGIN
            -- Hàng của phiếu phải còn nguyên trong kho: tồn lô tại kho >= lượng nhập của phiếu
            IF EXISTS (
                SELECT 1
                FROM (SELECT MaKho, MaLo, SUM(SoLuongCoSo) AS Tong
                      FROM CHITIETPHIEUNHAP WHERE MaPN = @MaPN GROUP BY MaKho, MaLo) p
                WHERE p.Tong > (SELECT ISNULL(SUM(ct.SoLuongCoSo), 0)
                                FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
                                WHERE pn.TrangThai = 'DA_GHI_SO' AND ct.MaKho = p.MaKho AND ct.MaLo = p.MaLo)
                             - (SELECT ISNULL(SUM(ct.SoLuongCoSo), 0)
                                FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
                                WHERE px.TrangThai = 'DA_GHI_SO' AND ct.MaKho = p.MaKho AND ct.MaLo = p.MaLo))
                THROW 50055, N'Hàng của phiếu nhập đã được xuất một phần, không thể hủy.', 1;
            IF EXISTS (SELECT 1
                       FROM (SELECT MaKho, MaVX, SUM(SoLuongCoSo) AS Tong
                             FROM CHITIETPHIEUNHAP WHERE MaPN = @MaPN GROUP BY MaKho, MaVX) t
                       JOIN KHO_VACXIN kv WITH (UPDLOCK, HOLDLOCK) ON kv.MaKho = t.MaKho AND kv.MaVX = t.MaVX
                       WHERE kv.SoLuongTon < t.Tong)
                THROW 50056, N'Số tồn hiện tại không đủ để hoàn tác phiếu nhập.', 1;

            INSERT INTO THEKHO (MaKho, MaVX, ThoiDiem, LoaiChungTu, MaChungTu, SoDong, BienDong, TonSau)
            SELECT ct.MaKho, ct.MaVX, @Now, 'PN', ct.MaPN, ct.SoDong, -ct.SoLuongCoSo,
                   kv.SoLuongTon - SUM(ct.SoLuongCoSo) OVER (PARTITION BY ct.MaKho, ct.MaVX
                                                            ORDER BY ct.SoDong ROWS UNBOUNDED PRECEDING)
            FROM CHITIETPHIEUNHAP ct
            JOIN KHO_VACXIN kv ON kv.MaKho = ct.MaKho AND kv.MaVX = ct.MaVX
            WHERE ct.MaPN = @MaPN;

            UPDATE kv
            SET kv.SoLuongTon = kv.SoLuongTon - t.Tong, kv.NgayCapNhat = @Now
            FROM KHO_VACXIN kv
            JOIN (SELECT MaKho, MaVX, SUM(SoLuongCoSo) AS Tong
                  FROM CHITIETPHIEUNHAP WHERE MaPN = @MaPN GROUP BY MaKho, MaVX) t
              ON kv.MaKho = t.MaKho AND kv.MaVX = t.MaVX;
        END

        UPDATE PHIEUNHAP
        SET TrangThai = 'HUY', LyDoHuy = @LyDo, ThoiDiemHuy = @Now
        WHERE MaPN = @MaPN;

        INSERT INTO NHATKYTHAOTAC (MaNV, ThoiDiem, HanhDong, LoaiDoiTuong, MaDoiTuong, NoiDungTruoc, NoiDungSau, LyDo)
        VALUES (@MaNV, @Now, 'HUY', 'PHIEUNHAP', @MaPN,
                N'{"TrangThai":"' + @TrangThai + N'"}', N'{"TrangThai":"HUY"}', @LyDo);
        COMMIT TRANSACTION;
        PRINT N'Đã hủy phiếu nhập ' + @MaPN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
-- Sử dụng: hủy phiếu PN007 (nếu PN007 đã được ghi sổ bằng sp_GhiSoPhieuNhap thì số tồn được hoàn tác)
EXEC dbo.sp_HuyPhieuNhap @MaPN = 'PN007', @MaNV = 'NV01', @LyDo = N'Nhà cung cấp giao sai quy cách';
-- Trường hợp bị từ chối vì lô Hexaxim X3B204 của PN001 đã được cấp phát hết:
-- EXEC dbo.sp_HuyPhieuNhap @MaPN = 'PN001', @MaNV = 'NV01', @LyDo = N'Thử hủy';
GO

-- Yêu cầu 33. Viết hàm fn_MucCanhBaoHan trả về mức cảnh báo hạn dùng của một lô tại một ngày (Lô bị khóa, Đã hết hạn, Dưới 30 ngày, Từ 30 đến 90 ngày, Trên 90 ngày); dùng hàm để phân loại các lô.
CREATE OR ALTER FUNCTION dbo.fn_MucCanhBaoHan (@MaLo VARCHAR(12), @Ngay DATE)
RETURNS NVARCHAR(30)
AS
BEGIN
    DECLARE @HSD DATE, @TrangThai VARCHAR(10), @SoNgay INT, @KQ NVARCHAR(30);
    SELECT @HSD = HanSuDung, @TrangThai = TrangThaiSuDung FROM LOVACXIN WHERE MaLo = @MaLo;
    IF @HSD IS NULL RETURN NULL;

    SET @SoNgay = DATEDIFF(DAY, @Ngay, @HSD);
    SET @KQ = CASE
                  WHEN @TrangThai = 'KHOA' THEN N'Lô bị khóa'
                  WHEN @SoNgay < 0         THEN N'Đã hết hạn'
                  WHEN @SoNgay < 30        THEN N'Dưới 30 ngày'
                  WHEN @SoNgay <= 90       THEN N'Từ 30 đến 90 ngày'
                  ELSE N'Trên 90 ngày'
              END;
    RETURN @KQ;
END;
GO
-- Sử dụng: phân loại các lô tại ngày 30/11/2026
SELECT l.MaLo, l.SoLo, v.TenVX, l.HanSuDung,
       DATEDIFF(DAY, '2026-11-30', l.HanSuDung) AS SoNgayConHan,
       dbo.fn_MucCanhBaoHan(l.MaLo, '2026-11-30') AS MucCanhBao
FROM LOVACXIN l JOIN VACXIN v ON l.MaVX = v.MaVX
ORDER BY l.HanSuDung;
GO

-- Yêu cầu 34. Viết trigger trg_CTPX_KiemTra trên bảng CHITIETPHIEUXUAT: chỉ cho thêm, sửa dòng khi phiếu còn nháp; phiếu cấp phát không được dùng lô bị khóa hoặc hết hạn; tổng lượng các dòng của phiếu lấy từ một lô tại một kho không vượt tồn đã ghi sổ của lô tại kho đó.
CREATE OR ALTER TRIGGER dbo.trg_CTPX_KiemTra
ON CHITIETPHIEUXUAT
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i JOIN PHIEUXUAT px ON i.MaPX = px.MaPX
               WHERE px.TrangThai <> 'NHAP')
    BEGIN
        RAISERROR (N'Chỉ được thêm, sửa dòng của phiếu xuất đang ở trạng thái nháp.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM inserted i
               JOIN PHIEUXUAT px ON i.MaPX = px.MaPX
               JOIN LOVACXIN l   ON i.MaLo = l.MaLo
               WHERE px.LoaiXuat = 'CAP_PHAT'
                 AND (l.TrangThaiSuDung = 'KHOA' OR l.HanSuDung < px.NgayLap))
    BEGIN
        RAISERROR (N'Không được cấp phát lô bị khóa hoặc đã hết hạn.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    IF EXISTS (SELECT 1
               FROM (SELECT ct.MaPX, ct.MaKho, ct.MaLo, SUM(ct.SoLuongCoSo) AS Can
                     FROM CHITIETPHIEUXUAT ct
                     WHERE ct.MaPX IN (SELECT MaPX FROM inserted)
                     GROUP BY ct.MaPX, ct.MaKho, ct.MaLo) c
               WHERE c.Can > (SELECT ISNULL(SUM(n.SoLuongCoSo), 0)
                              FROM CHITIETPHIEUNHAP n JOIN PHIEUNHAP pn ON n.MaPN = pn.MaPN
                              WHERE pn.TrangThai = 'DA_GHI_SO' AND n.MaKho = c.MaKho AND n.MaLo = c.MaLo)
                           - (SELECT ISNULL(SUM(x.SoLuongCoSo), 0)
                              FROM CHITIETPHIEUXUAT x JOIN PHIEUXUAT px ON x.MaPX = px.MaPX
                              WHERE px.TrangThai = 'DA_GHI_SO' AND x.MaKho = c.MaKho AND x.MaLo = c.MaLo))
    BEGIN
        RAISERROR (N'Lượng xuất vượt tồn của lô tại kho.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
-- Kiểm tra (bỏ chú thích để chạy, sẽ bị từ chối vì lô LO12 đang bị khóa):
-- INSERT INTO CHITIETPHIEUXUAT (MaPX, SoDong, MaLo, MaVX, MaDonVi, MaKho,
--                               SoLuongXuat, HeSoQuyDoi, SoLuongCoSo, DonGiaXuat)
-- VALUES ('PX007', 3, 'LO12', 'VX05', 'BT', 'K01', 2, 1, 2, 630000);

-- Yêu cầu 35. Viết hàm trả về bảng fn_TonTheoKho cho biết các loại vắc xin của một kho kèm số lượng tồn, tình trạng (Hết hàng, Dưới mức tối thiểu, Vượt mức tối đa, Bình thường) và số lượng cần bổ sung.
CREATE OR ALTER FUNCTION dbo.fn_TonTheoKho (@MaKho VARCHAR(10))
RETURNS TABLE
AS
RETURN (
    SELECT v.MaVX, v.TenVX, v.DonViCoSo, kv.SoLuongTon, kv.MucTonToiThieu, kv.MucTonToiDa,
           CASE WHEN kv.SoLuongTon = 0 THEN N'Hết hàng'
                WHEN kv.SoLuongTon < kv.MucTonToiThieu THEN N'Dưới mức tối thiểu'
                WHEN kv.MucTonToiDa IS NOT NULL AND kv.SoLuongTon > kv.MucTonToiDa THEN N'Vượt mức tối đa'
                ELSE N'Bình thường' END AS TinhTrang,
           CASE WHEN kv.SoLuongTon < kv.MucTonToiThieu
                THEN kv.MucTonToiThieu - kv.SoLuongTon ELSE 0 END AS CanBoSung
    FROM KHO_VACXIN kv
    JOIN VACXIN v ON kv.MaVX = v.MaVX
    WHERE kv.MaKho = @MaKho
);
GO
-- Sử dụng
SELECT * FROM dbo.fn_TonTheoKho('K02') ORDER BY CanBoSung DESC, TenVX;
GO

-- Yêu cầu 36. Viết thủ tục sp_ThongKeCapPhat thống kê cấp phát trong một tháng theo đơn vị nhận và vắc xin; trả về tổng số lượng và tổng giá trị qua tham số OUTPUT.
CREATE OR ALTER PROCEDURE dbo.sp_ThongKeCapPhat
    @Thang      INT,
    @Nam        INT,
    @TongLieu   BIGINT        OUTPUT,
    @TongGiaTri DECIMAL(18,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Thang NOT BETWEEN 1 AND 12
        THROW 50061, N'Tháng không hợp lệ.', 1;
    DECLARE @Tu DATE = DATEFROMPARTS(@Nam, @Thang, 1);
    DECLARE @Den DATE = DATEADD(MONTH, 1, @Tu);

    SELECT dvn.TenDVN, v.TenVX, SUM(ct.SoLuongCoSo) AS SoLuong, SUM(ct.ThanhTien) AS GiaTri
    FROM PHIEUXUAT px
    JOIN DONVINHAN dvn       ON px.MaDVN = dvn.MaDVN
    JOIN CHITIETPHIEUXUAT ct ON ct.MaPX  = px.MaPX
    JOIN VACXIN v            ON ct.MaVX  = v.MaVX
    WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
      AND px.ThoiDiemGhiSo >= @Tu AND px.ThoiDiemGhiSo < @Den
    GROUP BY dvn.TenDVN, v.TenVX
    ORDER BY dvn.TenDVN, SoLuong DESC;

    SELECT @TongLieu = ISNULL(SUM(ct.SoLuongCoSo), 0), @TongGiaTri = ISNULL(SUM(ct.ThanhTien), 0)
    FROM PHIEUXUAT px JOIN CHITIETPHIEUXUAT ct ON ct.MaPX = px.MaPX
    WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
      AND px.ThoiDiemGhiSo >= @Tu AND px.ThoiDiemGhiSo < @Den;
END;
GO
-- Sử dụng
DECLARE @SL BIGINT, @GT DECIMAL(18,2);
EXEC dbo.sp_ThongKeCapPhat @Thang = 11, @Nam = 2026, @TongLieu = @SL OUTPUT, @TongGiaTri = @GT OUTPUT;
PRINT CONCAT(N'Tháng 11/2026 cấp phát ', @SL, N' đơn vị, giá trị ', FORMAT(@GT, 'N0'), N' đồng.');
GO

-- Yêu cầu 37. Viết thủ tục sp_InPhieuXuat dùng con trỏ in nội dung một phiếu xuất dạng văn bản: thông tin chung, từng dòng hàng và tổng tiền.
CREATE OR ALTER PROCEDURE dbo.sp_InPhieuXuat
    @MaPX VARCHAR(12)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Loai VARCHAR(12), @Ngay DATE, @NoiNhan NVARCHAR(150), @NguoiLap NVARCHAR(100), @TrangThai VARCHAR(10);
    SELECT @Loai = px.LoaiXuat, @Ngay = px.NgayLap, @TrangThai = px.TrangThai,
           @NoiNhan = COALESCE(dvn.TenDVN, ncc.TenNCC, px.NguoiNhan), @NguoiLap = nv.HoTen
    FROM PHIEUXUAT px
    JOIN NHANVIEN nv       ON px.MaNVLap   = nv.MaNV
    LEFT JOIN DONVINHAN dvn ON px.MaDVN = dvn.MaDVN
    LEFT JOIN NHACUNGCAP ncc ON px.MaNCC = ncc.MaNCC
    WHERE px.MaPX = @MaPX;
    IF @Loai IS NULL
        THROW 50071, N'Phiếu xuất không tồn tại.', 1;

    PRINT N'PHIẾU XUẤT KHO SỐ ' + @MaPX + N' – Loại: ' + @Loai + N' – Trạng thái: ' + @TrangThai;
    PRINT N'Ngày lập: ' + CONVERT(VARCHAR(10), @Ngay, 103) + N'   Nơi nhận: ' + @NoiNhan + N'   Người lập: ' + @NguoiLap;
    PRINT REPLICATE(N'-', 90);

    DECLARE @SoDong INT, @TenVX NVARCHAR(150), @SoLo VARCHAR(30), @DonVi NVARCHAR(50),
            @SL DECIMAL(12,2), @Gia DECIMAL(15,2), @TT DECIMAL(28,4), @Tong DECIMAL(28,4) = 0;
    DECLARE curDong CURSOR LOCAL FAST_FORWARD FOR
        SELECT ct.SoDong, v.TenVX, l.SoLo, dv.TenDonVi, ct.SoLuongXuat, ct.DonGiaXuat, ct.ThanhTien
        FROM CHITIETPHIEUXUAT ct
        JOIN VACXIN v       ON ct.MaVX = v.MaVX
        JOIN LOVACXIN l     ON ct.MaLo = l.MaLo
        JOIN DONVIQUYDOI dv ON ct.MaVX = dv.MaVX AND ct.MaDonVi = dv.MaDonVi
        WHERE ct.MaPX = @MaPX
        ORDER BY ct.SoDong;
    OPEN curDong;
    FETCH NEXT FROM curDong INTO @SoDong, @TenVX, @SoLo, @DonVi, @SL, @Gia, @TT;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        PRINT CONCAT(@SoDong, N'. ', @TenVX, N' – lô ', @SoLo, N': ', FORMAT(@SL, 'N0'), N' ', @DonVi,
                     N' × ', FORMAT(@Gia, 'N0'), N' = ', FORMAT(@TT, 'N0'), N' đồng');
        SET @Tong += @TT;
        FETCH NEXT FROM curDong INTO @SoDong, @TenVX, @SoLo, @DonVi, @SL, @Gia, @TT;
    END
    CLOSE curDong;
    DEALLOCATE curDong;
    PRINT REPLICATE(N'-', 90);
    PRINT N'TỔNG CỘNG: ' + FORMAT(@Tong, 'N0') + N' đồng';
END;
GO
-- Sử dụng
EXEC dbo.sp_InPhieuXuat @MaPX = 'PX003';
GO

-- Yêu cầu 38. Viết trigger trg_CTPX_TongTien tự động tính lại tổng tiền của phiếu xuất mỗi khi thêm, sửa hoặc xóa dòng chi tiết xuất.
CREATE OR ALTER TRIGGER dbo.trg_CTPX_TongTien
ON CHITIETPHIEUXUAT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE px
    SET TongTien = ISNULL((SELECT SUM(ct.ThanhTien) FROM CHITIETPHIEUXUAT ct WHERE ct.MaPX = px.MaPX), 0)
    FROM PHIEUXUAT px
    WHERE px.MaPX IN (SELECT MaPX FROM inserted UNION SELECT MaPX FROM deleted);
END;
GO
-- Kiểm tra: sửa số lượng dòng 2 của phiếu nháp PX007 (nếu PX007 chưa ghi sổ), tổng tiền thay đổi theo
-- UPDATE CHITIETPHIEUXUAT SET SoLuongXuat = 5, SoLuongCoSo = 5 WHERE MaPX = 'PX007' AND SoDong = 2;
-- SELECT MaPX, TongTien FROM PHIEUXUAT WHERE MaPX = 'PX007';

-- Yêu cầu 39. Viết hàm fn_GiaTriTonKho tính giá trị hàng tồn của một kho: với mỗi lô còn tồn tại kho, lấy lượng tồn nhân đơn giá cơ sở bình quân hiện tại của lô; dùng hàm để lập bảng giá trị tồn của các kho.
CREATE OR ALTER FUNCTION dbo.fn_GiaTriTonKho (@MaKho VARCHAR(10))
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @GiaTri DECIMAL(18,2);
    SELECT @GiaTri = SUM(k.Ton * g.GiaTri / g.SoLuong)
    FROM (SELECT MaLo, SUM(SL) AS Ton                       -- tồn của lô tại kho
          FROM (SELECT ct.MaLo, ct.SoLuongCoSo AS SL
                FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
                WHERE pn.TrangThai = 'DA_GHI_SO' AND ct.MaKho = @MaKho
                UNION ALL
                SELECT ct.MaLo, -ct.SoLuongCoSo
                FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
                WHERE px.TrangThai = 'DA_GHI_SO' AND ct.MaKho = @MaKho) a
          GROUP BY MaLo) k
    JOIN (SELECT MaLo, SUM(SL) AS SoLuong, SUM(GT) AS GiaTri  -- giá trị tồn của lô toàn cơ sở
          FROM (SELECT ct.MaLo, ct.SoLuongCoSo AS SL, ct.ThanhTien AS GT
                FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
                WHERE pn.TrangThai = 'DA_GHI_SO'
                UNION ALL
                SELECT ct.MaLo, -ct.SoLuongCoSo, -ct.ThanhTien
                FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
                WHERE px.TrangThai = 'DA_GHI_SO') b
          GROUP BY MaLo) g ON g.MaLo = k.MaLo
    WHERE k.Ton > 0 AND g.SoLuong > 0;
    RETURN ISNULL(@GiaTri, 0);
END;
GO
-- Sử dụng
SELECT MaKho, TenKho, dbo.fn_GiaTriTonKho(MaKho) AS GiaTriTon
FROM KHO
ORDER BY GiaTriTon DESC;
GO

-- Yêu cầu 40. Viết thủ tục sp_DoiChieuTonKho đối chiếu số lượng tồn lưu trong KHO_VACXIN với số tồn tính từ chứng từ đã ghi sổ; liệt kê các cặp kho – vắc xin bị lệch và nếu @SuaSai = 1 thì cập nhật lại số tồn, ghi nhật ký (dùng bảng tạm và TRY…CATCH).
CREATE OR ALTER PROCEDURE dbo.sp_DoiChieuTonKho
    @SuaSai BIT = 0,
    @MaNV   VARCHAR(10) = 'NV01'
AS
BEGIN
    SET NOCOUNT ON;
    IF OBJECT_ID('tempdb..#ChungTu') IS NOT NULL DROP TABLE #ChungTu;

    SELECT MaKho, MaVX, SUM(SL) AS TonChungTu
    INTO #ChungTu
    FROM (SELECT ct.MaKho, ct.MaVX, ct.SoLuongCoSo AS SL
          FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
          WHERE pn.TrangThai = 'DA_GHI_SO'
          UNION ALL
          SELECT ct.MaKho, ct.MaVX, -ct.SoLuongCoSo
          FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
          WHERE px.TrangThai = 'DA_GHI_SO') t
    GROUP BY MaKho, MaVX;

    SELECT kv.MaKho, kv.MaVX, kv.SoLuongTon AS TonLuuTru, ISNULL(c.TonChungTu, 0) AS TonChungTu,
           kv.SoLuongTon - ISNULL(c.TonChungTu, 0) AS ChenhLech
    FROM KHO_VACXIN kv
    LEFT JOIN #ChungTu c ON kv.MaKho = c.MaKho AND kv.MaVX = c.MaVX
    WHERE kv.SoLuongTon <> ISNULL(c.TonChungTu, 0);

    IF @@ROWCOUNT = 0
    BEGIN
        PRINT N'Số tồn lưu trữ khớp với chứng từ ở tất cả các kho.';
        RETURN;
    END

    IF @SuaSai = 1
    BEGIN
        BEGIN TRY
            BEGIN TRANSACTION;
            INSERT INTO NHATKYTHAOTAC (MaNV, HanhDong, LoaiDoiTuong, MaDoiTuong, KhoaChiTiet, NoiDungTruoc, NoiDungSau, LyDo)
            SELECT @MaNV, 'DIEU_CHINH_TON', 'KHO_VACXIN', kv.MaKho, CONCAT(kv.MaKho, '-', kv.MaVX),
                   CONCAT(N'{"SoLuongTon":', kv.SoLuongTon, N'}'),
                   CONCAT(N'{"SoLuongTon":', ISNULL(c.TonChungTu, 0), N'}'),
                   N'Đối chiếu với chứng từ đã ghi sổ'
            FROM KHO_VACXIN kv LEFT JOIN #ChungTu c ON kv.MaKho = c.MaKho AND kv.MaVX = c.MaVX
            WHERE kv.SoLuongTon <> ISNULL(c.TonChungTu, 0);

            UPDATE kv
            SET kv.SoLuongTon = ISNULL(c.TonChungTu, 0), kv.NgayCapNhat = SYSDATETIME()
            FROM KHO_VACXIN kv LEFT JOIN #ChungTu c ON kv.MaKho = c.MaKho AND kv.MaVX = c.MaVX
            WHERE kv.SoLuongTon <> ISNULL(c.TonChungTu, 0);
            COMMIT TRANSACTION;
            PRINT N'Đã cập nhật lại số tồn theo chứng từ.';
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
            THROW;
        END CATCH
    END
END;
GO
-- Sử dụng: chỉ đối chiếu, không sửa
EXEC dbo.sp_DoiChieuTonKho @SuaSai = 0;
GO
