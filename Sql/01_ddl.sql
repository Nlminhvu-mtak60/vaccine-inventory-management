/* ==========================================================
   3.1. CÀI ĐẶT CƠ SỞ DỮ LIỆU QUẢN LÝ NHẬP, XUẤT VẮC XIN
   Hệ quản trị: Microsoft SQL Server 2019 trở lên
   ========================================================== */
IF DB_ID(N'QLNhapXuatVacXin') IS NOT NULL
BEGIN
    ALTER DATABASE QLNhapXuatVacXin SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QLNhapXuatVacXin;
END
GO
CREATE DATABASE QLNhapXuatVacXin;
GO
USE QLNhapXuatVacXin;
GO

/* ---------- 1. Các bảng danh mục ---------- */
CREATE TABLE NHASANXUAT (
    MaNSX             VARCHAR(10)   NOT NULL CONSTRAINT PK_NHASANXUAT PRIMARY KEY,
    TenNSX            NVARCHAR(150) NOT NULL,
    QuocGia           NVARCHAR(60)  NOT NULL,
    DiaChi            NVARCHAR(200) NULL,
    DienThoai         VARCHAR(20)   NULL,
    Email             VARCHAR(100)  NULL,
    TrangThaiHoatDong BIT           NOT NULL CONSTRAINT DF_NSX_TT DEFAULT 1
);

CREATE TABLE NHACUNGCAP (
    MaNCC             VARCHAR(10)   NOT NULL CONSTRAINT PK_NHACUNGCAP PRIMARY KEY,
    TenNCC            NVARCHAR(150) NOT NULL,
    MaSoThue          VARCHAR(14)   NULL,
    DiaChi            NVARCHAR(200) NOT NULL,
    DienThoai         VARCHAR(20)   NULL,
    Email             VARCHAR(100)  NULL,
    NguoiLienHe       NVARCHAR(100) NULL,
    TrangThaiHoatDong BIT           NOT NULL CONSTRAINT DF_NCC_TT DEFAULT 1
);
-- Mã số thuế nếu có phải duy nhất (cho phép nhiều giá trị NULL)
CREATE UNIQUE INDEX UQ_NCC_MaSoThue ON NHACUNGCAP(MaSoThue) WHERE MaSoThue IS NOT NULL;

CREATE TABLE NHANVIEN (
    MaNV              VARCHAR(10)   NOT NULL CONSTRAINT PK_NHANVIEN PRIMARY KEY,
    HoTen             NVARCHAR(100) NOT NULL,
    ChucVu            NVARCHAR(60)  NULL,
    DienThoai         VARCHAR(20)   NULL,
    Email             VARCHAR(100)  NULL,
    DuocXacNhan       BIT           NOT NULL CONSTRAINT DF_NV_XN DEFAULT 0,
    TrangThaiHoatDong BIT           NOT NULL CONSTRAINT DF_NV_TT DEFAULT 1
);

CREATE TABLE VACXIN (
    MaVX              VARCHAR(10)   NOT NULL CONSTRAINT PK_VACXIN PRIMARY KEY,
    TenVX             NVARCHAR(150) NOT NULL,
    SoDangKy          VARCHAR(30)   NULL,
    MaVach            VARCHAR(30)   NULL,
    PhongBenh         NVARCHAR(100) NULL,
    DangBaoChe        NVARCHAR(60)  NULL,
    QuyCach           NVARCHAR(100) NULL,
    DonViCoSo         NVARCHAR(30)  NOT NULL,
    SoLieuDanhDinh    DECIMAL(6,2)  NULL CONSTRAINT CK_VX_SoLieu CHECK (SoLieuDanhDinh >= 0),
    NhietDoBaoQuanMin DECIMAL(4,1)  NULL,
    NhietDoBaoQuanMax DECIMAL(4,1)  NULL,
    MaNSX             VARCHAR(10)   NOT NULL CONSTRAINT FK_VX_NSX REFERENCES NHASANXUAT(MaNSX),
    TrangThaiHoatDong BIT           NOT NULL CONSTRAINT DF_VX_TT DEFAULT 1,
    CONSTRAINT CK_VX_NhietDo CHECK (NhietDoBaoQuanMin <= NhietDoBaoQuanMax)
);
CREATE UNIQUE INDEX UQ_VX_SoDangKy ON VACXIN(SoDangKy) WHERE SoDangKy IS NOT NULL;
CREATE UNIQUE INDEX UQ_VX_MaVach   ON VACXIN(MaVach)   WHERE MaVach   IS NOT NULL;

CREATE TABLE LOVACXIN (
    MaLo                     VARCHAR(12)   NOT NULL CONSTRAINT PK_LOVACXIN PRIMARY KEY,
    MaVX                     VARCHAR(10)   NOT NULL CONSTRAINT FK_LO_VX REFERENCES VACXIN(MaVX),
    SoLo                     VARCHAR(30)   NOT NULL,
    NgaySanXuat              DATE          NOT NULL,
    HanSuDung                DATE          NOT NULL,
    TrangThaiSuDung          VARCHAR(10)   NOT NULL CONSTRAINT DF_LO_TT DEFAULT 'CHO_PHEP'
                             CONSTRAINT CK_LO_TT CHECK (TrangThaiSuDung IN ('CHO_PHEP', 'KHOA')),
    LyDoTrangThai            NVARCHAR(200) NULL,
    ThoiDiemCapNhatTrangThai DATETIME2(0)  NOT NULL,
    MaNVCapNhat              VARCHAR(10)   NOT NULL CONSTRAINT FK_LO_NV REFERENCES NHANVIEN(MaNV),
    CONSTRAINT CK_LO_Ngay   CHECK (NgaySanXuat <= HanSuDung),
    CONSTRAINT UQ_LO_VX_SoLo UNIQUE (MaVX, SoLo),
    CONSTRAINT UQ_LO_MaLo_VX UNIQUE (MaLo, MaVX)      -- đích của khóa ngoại ghép (MaLo, MaVX)
);

CREATE TABLE DONVIQUYDOI (
    MaVX              VARCHAR(10)   NOT NULL CONSTRAINT FK_DVQD_VX REFERENCES VACXIN(MaVX),
    MaDonVi           VARCHAR(10)   NOT NULL,
    TenDonVi          NVARCHAR(50)  NOT NULL,
    HeSoQuyDoi        DECIMAL(10,3) NOT NULL CONSTRAINT CK_DVQD_HeSo CHECK (HeSoQuyDoi > 0),
    TrangThaiHoatDong BIT           NOT NULL CONSTRAINT DF_DVQD_TT DEFAULT 1,
    CONSTRAINT PK_DONVIQUYDOI PRIMARY KEY (MaVX, MaDonVi)
);

CREATE TABLE KHO (
    MaKho               VARCHAR(10)   NOT NULL CONSTRAINT PK_KHO PRIMARY KEY,
    TenKho              NVARCHAR(100) NOT NULL,
    ViTri               NVARCHAR(150) NULL,
    LoaiKho             VARCHAR(10)   NOT NULL CONSTRAINT CK_KHO_Loai CHECK (LoaiKho IN ('KHO_LANH', 'KHO_MAT', 'KHO_THUONG')),
    NhietDoMin          DECIMAL(4,1)  NULL,
    NhietDoMax          DECIMAL(4,1)  NULL,
    DoAmMax             DECIMAL(4,1)  NULL CONSTRAINT CK_KHO_DoAm CHECK (DoAmMax BETWEEN 0 AND 100),
    MoTaDieuKienBaoQuan NVARCHAR(200) NULL,
    TrangThaiKho        VARCHAR(15)   NOT NULL CONSTRAINT DF_KHO_TT DEFAULT 'HOAT_DONG'
                        CONSTRAINT CK_KHO_TT CHECK (TrangThaiKho IN ('HOAT_DONG', 'NGUNG_SU_DUNG')),
    CONSTRAINT CK_KHO_NhietDo CHECK (NhietDoMin <= NhietDoMax)
);

-- Quan hệ N–N LUU_TRU: số lượng vắc xin trong kho được quản lý theo từng loại
CREATE TABLE KHO_VACXIN (
    MaKho          VARCHAR(10)  NOT NULL CONSTRAINT FK_KV_KHO REFERENCES KHO(MaKho),
    MaVX           VARCHAR(10)  NOT NULL CONSTRAINT FK_KV_VX  REFERENCES VACXIN(MaVX),
    SoLuongTon     BIGINT       NOT NULL CONSTRAINT DF_KV_Ton DEFAULT 0 CONSTRAINT CK_KV_Ton CHECK (SoLuongTon >= 0),
    MucTonToiThieu BIGINT       NOT NULL CONSTRAINT DF_KV_Min DEFAULT 0 CONSTRAINT CK_KV_Min CHECK (MucTonToiThieu >= 0),
    MucTonToiDa    BIGINT       NULL,
    NgayCapNhat    DATETIME2(0) NOT NULL CONSTRAINT DF_KV_Ngay DEFAULT SYSDATETIME(),
    CONSTRAINT PK_KHO_VACXIN PRIMARY KEY (MaKho, MaVX),
    CONSTRAINT CK_KV_Max CHECK (MucTonToiDa IS NULL OR MucTonToiDa >= MucTonToiThieu)
);

CREATE TABLE DONVINHAN (
    MaDVN             VARCHAR(10)   NOT NULL CONSTRAINT PK_DONVINHAN PRIMARY KEY,
    TenDVN            NVARCHAR(150) NOT NULL,
    LoaiDonVi         NVARCHAR(50)  NULL,
    DiaChi            NVARCHAR(200) NULL,
    NguoiLienHe       NVARCHAR(100) NULL,
    DienThoai         VARCHAR(20)   NULL,
    TrangThaiHoatDong BIT           NOT NULL CONSTRAINT DF_DVN_TT DEFAULT 1
);

/* ---------- 2. Phiếu nhập, phiếu xuất và chi tiết ---------- */
CREATE TABLE PHIEUNHAP (
    MaPN          VARCHAR(12)   NOT NULL CONSTRAINT PK_PHIEUNHAP PRIMARY KEY,
    LoaiNhap      VARCHAR(12)   NOT NULL CONSTRAINT CK_PN_Loai CHECK (LoaiNhap IN ('NHAP_NGOAI', 'KHOI_TAO', 'HOAN_TRA')),
    MaNCC         VARCHAR(10)   NULL CONSTRAINT FK_PN_NCC REFERENCES NHACUNGCAP(MaNCC),
    MaDVN         VARCHAR(10)   NULL CONSTRAINT FK_PN_DVN REFERENCES DONVINHAN(MaDVN),   -- đơn vị trả hàng (HOAN_TRA)
    NgayLap       DATE          NOT NULL,
    NgayTiepNhan  DATE          NULL,
    SoChungTuGiao VARCHAR(30)   NULL,
    NguoiGiao     NVARCHAR(100) NULL,
    LyDoNhap      NVARCHAR(200) NULL,
    TrangThai     VARCHAR(10)   NOT NULL CONSTRAINT DF_PN_TT DEFAULT 'NHAP'
                  CONSTRAINT CK_PN_TT CHECK (TrangThai IN ('NHAP', 'DA_GHI_SO', 'HUY')),
    ThoiDiemGhiSo DATETIME2(0)  NULL,
    MaNVLap       VARCHAR(10)   NOT NULL CONSTRAINT FK_PN_NVLap      REFERENCES NHANVIEN(MaNV),
    MaNVXacNhan   VARCHAR(10)   NULL     CONSTRAINT FK_PN_NVXacNhan  REFERENCES NHANVIEN(MaNV),
    MaNVThuKho    VARCHAR(10)   NULL     CONSTRAINT FK_PN_NVThuKho   REFERENCES NHANVIEN(MaNV),
    MaNVKeToan    VARCHAR(10)   NULL     CONSTRAINT FK_PN_NVKeToan   REFERENCES NHANVIEN(MaNV),
    MaNVLanhDao   VARCHAR(10)   NULL     CONSTRAINT FK_PN_NVLanhDao  REFERENCES NHANVIEN(MaNV),
    LyDoHuy       NVARCHAR(200) NULL,
    ThoiDiemHuy   DATETIME2(0)  NULL,
    GhiChu        NVARCHAR(200) NULL,
    TongTien      DECIMAL(18,2) NOT NULL CONSTRAINT DF_PN_TongTien DEFAULT 0,
    CONSTRAINT CK_PN_NCC   CHECK (LoaiNhap <> 'NHAP_NGOAI' OR MaNCC IS NOT NULL),
    CONSTRAINT CK_PN_DVN   CHECK (LoaiNhap <> 'HOAN_TRA'   OR MaDVN IS NOT NULL),
    CONSTRAINT CK_PN_GhiSo CHECK (TrangThai <> 'DA_GHI_SO' OR (MaNVXacNhan IS NOT NULL AND ThoiDiemGhiSo IS NOT NULL)),
    CONSTRAINT CK_PN_Ngay  CHECK (NgayTiepNhan IS NULL OR ThoiDiemGhiSo IS NULL OR NgayTiepNhan <= CAST(ThoiDiemGhiSo AS DATE))
);

CREATE TABLE PHIEUXUAT (
    MaPX             VARCHAR(12)   NOT NULL CONSTRAINT PK_PHIEUXUAT PRIMARY KEY,
    LoaiXuat         VARCHAR(12)   NOT NULL CONSTRAINT CK_PX_Loai CHECK (LoaiXuat IN ('CAP_PHAT', 'HUY_HANG', 'TRA_NCC')),
    MaDVN            VARCHAR(10)   NULL CONSTRAINT FK_PX_DVN REFERENCES DONVINHAN(MaDVN),
    MaNCC            VARCHAR(10)   NULL CONSTRAINT FK_PX_NCC REFERENCES NHACUNGCAP(MaNCC),  -- nhà cung cấp nhận lại hàng (TRA_NCC)
    NgayLap          DATE          NOT NULL,
    NguoiNhan        NVARCHAR(100) NULL,
    LyDoXuat         NVARCHAR(200) NULL,
    SoQuyetDinhHuy   VARCHAR(30)   NULL,
    TrangThai        VARCHAR(10)   NOT NULL CONSTRAINT DF_PX_TT DEFAULT 'NHAP'
                     CONSTRAINT CK_PX_TT CHECK (TrangThai IN ('NHAP', 'DA_GHI_SO', 'HUY')),
    ThoiDiemGhiSo    DATETIME2(0)  NULL,
    MaNVLap          VARCHAR(10)   NOT NULL CONSTRAINT FK_PX_NVLap     REFERENCES NHANVIEN(MaNV),
    MaNVXacNhan      VARCHAR(10)   NULL     CONSTRAINT FK_PX_NVXacNhan REFERENCES NHANVIEN(MaNV),
    MaNVThuKho       VARCHAR(10)   NULL     CONSTRAINT FK_PX_NVThuKho  REFERENCES NHANVIEN(MaNV),
    MaNVKeToan       VARCHAR(10)   NULL     CONSTRAINT FK_PX_NVKeToan  REFERENCES NHANVIEN(MaNV),
    MaNVLanhDao      VARCHAR(10)   NULL     CONSTRAINT FK_PX_NVLanhDao REFERENCES NHANVIEN(MaNV),
    LyDoHuyPhieu     NVARCHAR(200) NULL,
    ThoiDiemHuyPhieu DATETIME2(0)  NULL,
    GhiChu           NVARCHAR(200) NULL,
    TongTien         DECIMAL(18,2) NOT NULL CONSTRAINT DF_PX_TongTien DEFAULT 0,
    CONSTRAINT CK_PX_DVN    CHECK (LoaiXuat <> 'CAP_PHAT'   OR MaDVN IS NOT NULL),
    CONSTRAINT CK_PX_NCC    CHECK (LoaiXuat <> 'TRA_NCC'    OR MaNCC IS NOT NULL),
    CONSTRAINT CK_PX_Huy    CHECK (LoaiXuat <> 'HUY_HANG'   OR SoQuyetDinhHuy IS NOT NULL),
    CONSTRAINT CK_PX_GhiSo  CHECK (TrangThai <> 'DA_GHI_SO' OR (MaNVXacNhan IS NOT NULL AND ThoiDiemGhiSo IS NOT NULL))
);

CREATE TABLE CHITIETPHIEUNHAP (
    MaPN            VARCHAR(12)   NOT NULL CONSTRAINT FK_CTPN_PN REFERENCES PHIEUNHAP(MaPN),
    SoDong          INT           NOT NULL,
    MaLo            VARCHAR(12)   NOT NULL,
    MaVX            VARCHAR(10)   NOT NULL,
    MaDonVi         VARCHAR(10)   NOT NULL,
    MaKho           VARCHAR(10)   NOT NULL,
    SoLuongNhap     DECIMAL(12,2) NOT NULL CONSTRAINT CK_CTPN_SL CHECK (SoLuongNhap > 0),
    HeSoQuyDoi      DECIMAL(10,3) NOT NULL CONSTRAINT CK_CTPN_HeSo CHECK (HeSoQuyDoi > 0),
    SoLuongCoSo     BIGINT        NOT NULL,
    DonGiaNhap      DECIMAL(15,2) NOT NULL CONSTRAINT CK_CTPN_Gia CHECK (DonGiaNhap >= 0),
    KetQuaKiemNhap  VARCHAR(10)   NOT NULL CONSTRAINT DF_CTPN_KQ DEFAULT 'DAT'
                    CONSTRAINT CK_CTPN_KQ CHECK (KetQuaKiemNhap IN ('DAT', 'NGHI_NGO')),
    GhiChu          NVARCHAR(200) NULL,
    ThanhTien       AS (SoLuongNhap * DonGiaNhap),
    CONSTRAINT PK_CHITIETPHIEUNHAP PRIMARY KEY (MaPN, SoDong),
    CONSTRAINT CK_CTPN_CoSo CHECK (SoLuongCoSo = SoLuongNhap * HeSoQuyDoi),
    CONSTRAINT FK_CTPN_Lo   FOREIGN KEY (MaLo, MaVX)    REFERENCES LOVACXIN(MaLo, MaVX),
    CONSTRAINT FK_CTPN_DVQD FOREIGN KEY (MaVX, MaDonVi) REFERENCES DONVIQUYDOI(MaVX, MaDonVi),
    CONSTRAINT FK_CTPN_KV   FOREIGN KEY (MaKho, MaVX)   REFERENCES KHO_VACXIN(MaKho, MaVX)
);

CREATE TABLE CHITIETPHIEUXUAT (
    MaPX            VARCHAR(12)   NOT NULL CONSTRAINT FK_CTPX_PX REFERENCES PHIEUXUAT(MaPX),
    SoDong          INT           NOT NULL,
    MaLo            VARCHAR(12)   NOT NULL,
    MaVX            VARCHAR(10)   NOT NULL,
    MaDonVi         VARCHAR(10)   NOT NULL,
    MaKho           VARCHAR(10)   NOT NULL,
    SoLuongXuat     DECIMAL(12,2) NOT NULL CONSTRAINT CK_CTPX_SL CHECK (SoLuongXuat > 0),
    HeSoQuyDoi      DECIMAL(10,3) NOT NULL CONSTRAINT CK_CTPX_HeSo CHECK (HeSoQuyDoi > 0),
    SoLuongCoSo     BIGINT        NOT NULL,
    DonGiaXuat      DECIMAL(18,4) NOT NULL CONSTRAINT CK_CTPX_Gia CHECK (DonGiaXuat >= 0),  -- giá bình quân của lô khi ghi sổ
    LyDoChonLo      NVARCHAR(200) NULL,
    GhiChu          NVARCHAR(200) NULL,
    ThanhTien       AS (SoLuongXuat * DonGiaXuat),
    CONSTRAINT PK_CHITIETPHIEUXUAT PRIMARY KEY (MaPX, SoDong),
    CONSTRAINT CK_CTPX_CoSo CHECK (SoLuongCoSo = SoLuongXuat * HeSoQuyDoi),
    CONSTRAINT FK_CTPX_Lo    FOREIGN KEY (MaLo, MaVX)    REFERENCES LOVACXIN(MaLo, MaVX),
    CONSTRAINT FK_CTPX_DVQD  FOREIGN KEY (MaVX, MaDonVi) REFERENCES DONVIQUYDOI(MaVX, MaDonVi),
    CONSTRAINT FK_CTPX_KV    FOREIGN KEY (MaKho, MaVX)   REFERENCES KHO_VACXIN(MaKho, MaVX)
);

/* ---------- 3. Nhật ký bảo quản, nhật ký thao tác, thẻ kho ---------- */
CREATE TABLE NHATKYBAOQUAN (
    MaNKBQ           VARCHAR(12)   NOT NULL CONSTRAINT PK_NHATKYBAOQUAN PRIMARY KEY,
    MaKho            VARCHAR(10)   NOT NULL CONSTRAINT FK_NKBQ_KHO REFERENCES KHO(MaKho),
    NgayDo           DATE          NOT NULL,
    GioDo            TIME(0)       NOT NULL,
    BuoiDo           VARCHAR(10)   NOT NULL CONSTRAINT CK_NKBQ_Buoi CHECK (BuoiDo IN ('SANG', 'CHIEU', 'BO_SUNG')),
    NhietDo          DECIMAL(4,1)  NOT NULL,
    DoAm             DECIMAL(4,1)  NULL CONSTRAINT CK_NKBQ_DoAm CHECK (DoAm BETWEEN 0 AND 100),
    NhietDoMinApDung DECIMAL(4,1)  NULL,
    NhietDoMaxApDung DECIMAL(4,1)  NULL,
    DoAmMaxApDung    DECIMAL(4,1)  NULL,
    MaNVGhi          VARCHAR(10)   NOT NULL CONSTRAINT FK_NKBQ_NVGhi  REFERENCES NHANVIEN(MaNV),
    BienPhapXuLy     NVARCHAR(200) NULL,
    ThoiDiemXuLy     DATETIME2(0)  NULL,
    MaNVXuLy         VARCHAR(10)   NULL     CONSTRAINT FK_NKBQ_NVXuLy REFERENCES NHANVIEN(MaNV),
    GhiChu           NVARCHAR(200) NULL,
    CONSTRAINT CK_NKBQ_Nguong CHECK (NhietDoMinApDung IS NULL OR NhietDoMaxApDung IS NULL OR NhietDoMinApDung <= NhietDoMaxApDung)
);
-- Mỗi kho – ngày – buổi định kỳ chỉ có một bản ghi
CREATE UNIQUE INDEX UQ_NKBQ_KhoNgayBuoi ON NHATKYBAOQUAN(MaKho, NgayDo, BuoiDo) WHERE BuoiDo IN ('SANG', 'CHIEU');

CREATE TABLE NHATKYTHAOTAC (
    MaNKTT        BIGINT        IDENTITY(1,1) NOT NULL CONSTRAINT PK_NHATKYTHAOTAC PRIMARY KEY,
    MaNV          VARCHAR(10)   NOT NULL CONSTRAINT FK_NKTT_NV REFERENCES NHANVIEN(MaNV),
    ThoiDiem      DATETIME2(0)  NOT NULL CONSTRAINT DF_NKTT_TD DEFAULT SYSDATETIME(),
    HanhDong      VARCHAR(20)   NOT NULL,
    LoaiDoiTuong  VARCHAR(30)   NOT NULL,
    MaDoiTuong    VARCHAR(30)   NOT NULL,
    KhoaChiTiet   VARCHAR(60)   NULL,
    NoiDungTruoc  NVARCHAR(MAX) NULL,
    NoiDungSau    NVARCHAR(MAX) NULL,
    LyDo          NVARCHAR(200) NULL,
    DiaChiTruyCap VARCHAR(45)   NULL
);

-- Bảng bổ sung: thẻ kho theo cặp kho – vắc xin
CREATE TABLE THEKHO (
    MaTK        BIGINT       IDENTITY(1,1) NOT NULL CONSTRAINT PK_THEKHO PRIMARY KEY,
    MaKho       VARCHAR(10)  NOT NULL,
    MaVX        VARCHAR(10)  NOT NULL,
    ThoiDiem    DATETIME2(0) NOT NULL,
    LoaiChungTu VARCHAR(3)   NOT NULL CONSTRAINT CK_TK_Loai CHECK (LoaiChungTu IN ('PN', 'PX')),
    MaChungTu   VARCHAR(12)  NOT NULL,
    SoDong      INT          NOT NULL,
    BienDong    BIGINT       NOT NULL,
    TonSau      BIGINT       NOT NULL CONSTRAINT CK_TK_TonSau CHECK (TonSau >= 0),
    CONSTRAINT FK_TK_KV FOREIGN KEY (MaKho, MaVX) REFERENCES KHO_VACXIN(MaKho, MaVX)
);
GO
