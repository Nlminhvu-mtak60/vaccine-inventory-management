/* ==========================================================
   05_phanmem.sql – Bổ sung cho phần mềm VaxStock (không thuộc báo cáo)
   Chạy sau 01_ddl.sql, 02_data.sql, 03_thanhvien1.sql, 04_thanhvien2.sql.
   Có thể chạy lại nhiều lần.
   Nội dung:
     1. Bảng TAIKHOAN (đăng nhập, vai trò) và NHATKY_AI (truy vết trợ lý AI)
     2. Các view dùng chung cho giao diện và trợ lý AI
     3. Thủ tục sp_HuyPhieuXuat (hoàn tác phiếu xuất)
     4. Người dùng app_ai chỉ được đọc các view (AI không thể sửa dữ liệu)
   ========================================================== */
USE QLNhapXuatVacXin;
GO

/* ---------- 1. Bảng tài khoản và nhật ký AI ---------- */
IF OBJECT_ID('dbo.TAIKHOAN') IS NULL
CREATE TABLE TAIKHOAN (
    TenDangNhap     VARCHAR(50)   NOT NULL CONSTRAINT PK_TAIKHOAN PRIMARY KEY,
    MaNV            VARCHAR(10)   NOT NULL CONSTRAINT FK_TK_NV REFERENCES NHANVIEN(MaNV)
                                  CONSTRAINT UQ_TK_MaNV UNIQUE,
    MatKhauHash     VARCHAR(200)  NOT NULL,          -- PBKDF2$số vòng$muối$băm (SHA-256)
    VaiTro          VARCHAR(20)   NOT NULL CONSTRAINT CK_TK_VaiTro CHECK (VaiTro IN ('QUAN_TRI', 'QUAN_LY', 'NHAN_VIEN')),
    TrangThai       BIT           NOT NULL CONSTRAINT DF_TK_TT DEFAULT 1,
    LanDangNhapCuoi DATETIME2(0)  NULL
);
GO
IF OBJECT_ID('dbo.NHATKY_AI') IS NULL
CREATE TABLE NHATKY_AI (
    MaNKAI      BIGINT         IDENTITY(1,1) NOT NULL CONSTRAINT PK_NHATKY_AI PRIMARY KEY,
    TenDangNhap VARCHAR(50)    NOT NULL,
    ThoiDiem    DATETIME2(0)   NOT NULL CONSTRAINT DF_NKAI_TD DEFAULT SYSDATETIME(),
    CauHoi      NVARCHAR(1000) NOT NULL,
    CauSQL      NVARCHAR(MAX)  NULL,
    SoDong      INT            NULL,
    Loi         NVARCHAR(500)  NULL
);
GO

-- Tài khoản mẫu, mật khẩu chung: 123456 (đổi sau khi chạy thử)
MERGE TAIKHOAN AS t
USING (VALUES
    ('admin', 'NV01', 'PBKDF2$100000$1Zw7tTdN//8w6j5xB7MSjA==$HxZ6NI914ZgTOh9/8mDfeTSfThT3d1zI+H2H/BC/knQ=', 'QUAN_TRI'),
    ('nv02',  'NV02', 'PBKDF2$100000$i9rx9tH6bFOIGZtE8dfSRw==$Ji89mQDX53+Lzf5ZumDlJu5hi7loR/ebO0gJ9JxVoHU=', 'NHAN_VIEN'),
    ('nv03',  'NV03', 'PBKDF2$100000$O7OalLESMm6amQWBXYH+IA==$TP/oK9rwCpTT1mqt/7WzDu5OBgsqsbaN3ZAeQhzLYBA=', 'NHAN_VIEN'),
    ('nv04',  'NV04', 'PBKDF2$100000$V8zSCqFaPjauLvCBX0TRtQ==$3TH/ZByZkebvdLSOwKJvLtqMswdh6UG9KwayhtvM/UQ=', 'QUAN_LY'),
    ('nv05',  'NV05', 'PBKDF2$100000$z5LtvxWG170/+WUDhteM/g==$lqObZJz9tqmHFl9dHltPVPUmexqftxheneQ9ALTsSsk=', 'QUAN_LY')
) AS s (TenDangNhap, MaNV, MatKhauHash, VaiTro)
ON t.TenDangNhap = s.TenDangNhap
WHEN NOT MATCHED THEN
    INSERT (TenDangNhap, MaNV, MatKhauHash, VaiTro) VALUES (s.TenDangNhap, s.MaNV, s.MatKhauHash, s.VaiTro);
GO

/* ---------- 2. View dùng chung ---------- */
-- Tồn của từng lô tại từng kho (chỉ tính chứng từ đã ghi sổ)
CREATE OR ALTER VIEW dbo.v_TonKhoLo AS
SELECT t.MaKho, k.TenKho, l.MaLo, l.SoLo, l.MaVX, v.TenVX, v.DonViCoSo,
       l.HanSuDung, l.TrangThaiSuDung, t.TonLo,
       DATEDIFF(DAY, CAST(GETDATE() AS DATE), l.HanSuDung) AS SoNgayConHan,
       CASE WHEN l.TrangThaiSuDung = 'CHO_PHEP' AND l.HanSuDung >= CAST(GETDATE() AS DATE)
            THEN t.TonLo ELSE 0 END AS TonDuDieuKien
FROM (SELECT MaKho, MaLo, SUM(SL) AS TonLo
      FROM (SELECT ct.MaKho, ct.MaLo, ct.SoLuongCoSo AS SL
            FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
            WHERE pn.TrangThai = 'DA_GHI_SO'
            UNION ALL
            SELECT ct.MaKho, ct.MaLo, -ct.SoLuongCoSo
            FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
            WHERE px.TrangThai = 'DA_GHI_SO') a
      GROUP BY MaKho, MaLo) t
JOIN KHO k      ON t.MaKho = k.MaKho
JOIN LOVACXIN l ON t.MaLo = l.MaLo
JOIN VACXIN v   ON l.MaVX = v.MaVX;
GO

-- Số tồn theo cặp kho – vắc xin
CREATE OR ALTER VIEW dbo.v_TonKhoVacXin AS
SELECT kv.MaKho, k.TenKho, kv.MaVX, v.TenVX, v.DonViCoSo,
       kv.SoLuongTon, kv.MucTonToiThieu, kv.MucTonToiDa, kv.NgayCapNhat
FROM KHO_VACXIN kv
JOIN KHO k    ON kv.MaKho = k.MaKho
JOIN VACXIN v ON kv.MaVX = v.MaVX;
GO

-- Giá trị tồn và đơn giá cơ sở bình quân hiện tại của từng lô
CREATE OR ALTER VIEW dbo.v_DonGiaLo AS
SELECT MaLo, SUM(SL) AS LuongTon, SUM(GT) AS GiaTriTon,
       CASE WHEN SUM(SL) > 0 THEN SUM(GT) / SUM(SL) END AS DonGiaBinhQuan
FROM (SELECT ct.MaLo, ct.SoLuongCoSo AS SL, ct.ThanhTien AS GT
      FROM CHITIETPHIEUNHAP ct JOIN PHIEUNHAP pn ON ct.MaPN = pn.MaPN
      WHERE pn.TrangThai = 'DA_GHI_SO'
      UNION ALL
      SELECT ct.MaLo, -ct.SoLuongCoSo, -ct.ThanhTien
      FROM CHITIETPHIEUXUAT ct JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
      WHERE px.TrangThai = 'DA_GHI_SO') a
GROUP BY MaLo;
GO

-- Danh sách chứng từ (nhập và xuất) cho các màn hình danh sách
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

-- Chi tiết nhập đã ghi sổ
CREATE OR ALTER VIEW dbo.v_ChiTietNhap AS
SELECT pn.MaPN, pn.LoaiNhap, pn.ThoiDiemGhiSo, ncc.TenNCC, ct.MaKho, k.TenKho, ct.MaVX, v.TenVX,
       ct.MaLo, l.SoLo, l.HanSuDung, ct.SoLuongCoSo, v.DonViCoSo,
       ct.DonGiaNhap / ct.HeSoQuyDoi AS DonGiaCoSo, ct.ThanhTien
FROM CHITIETPHIEUNHAP ct
JOIN PHIEUNHAP pn        ON ct.MaPN = pn.MaPN
LEFT JOIN NHACUNGCAP ncc ON pn.MaNCC = ncc.MaNCC
JOIN KHO k               ON ct.MaKho = k.MaKho
JOIN VACXIN v            ON ct.MaVX = v.MaVX
JOIN LOVACXIN l          ON ct.MaLo = l.MaLo
WHERE pn.TrangThai = 'DA_GHI_SO';
GO

-- Chi tiết xuất đã ghi sổ
CREATE OR ALTER VIEW dbo.v_ChiTietXuat AS
SELECT px.MaPX, px.LoaiXuat, px.ThoiDiemGhiSo, px.MaDVN, dvn.TenDVN, ct.MaKho, k.TenKho, ct.MaVX, v.TenVX,
       ct.MaLo, l.SoLo, ct.SoLuongCoSo, v.DonViCoSo,
       ct.DonGiaXuat / ct.HeSoQuyDoi AS DonGiaCoSo, ct.ThanhTien
FROM CHITIETPHIEUXUAT ct
JOIN PHIEUXUAT px       ON ct.MaPX = px.MaPX
LEFT JOIN DONVINHAN dvn ON px.MaDVN = dvn.MaDVN
JOIN KHO k              ON ct.MaKho = k.MaKho
JOIN VACXIN v           ON ct.MaVX = v.MaVX
JOIN LOVACXIN l         ON ct.MaLo = l.MaLo
WHERE px.TrangThai = 'DA_GHI_SO';
GO

-- Lượng cấp phát theo tháng của từng vắc xin (phục vụ gợi ý nhập hàng)
CREATE OR ALTER VIEW dbo.v_CapPhatThang AS
SELECT ct.MaVX, v.TenVX, YEAR(px.ThoiDiemGhiSo) AS Nam, MONTH(px.ThoiDiemGhiSo) AS Thang,
       SUM(ct.SoLuongCoSo) AS SoLuong, SUM(ct.ThanhTien) AS GiaTri
FROM CHITIETPHIEUXUAT ct
JOIN PHIEUXUAT px ON ct.MaPX = px.MaPX
JOIN VACXIN v     ON ct.MaVX = v.MaVX
WHERE px.LoaiXuat = 'CAP_PHAT' AND px.TrangThai = 'DA_GHI_SO'
GROUP BY ct.MaVX, v.TenVX, YEAR(px.ThoiDiemGhiSo), MONTH(px.ThoiDiemGhiSo);
GO

-- Nhật ký nhiệt độ kèm cờ vượt ngưỡng
CREATE OR ALTER VIEW dbo.v_NhietDo AS
SELECT nk.MaNKBQ, nk.MaKho, k.TenKho, nk.NgayDo, nk.GioDo, nk.BuoiDo, nk.NhietDo, nk.DoAm,
       nk.NhietDoMinApDung, nk.NhietDoMaxApDung, nk.DoAmMaxApDung,
       CAST(CASE WHEN nk.NhietDo > nk.NhietDoMaxApDung OR nk.NhietDo < nk.NhietDoMinApDung
                   OR (nk.DoAm IS NOT NULL AND nk.DoAm > nk.DoAmMaxApDung) THEN 1 ELSE 0 END AS BIT) AS VuotNguong,
       CAST(CASE WHEN nk.BienPhapXuLy IS NULL THEN 0 ELSE 1 END AS BIT) AS DaXuLy,
       nk.BienPhapXuLy, ng.HoTen AS NguoiGhi, nx.HoTen AS NguoiXuLy, nk.GhiChu
FROM NHATKYBAOQUAN nk
JOIN KHO k            ON nk.MaKho = k.MaKho
JOIN NHANVIEN ng      ON nk.MaNVGhi = ng.MaNV
LEFT JOIN NHANVIEN nx ON nk.MaNVXuLy = nx.MaNV;
GO

/* ---------- 3. Hủy (hoàn tác) phiếu xuất ---------- */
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

/* ---------- 4. Người dùng chỉ đọc cho trợ lý AI ---------- */
-- app_ai không có login; ứng dụng dùng EXECUTE AS USER = 'app_ai' WITH NO REVERT
-- trên một kết nối riêng, nên câu lệnh do AI sinh ra chỉ đọc được các view dưới đây.
IF USER_ID('app_ai') IS NULL
    CREATE USER app_ai WITHOUT LOGIN;
GO
GRANT SELECT ON dbo.v_TonKhoLo      TO app_ai;
GRANT SELECT ON dbo.v_TonKhoVacXin  TO app_ai;
GRANT SELECT ON dbo.v_DonGiaLo      TO app_ai;
GRANT SELECT ON dbo.v_ChungTu       TO app_ai;
GRANT SELECT ON dbo.v_ChiTietNhap   TO app_ai;
GRANT SELECT ON dbo.v_ChiTietXuat   TO app_ai;
GRANT SELECT ON dbo.v_CapPhatThang  TO app_ai;
GRANT SELECT ON dbo.v_NhietDo       TO app_ai;
GO

-- Kiểm tra nhanh
SELECT TenDangNhap, MaNV, VaiTro FROM TAIKHOAN;
EXECUTE AS USER = 'app_ai';
    SELECT TOP 3 * FROM dbo.v_TonKhoLo;                -- được phép
    -- SELECT TOP 3 * FROM dbo.PHIEUNHAP;               -- sẽ bị từ chối (không có quyền)
REVERT;
GO
