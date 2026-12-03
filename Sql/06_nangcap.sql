/* ==========================================================================
   06_nangcap.sql – NÂNG CẤP CSDL ĐANG DÙNG THEO QUY TRÌNH KHO THỰC TẾ
   Căn cứ: các quy trình Khoa Dược – TTYT Hoàng Mai
     QT.KD.15 Kiểm nhập thuốc             -> kết quả kiểm nhập từng dòng
     QT.KD.06 Giám sát kho (sổ quản lý)   -> thẻ kho có lô, hạn dùng
     QT.KD.02 Hoàn trả thuốc              -> phiếu nhập hoàn trả
     QT.KD.01 Biệt trữ thuốc              -> phiếu xuất trả nhà cung cấp
   Cài mới bằng 01..05 đã có sẵn các thay đổi này; tệp này dùng để nâng cấp CSDL
   tạo từ bản cũ và thêm ví dụ nghiệp vụ. Chạy SAU 01..05, không xóa dữ liệu cũ,
   chạy lại nhiều lần được.
   ========================================================================== */
USE QLNhapXuatVacXin;
GO

/* ---------- 0. Gỡ phần kiểm kê nếu đã chạy bản 06 cũ ---------- */
-- Bản cũ có bảng KIEMKE, thủ tục sp_ChotKiemKe và phiếu loại DIEU_CHINH sinh ra khi chốt.
-- Phiếu điều chỉnh đã ghi sổ được hủy (hoàn lại tồn) rồi xóa hẳn, để loại DIEU_CHINH không còn trong CSDL.
IF OBJECT_ID('dbo.sp_ChotKiemKe') IS NOT NULL DROP PROCEDURE dbo.sp_ChotKiemKe;
IF OBJECT_ID('CHITIETKIEMKE') IS NOT NULL DROP TABLE CHITIETKIEMKE;
IF OBJECT_ID('KIEMKE') IS NOT NULL DROP TABLE KIEMKE;
GO
IF EXISTS (SELECT 1 FROM PHIEUXUAT WHERE LoaiXuat = 'DIEU_CHINH')
   OR EXISTS (SELECT 1 FROM PHIEUNHAP WHERE LoaiNhap = 'DIEU_CHINH')
BEGIN
    DECLARE @nv VARCHAR(10) = (SELECT TOP 1 MaNV FROM NHANVIEN
                               WHERE DuocXacNhan = 1 AND TrangThaiHoatDong = 1 ORDER BY MaNV);
    DECLARE @ma VARCHAR(12);

    -- Hủy phiếu xuất điều chỉnh trước (trả lại tồn), sau đó mới hủy phiếu nhập điều chỉnh
    DECLARE cx CURSOR LOCAL FAST_FORWARD FOR
        SELECT MaPX FROM PHIEUXUAT WHERE LoaiXuat = 'DIEU_CHINH' AND TrangThai <> 'HUY';
    OPEN cx; FETCH NEXT FROM cx INTO @ma;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC dbo.sp_HuyPhieuXuat @MaPX = @ma, @MaNV = @nv, @LyDo = N'Bỏ chức năng kiểm kê';
        FETCH NEXT FROM cx INTO @ma;
    END
    CLOSE cx; DEALLOCATE cx;

    DECLARE cn CURSOR LOCAL FAST_FORWARD FOR
        SELECT MaPN FROM PHIEUNHAP WHERE LoaiNhap = 'DIEU_CHINH' AND TrangThai <> 'HUY';
    OPEN cn; FETCH NEXT FROM cn INTO @ma;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC dbo.sp_HuyPhieuNhap @MaPN = @ma, @MaNV = @nv, @LyDo = N'Bỏ chức năng kiểm kê';
        FETCH NEXT FROM cn INTO @ma;
    END
    CLOSE cn; DEALLOCATE cn;

    -- Xóa hẳn các phiếu điều chỉnh đã hủy (cặp dòng thẻ kho trừ rồi cộng lại nên bỏ cả hai)
    DISABLE TRIGGER ALL ON CHITIETPHIEUXUAT;
    DISABLE TRIGGER ALL ON CHITIETPHIEUNHAP;
    DELETE FROM THEKHO WHERE LoaiChungTu = 'PX'
        AND MaChungTu IN (SELECT MaPX FROM PHIEUXUAT WHERE LoaiXuat = 'DIEU_CHINH');
    DELETE FROM THEKHO WHERE LoaiChungTu = 'PN'
        AND MaChungTu IN (SELECT MaPN FROM PHIEUNHAP WHERE LoaiNhap = 'DIEU_CHINH');
    DELETE FROM NHATKYTHAOTAC WHERE LoaiDoiTuong = 'PHIEUXUAT'
        AND MaDoiTuong IN (SELECT MaPX FROM PHIEUXUAT WHERE LoaiXuat = 'DIEU_CHINH');
    DELETE FROM NHATKYTHAOTAC WHERE LoaiDoiTuong = 'PHIEUNHAP'
        AND MaDoiTuong IN (SELECT MaPN FROM PHIEUNHAP WHERE LoaiNhap = 'DIEU_CHINH');
    DELETE ct FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT p ON p.MaPX = ct.MaPX WHERE p.LoaiXuat = 'DIEU_CHINH';
    DELETE ct FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP p ON p.MaPN = ct.MaPN WHERE p.LoaiNhap = 'DIEU_CHINH';
    DELETE FROM PHIEUXUAT WHERE LoaiXuat = 'DIEU_CHINH';
    DELETE FROM PHIEUNHAP WHERE LoaiNhap = 'DIEU_CHINH';
    ENABLE TRIGGER ALL ON CHITIETPHIEUXUAT;
    ENABLE TRIGGER ALL ON CHITIETPHIEUNHAP;
    PRINT N'Đã gỡ các phiếu điều chỉnh kiểm kê của bản 06 cũ';
END
DELETE FROM NHATKYTHAOTAC WHERE LoaiDoiTuong = 'KIEMKE' OR HanhDong = 'CHOT_KIEM_KE';
GO

/* ---------- 1. Loại phiếu mới và đối tác tương ứng ---------- */
-- Phiếu nhập: thêm HOAN_TRA (phòng tiêm trả lại)
IF COL_LENGTH('PHIEUNHAP', 'MaDVN') IS NULL
    ALTER TABLE PHIEUNHAP ADD MaDVN VARCHAR(10) NULL CONSTRAINT FK_PN_DVN REFERENCES DONVINHAN(MaDVN);
GO
ALTER TABLE PHIEUNHAP DROP CONSTRAINT CK_PN_Loai;
ALTER TABLE PHIEUNHAP ADD CONSTRAINT CK_PN_Loai
    CHECK (LoaiNhap IN ('NHAP_NGOAI', 'KHOI_TAO', 'HOAN_TRA'));
IF OBJECT_ID('CK_PN_DVN') IS NULL
    ALTER TABLE PHIEUNHAP ADD CONSTRAINT CK_PN_DVN CHECK (LoaiNhap <> 'HOAN_TRA' OR MaDVN IS NOT NULL);
GO

-- Phiếu xuất: thêm TRA_NCC (trả nhà cung cấp)
IF COL_LENGTH('PHIEUXUAT', 'MaNCC') IS NULL
    ALTER TABLE PHIEUXUAT ADD MaNCC VARCHAR(10) NULL CONSTRAINT FK_PX_NCC REFERENCES NHACUNGCAP(MaNCC);
GO
ALTER TABLE PHIEUXUAT DROP CONSTRAINT CK_PX_Loai;
ALTER TABLE PHIEUXUAT ADD CONSTRAINT CK_PX_Loai
    CHECK (LoaiXuat IN ('CAP_PHAT', 'HUY_HANG', 'TRA_NCC'));
IF OBJECT_ID('CK_PX_NCC') IS NULL
    ALTER TABLE PHIEUXUAT ADD CONSTRAINT CK_PX_NCC CHECK (LoaiXuat <> 'TRA_NCC' OR MaNCC IS NOT NULL);
GO

/* ---------- 2. Kết quả kiểm nhập từng dòng (QT.KD.15) ---------- */
IF COL_LENGTH('CHITIETPHIEUNHAP', 'KetQuaKiemNhap') IS NULL
    ALTER TABLE CHITIETPHIEUNHAP ADD KetQuaKiemNhap VARCHAR(10) NOT NULL
        CONSTRAINT DF_CTPN_KQ DEFAULT 'DAT'
        CONSTRAINT CK_CTPN_KQ CHECK (KetQuaKiemNhap IN ('DAT', 'NGHI_NGO'));
GO

/* ---------- 3. Thẻ kho có số lô, hạn dùng (A3) ---------- */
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

/* ---------- 4. Ghi sổ phiếu nhập: giá hoàn trả, kiểm tra hoàn trả, tự biệt trữ lô nghi ngờ ---------- */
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

/* ---------- 5. Hủy phiếu xuất: không hủy phiếu cấp phát đã có hàng hoàn trả (QT.KD.02) ---------- */
CREATE OR ALTER PROCEDURE dbo.sp_HuyPhieuXuat
    @MaPX VARCHAR(12),
    @MaNV VARCHAR(10),
    @LyDo NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @TrangThai VARCHAR(10), @Now DATETIME2(0) = SYSDATETIME();

    IF NOT EXISTS (SELECT 1 FROM NHANVIEN WHERE MaNV = @MaNV AND DuocXacNhan = 1 AND TrangThaiHoatDong = 1)
        THROW 50081, N'Nhân viên không có quyền hủy chứng từ.', 1;
    IF @LyDo IS NULL OR LTRIM(RTRIM(@LyDo)) = N''
        THROW 50082, N'Phải ghi lý do hủy phiếu.', 1;
    SELECT @TrangThai = TrangThai FROM PHIEUXUAT WHERE MaPX = @MaPX;
    IF @TrangThai IS NULL
        THROW 50083, N'Phiếu xuất không tồn tại.', 1;
    IF @TrangThai = 'HUY'
        THROW 50084, N'Phiếu xuất đã bị hủy trước đó.', 1;
    -- Phòng tiêm đã hoàn trả hàng của phiếu cấp phát này: phải hủy phiếu hoàn trả trước,
    -- nếu không lượng đã trả sẽ lớn hơn lượng đã cấp (QT.KD.02)
    IF @TrangThai = 'DA_GHI_SO' AND EXISTS (
        SELECT 1
        FROM PHIEUXUAT px
        JOIN (SELECT DISTINCT MaLo FROM CHITIETPHIEUXUAT WHERE MaPX = @MaPX) l ON 1 = 1
        WHERE px.MaPX = @MaPX AND px.LoaiXuat = 'CAP_PHAT'
          AND (SELECT ISNULL(SUM(cn.SoLuongCoSo), 0)
               FROM CHITIETPHIEUNHAP cn JOIN PHIEUNHAP pn ON cn.MaPN = pn.MaPN
               WHERE pn.TrangThai = 'DA_GHI_SO' AND pn.LoaiNhap = 'HOAN_TRA'
                 AND pn.MaDVN = px.MaDVN AND cn.MaLo = l.MaLo)
            > (SELECT ISNULL(SUM(cx.SoLuongCoSo), 0)
               FROM CHITIETPHIEUXUAT cx JOIN PHIEUXUAT p2 ON cx.MaPX = p2.MaPX
               WHERE p2.TrangThai = 'DA_GHI_SO' AND p2.LoaiXuat = 'CAP_PHAT' AND p2.MaPX <> @MaPX
                 AND p2.MaDVN = px.MaDVN AND cx.MaLo = l.MaLo))
        THROW 50085, N'Đơn vị nhận đã hoàn trả hàng của phiếu cấp phát này; phải hủy phiếu hoàn trả trước.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;
        IF @TrangThai = 'DA_GHI_SO'
        BEGIN
            -- Hoàn lại số lượng: thẻ kho ghi biến động dương, cộng lại tồn của cặp kho – vắc xin
            INSERT INTO THEKHO (MaKho, MaVX, ThoiDiem, LoaiChungTu, MaChungTu, SoDong, BienDong, TonSau)
            SELECT ct.MaKho, ct.MaVX, @Now, 'PX', ct.MaPX, ct.SoDong, ct.SoLuongCoSo,
                   kv.SoLuongTon + SUM(ct.SoLuongCoSo) OVER (PARTITION BY ct.MaKho, ct.MaVX
                                                            ORDER BY ct.SoDong ROWS UNBOUNDED PRECEDING)
            FROM CHITIETPHIEUXUAT ct
            JOIN KHO_VACXIN kv WITH (UPDLOCK) ON kv.MaKho = ct.MaKho AND kv.MaVX = ct.MaVX
            WHERE ct.MaPX = @MaPX;

            UPDATE kv
            SET kv.SoLuongTon = kv.SoLuongTon + t.Tong, kv.NgayCapNhat = @Now
            FROM KHO_VACXIN kv
            JOIN (SELECT MaKho, MaVX, SUM(SoLuongCoSo) AS Tong
                  FROM CHITIETPHIEUXUAT WHERE MaPX = @MaPX GROUP BY MaKho, MaVX) t
              ON kv.MaKho = t.MaKho AND kv.MaVX = t.MaVX;
        END
        -- Giá trị tồn của lô tự trở lại vì giá bình quân tính từ các chứng từ còn hiệu lực
        UPDATE PHIEUXUAT
        SET TrangThai = 'HUY', LyDoHuyPhieu = @LyDo, ThoiDiemHuyPhieu = @Now
        WHERE MaPX = @MaPX;

        INSERT INTO NHATKYTHAOTAC (MaNV, ThoiDiem, HanhDong, LoaiDoiTuong, MaDoiTuong, NoiDungTruoc, NoiDungSau, LyDo)
        VALUES (@MaNV, @Now, 'HUY', 'PHIEUXUAT', @MaPX,
                N'{"TrangThai":"' + @TrangThai + N'"}', N'{"TrangThai":"HUY"}', @LyDo);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

/* ---------- 6. View cho phần mềm: đối tác theo loại phiếu ---------- */
CREATE OR ALTER VIEW dbo.v_ChungTu AS
SELECT 'NHAP' AS Huong, pn.MaPN AS MaPhieu, pn.LoaiNhap AS Loai, pn.NgayLap, pn.ThoiDiemGhiSo, pn.TrangThai,
       CASE pn.LoaiNhap WHEN 'NHAP_NGOAI' THEN ncc.TenNCC
                        WHEN 'HOAN_TRA'   THEN dvn.TenDVN
                        ELSE N'Tồn đầu' END AS DoiTac,
       pn.MaNVLap, nl.HoTen AS NguoiLap, nx.HoTen AS NguoiXacNhan,
       CASE WHEN pn.TrangThai = 'DA_GHI_SO' THEN pn.TongTien
            ELSE ISNULL((SELECT SUM(ThanhTien) FROM CHITIETPHIEUNHAP WHERE MaPN = pn.MaPN), 0) END AS TongTien,
       pn.LyDoHuy AS LyDoHuy, pn.ThoiDiemHuy AS ThoiDiemHuy
FROM PHIEUNHAP pn
JOIN NHANVIEN nl         ON pn.MaNVLap = nl.MaNV
LEFT JOIN NHANVIEN nx    ON pn.MaNVXacNhan = nx.MaNV
LEFT JOIN NHACUNGCAP ncc ON pn.MaNCC = ncc.MaNCC
LEFT JOIN DONVINHAN dvn  ON pn.MaDVN = dvn.MaDVN
UNION ALL
SELECT 'XUAT', px.MaPX, px.LoaiXuat, px.NgayLap, px.ThoiDiemGhiSo, px.TrangThai,
       CASE px.LoaiXuat WHEN 'CAP_PHAT' THEN dvn.TenDVN
                        WHEN 'HUY_HANG' THEN N'QĐ hủy ' + px.SoQuyetDinhHuy
                        ELSE ncc.TenNCC END,
       px.MaNVLap, nl.HoTen, nx.HoTen,
       CASE WHEN px.TrangThai = 'DA_GHI_SO' THEN px.TongTien
            ELSE ISNULL((SELECT SUM(ThanhTien) FROM CHITIETPHIEUXUAT WHERE MaPX = px.MaPX), 0) END,
       px.LyDoHuyPhieu, px.ThoiDiemHuyPhieu
FROM PHIEUXUAT px
JOIN NHANVIEN nl         ON px.MaNVLap = nl.MaNV
LEFT JOIN NHANVIEN nx    ON px.MaNVXacNhan = nx.MaNV
LEFT JOIN DONVINHAN dvn  ON px.MaDVN = dvn.MaDVN
LEFT JOIN NHACUNGCAP ncc ON px.MaNCC = ncc.MaNCC;
GO

/* ---------- 7. Cập nhật dữ liệu mẫu theo thực tế ---------- */
-- Vắc xin cúm Sanofi hiện lưu hành tại Việt Nam là loại 3 chủng (Vaxigrip)
UPDATE VACXIN SET TenVX = N'Vaxigrip', PhongBenh = N'Cúm mùa (vắc xin 3 chủng)' WHERE MaVX = 'VX02';

-- Phiếu tồn đầu PN001: ghi số biên bản kiểm tra chứng từ và nguồn gốc từng lô (hóa đơn gốc).
-- Phiếu đã ghi sổ nên tạm tắt trigger khóa dòng để bổ sung ghi chú (không đổi số lượng, đơn giá).
UPDATE PHIEUNHAP SET SoChungTuGiao = 'BB-TD-01',
       LyDoNhap = N'Tồn đầu khi đưa hệ thống vào sử dụng: đã kiểm tra hóa đơn và sổ kho giấy (biên bản BB-TD-01)'
WHERE MaPN = 'PN001';
DISABLE TRIGGER dbo.trg_CTPN_KiemTra ON CHITIETPHIEUNHAP;
UPDATE CHITIETPHIEUNHAP SET GhiChu = CASE SoDong
        WHEN 1 THEN N'Nguồn gốc: Công ty TNHH Dược phẩm An Phát, HĐ AP-0805'
        WHEN 2 THEN N'Nguồn gốc: Công ty CP Thiết bị Y tế Minh Long, HĐ ML-0610'
        WHEN 3 THEN N'Nguồn gốc: Công ty TNHH Dược phẩm An Phát, HĐ AP-0805'
        WHEN 4 THEN N'Nguồn gốc: Công ty Dược Hưng Thịnh, HĐ HT-0812'
        WHEN 5 THEN N'Nguồn gốc: Công ty Vắc xin Sao Mai, HĐ SM-0720' END
WHERE MaPN = 'PN001';
ENABLE TRIGGER dbo.trg_CTPN_KiemTra ON CHITIETPHIEUNHAP;

GO

/* ---------- 8. Ví dụ nghiệp vụ mới (mỗi ví dụ chạy độc lập, lỗi thì bỏ qua) ---------- */
-- 9.1 Hoàn trả (B1): Phòng tiêm số 2 trả lại 2 bơm tiêm Vaxigrip lô LO03 đã cấp ở PX005 về tủ K02
BEGIN TRY
    IF NOT EXISTS (SELECT 1 FROM PHIEUNHAP WHERE LoaiNhap = 'HOAN_TRA')
    BEGIN
        DECLARE @pn VARCHAR(12);
        SELECT @pn = 'PN' + FORMAT(ISNULL(MAX(TRY_CAST(SUBSTRING(MaPN, 3, 10) AS INT)), 0) + 1, '000')
        FROM PHIEUNHAP WHERE MaPN LIKE 'PN%';
        INSERT INTO PHIEUNHAP (MaPN, LoaiNhap, MaDVN, NgayLap, NgayTiepNhan, NguoiGiao, LyDoNhap, MaNVLap)
        VALUES (@pn, 'HOAN_TRA', 'DVN02', CAST(GETDATE() AS DATE), CAST(GETDATE() AS DATE), N'Bùi Văn Nam',
                N'Phòng tiêm trả lại vắc xin chưa sử dụng sau buổi tiêm', 'NV03');
        INSERT INTO CHITIETPHIEUNHAP (MaPN, SoDong, MaLo, MaVX, MaDonVi, MaKho, SoLuongNhap, HeSoQuyDoi, SoLuongCoSo,
                                      DonGiaNhap, GhiChu, KetQuaKiemNhap)
        VALUES (@pn, 1, 'LO03', 'VX02', 'BT', 'K02', 2, 1, 2, 0, N'Còn nguyên niêm phong, VVM đạt', 'DAT');
        EXEC dbo.sp_GhiSoPhieuNhap @MaPN = @pn, @MaNVXacNhan = 'NV01';
        PRINT N'Đã tạo phiếu hoàn trả ' + @pn;
    END
END TRY
BEGIN CATCH
    PRINT N'Bỏ qua ví dụ hoàn trả: ' + ERROR_MESSAGE();
END CATCH
GO

-- 9.2 Trả nhà cung cấp (B2): lô Boostrix LO12 đang biệt trữ (nghi đứt chuỗi lạnh) trả về Công ty Dược Hưng Thịnh
BEGIN TRY
    DECLARE @ton BIGINT = dbo.fn_TonLoTaiKho('K01', 'LO12');
    IF @ton > 0 AND NOT EXISTS (SELECT 1 FROM PHIEUXUAT WHERE LoaiXuat = 'TRA_NCC')
    BEGIN
        DECLARE @px VARCHAR(12);
        SELECT @px = 'PX' + FORMAT(ISNULL(MAX(TRY_CAST(SUBSTRING(MaPX, 3, 10) AS INT)), 0) + 1, '000')
        FROM PHIEUXUAT WHERE MaPX LIKE 'PX%';
        INSERT INTO PHIEUXUAT (MaPX, LoaiXuat, MaNCC, NgayLap, NguoiNhan, LyDoXuat, MaNVLap)
        VALUES (@px, 'TRA_NCC', 'NCC03', CAST(GETDATE() AS DATE), N'Lê Thị Thịnh',
                N'Trả nhà cung cấp lô biệt trữ do nghi ngờ đứt chuỗi lạnh', 'NV02');
        INSERT INTO CHITIETPHIEUXUAT (MaPX, SoDong, MaLo, MaVX, MaDonVi, MaKho, SoLuongXuat, HeSoQuyDoi, SoLuongCoSo, DonGiaXuat, GhiChu)
        VALUES (@px, 1, 'LO12', 'VX05', 'BT', 'K01', @ton, 1, @ton, 0, N'Theo biên bản biệt trữ ngày 20/09/2026');
        EXEC dbo.sp_GhiSoPhieuXuat @MaPX = @px, @MaNVXacNhan = 'NV01';
        PRINT N'Đã tạo phiếu trả nhà cung cấp ' + @px;
    END
END TRY
BEGIN CATCH
    PRINT N'Bỏ qua ví dụ trả nhà cung cấp: ' + ERROR_MESSAGE();
END CATCH
GO

/* ---------- 9. Kiểm tra nhanh ---------- */
SELECT * FROM v_ChungTu WHERE Loai IN ('HOAN_TRA', 'TRA_NCC', 'KHOI_TAO') ORDER BY NgayLap;
SELECT * FROM dbo.fn_TheKho('K01', 'VX08', '2026-09-01', '2030-12-31') ORDER BY ThoiDiem, SoDong;
GO
