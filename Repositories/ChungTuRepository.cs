using System.Data.Common;
using Dapper;
using Microsoft.Data.SqlClient;
using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

/// <summary>
/// Lớp trừu tượng dùng chung cho phiếu nhập và phiếu xuất (mẫu Template Method):
/// quy trình lưu phiếu (sinh mã → ghi phần đầu → xóa dòng cũ → ghi các dòng → nhật ký) được viết một lần ở đây,
/// còn câu SQL riêng của từng loại phiếu do lớp con cung cấp qua các thành viên abstract.
/// </summary>
public abstract class ChungTuRepository<TPhieu, TDong> : RepositoryBase, IChungTuRepository<TPhieu>
    where TPhieu : ChungTu<TDong>
    where TDong : DongChungTu
{
    protected ChungTuRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    // ---------- Lớp con khai báo
    protected abstract string Bang { get; }            // PHIEUNHAP / PHIEUXUAT
    protected abstract string BangChiTiet { get; }     // CHITIETPHIEUNHAP / CHITIETPHIEUXUAT
    protected abstract string CotMa { get; }           // MaPN / MaPX
    protected abstract string TienTo { get; }          // PN / PX
    protected abstract string ThuTucGhiSo { get; }
    protected abstract string ThuTucHuy { get; }
    protected abstract string SqlLayPhieu { get; }
    protected abstract string SqlLayDong { get; }
    protected abstract Task ThemPhanDau(SqlConnection con, DbTransaction tx, TPhieu phieu, string maNV);
    protected abstract Task<int> SuaPhanDau(SqlConnection con, DbTransaction tx, TPhieu phieu);
    protected abstract Task ThemDong(SqlConnection con, DbTransaction tx, string ma, TDong dong);

    // ---------- Phần dùng chung
    public async Task<TPhieu?> LayTheoMa(string ma)
    {
        var phieu = await DocMot<TPhieu>(SqlLayPhieu, new { ma });
        if (phieu is null) return null;
        phieu.Dong = await DocDanhSach<TDong>(SqlLayDong, new { ma });
        return phieu;
    }

    public Task<string> Luu(TPhieu phieu, string maNV) => TrongGiaoDich(async (con, tx) =>
    {
        string ma;
        if (phieu.MaPhieu is null)
        {
            ma = await SinhMaMoi(con, tx, Bang, CotMa, TienTo, 3);
            phieu.GanMa(ma);
            await ThemPhanDau(con, tx, phieu, maNV);
        }
        else
        {
            ma = phieu.MaPhieu;
            if (await SuaPhanDau(con, tx, phieu) == 0)
                throw new LoiNghiepVu("Chỉ sửa được phiếu đang ở trạng thái nháp.");
            await con.ExecuteAsync($"DELETE FROM {BangChiTiet} WHERE {CotMa} = @ma", new { ma }, tx);
        }
        foreach (var d in phieu.Dong)
            await ThemDong(con, tx, ma, d);
        await GhiNhatKy(con, tx, maNV, "LUU_NHAP", Bang, ma, null, $"{phieu.Dong.Count} dòng");
        return ma;
    });

    /// <summary>Ghi sổ bằng thủ tục của Chương 3 (sp_GhiSoPhieuNhap / sp_GhiSoPhieuXuat).</summary>
    public Task GhiSo(string ma, string maNVXacNhan)
    {
        var p = new DynamicParameters();
        p.Add(CotMa, ma);
        p.Add("MaNVXacNhan", maNVXacNhan);
        return GoiThuTuc(ThuTucGhiSo, p);
    }

    /// <summary>Hủy / hoàn tác bằng thủ tục (sp_HuyPhieuNhap / sp_HuyPhieuXuat).</summary>
    public Task Huy(string ma, string maNV, string lyDo)
    {
        var p = new DynamicParameters();
        p.Add(CotMa, ma);
        p.Add("MaNV", maNV);
        p.Add("LyDo", lyDo);
        return GoiThuTuc(ThuTucHuy, p);
    }
}

/// <summary>Phiếu nhập: chỉ khai báo phần SQL riêng.</summary>
public class PhieuNhapRepository : ChungTuRepository<PhieuNhap, DongPhieuNhap>
{
    public PhieuNhapRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    protected override string Bang => "PHIEUNHAP";
    protected override string BangChiTiet => "CHITIETPHIEUNHAP";
    protected override string CotMa => "MaPN";
    protected override string TienTo => "PN";
    protected override string ThuTucGhiSo => "dbo.sp_GhiSoPhieuNhap";
    protected override string ThuTucHuy => "dbo.sp_HuyPhieuNhap";

    protected override string SqlLayPhieu => @"
        SELECT pn.MaPN, pn.LoaiNhap, pn.MaNCC, ncc.TenNCC, pn.MaDVN, dvn.TenDVN, pn.NgayLap, pn.NgayTiepNhan, pn.SoChungTuGiao, pn.NguoiGiao,
               pn.LyDoNhap, pn.TrangThai, pn.ThoiDiemGhiSo, pn.MaNVLap, pn.MaNVThuKho, pn.MaNVKeToan, pn.MaNVLanhDao, nl.HoTen AS NguoiLap, nx.HoTen AS NguoiXacNhan,
               tk.HoTen AS ThuKho, kt.HoTen AS KeToan, ld.HoTen AS LanhDao,
               pn.LyDoHuy, pn.ThoiDiemHuy, pn.GhiChu, pn.TongTien
        FROM PHIEUNHAP pn
        LEFT JOIN NHACUNGCAP ncc ON pn.MaNCC = ncc.MaNCC
        LEFT JOIN DONVINHAN dvn ON pn.MaDVN = dvn.MaDVN
        JOIN NHANVIEN nl ON pn.MaNVLap = nl.MaNV
        LEFT JOIN NHANVIEN nx ON pn.MaNVXacNhan = nx.MaNV
        LEFT JOIN NHANVIEN tk ON pn.MaNVThuKho = tk.MaNV
        LEFT JOIN NHANVIEN kt ON pn.MaNVKeToan = kt.MaNV
        LEFT JOIN NHANVIEN ld ON pn.MaNVLanhDao = ld.MaNV
        WHERE pn.MaPN = @ma";

    protected override string SqlLayDong => @"
        SELECT ct.SoDong, ct.MaLo, l.SoLo, l.HanSuDung, ct.MaVX, v.TenVX, ct.MaDonVi, dv.TenDonVi, ct.HeSoQuyDoi,
               ct.MaKho, k.TenKho, ct.SoLuongNhap AS SoLuong, ct.SoLuongCoSo, ct.DonGiaNhap AS DonGia, ct.ThanhTien, ct.GhiChu,
               ct.KetQuaKiemNhap
        FROM CHITIETPHIEUNHAP ct
        JOIN LOVACXIN l ON ct.MaLo = l.MaLo
        JOIN VACXIN v ON ct.MaVX = v.MaVX
        JOIN DONVIQUYDOI dv ON ct.MaVX = dv.MaVX AND ct.MaDonVi = dv.MaDonVi
        JOIN KHO k ON ct.MaKho = k.MaKho
        WHERE ct.MaPN = @ma ORDER BY ct.SoDong";

    protected override Task ThemPhanDau(SqlConnection con, DbTransaction tx, PhieuNhap p, string maNV) => con.ExecuteAsync(@"
        INSERT INTO PHIEUNHAP (MaPN, LoaiNhap, MaNCC, MaDVN, NgayLap, NgayTiepNhan, SoChungTuGiao, NguoiGiao, LyDoNhap, GhiChu, MaNVLap,
                               MaNVThuKho, MaNVKeToan, MaNVLanhDao)
        VALUES (@MaPN, @LoaiNhap, @MaNCC, @MaDVN, @NgayLap, @NgayTiepNhan, @SoChungTuGiao, @NguoiGiao, @LyDoNhap, @GhiChu, @maNV,
                @MaNVThuKho, @MaNVKeToan, @MaNVLanhDao)",
        new { p.MaPN, p.LoaiNhap, p.MaNCC, p.MaDVN, NgayLap = p.NgayLap.Date, NgayTiepNhan = p.NgayTiepNhan?.Date,
              p.SoChungTuGiao, p.NguoiGiao, p.LyDoNhap, p.GhiChu, maNV, p.MaNVThuKho, p.MaNVKeToan, p.MaNVLanhDao }, tx);

    protected override Task<int> SuaPhanDau(SqlConnection con, DbTransaction tx, PhieuNhap p) => con.ExecuteAsync(@"
        UPDATE PHIEUNHAP SET LoaiNhap = @LoaiNhap, MaNCC = @MaNCC, MaDVN = @MaDVN, NgayLap = @NgayLap, NgayTiepNhan = @NgayTiepNhan,
               SoChungTuGiao = @SoChungTuGiao, NguoiGiao = @NguoiGiao, LyDoNhap = @LyDoNhap, GhiChu = @GhiChu,
               MaNVThuKho = @MaNVThuKho, MaNVKeToan = @MaNVKeToan, MaNVLanhDao = @MaNVLanhDao
        WHERE MaPN = @MaPN AND TrangThai = 'NHAP'",
        new { p.MaPN, p.LoaiNhap, p.MaNCC, p.MaDVN, NgayLap = p.NgayLap.Date, NgayTiepNhan = p.NgayTiepNhan?.Date,
              p.SoChungTuGiao, p.NguoiGiao, p.LyDoNhap, p.GhiChu, p.MaNVThuKho, p.MaNVKeToan, p.MaNVLanhDao }, tx);

    protected override Task ThemDong(SqlConnection con, DbTransaction tx, string ma, DongPhieuNhap d) => con.ExecuteAsync(@"
        INSERT INTO CHITIETPHIEUNHAP (MaPN, SoDong, MaLo, MaVX, MaDonVi, MaKho, SoLuongNhap, HeSoQuyDoi, SoLuongCoSo, DonGiaNhap, GhiChu, KetQuaKiemNhap)
        VALUES (@ma, @SoDong, @MaLo, @MaVX, @MaDonVi, @MaKho, @SoLuong, @HeSoQuyDoi, @SoLuongCoSo, @DonGia, @GhiChu, @KetQuaKiemNhap)",
        new { ma, d.SoDong, d.MaLo, d.MaVX, d.MaDonVi, d.MaKho, d.SoLuong, d.HeSoQuyDoi, d.SoLuongCoSo, DonGia = d.DonGia ?? 0m, d.GhiChu, d.KetQuaKiemNhap }, tx);
}

/// <summary>Phiếu xuất: chỉ khai báo phần SQL riêng.</summary>
public class PhieuXuatRepository : ChungTuRepository<PhieuXuat, DongPhieuXuat>
{
    public PhieuXuatRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    protected override string Bang => "PHIEUXUAT";
    protected override string BangChiTiet => "CHITIETPHIEUXUAT";
    protected override string CotMa => "MaPX";
    protected override string TienTo => "PX";
    protected override string ThuTucGhiSo => "dbo.sp_GhiSoPhieuXuat";
    protected override string ThuTucHuy => "dbo.sp_HuyPhieuXuat";

    protected override string SqlLayPhieu => @"
        SELECT px.MaPX, px.LoaiXuat, px.MaDVN, dvn.TenDVN, px.MaNCC, ncc.TenNCC, px.NgayLap, px.NguoiNhan, px.LyDoXuat, px.SoQuyetDinhHuy,
               px.TrangThai, px.ThoiDiemGhiSo, px.MaNVLap, px.MaNVThuKho, px.MaNVKeToan, px.MaNVLanhDao, nl.HoTen AS NguoiLap, nx.HoTen AS NguoiXacNhan,
               tk.HoTen AS ThuKho, kt.HoTen AS KeToan, ld.HoTen AS LanhDao,
               px.LyDoHuyPhieu, px.ThoiDiemHuyPhieu, px.GhiChu, px.TongTien
        FROM PHIEUXUAT px
        LEFT JOIN DONVINHAN dvn ON px.MaDVN = dvn.MaDVN
        LEFT JOIN NHACUNGCAP ncc ON px.MaNCC = ncc.MaNCC
        JOIN NHANVIEN nl ON px.MaNVLap = nl.MaNV
        LEFT JOIN NHANVIEN nx ON px.MaNVXacNhan = nx.MaNV
        LEFT JOIN NHANVIEN tk ON px.MaNVThuKho = tk.MaNV
        LEFT JOIN NHANVIEN kt ON px.MaNVKeToan = kt.MaNV
        LEFT JOIN NHANVIEN ld ON px.MaNVLanhDao = ld.MaNV
        WHERE px.MaPX = @ma";

    protected override string SqlLayDong => @"
        SELECT ct.SoDong, ct.MaLo, l.SoLo, l.HanSuDung, ct.MaVX, v.TenVX, ct.MaDonVi, dv.TenDonVi, ct.HeSoQuyDoi,
               ct.MaKho, k.TenKho, ct.SoLuongXuat AS SoLuong, ct.SoLuongCoSo, ct.DonGiaXuat AS DonGia, ct.ThanhTien,
               ct.LyDoChonLo, ct.GhiChu
        FROM CHITIETPHIEUXUAT ct
        JOIN LOVACXIN l ON ct.MaLo = l.MaLo
        JOIN VACXIN v ON ct.MaVX = v.MaVX
        JOIN DONVIQUYDOI dv ON ct.MaVX = dv.MaVX AND ct.MaDonVi = dv.MaDonVi
        JOIN KHO k ON ct.MaKho = k.MaKho
        WHERE ct.MaPX = @ma ORDER BY ct.SoDong";

    protected override Task ThemPhanDau(SqlConnection con, DbTransaction tx, PhieuXuat p, string maNV) => con.ExecuteAsync(@"
        INSERT INTO PHIEUXUAT (MaPX, LoaiXuat, MaDVN, MaNCC, NgayLap, NguoiNhan, LyDoXuat, SoQuyetDinhHuy, GhiChu, MaNVLap,
                               MaNVThuKho, MaNVKeToan, MaNVLanhDao)
        VALUES (@MaPX, @LoaiXuat, @MaDVN, @MaNCC, @NgayLap, @NguoiNhan, @LyDoXuat, @SoQuyetDinhHuy, @GhiChu, @maNV,
                @MaNVThuKho, @MaNVKeToan, @MaNVLanhDao)",
        new { p.MaPX, p.LoaiXuat, p.MaDVN, p.MaNCC, NgayLap = p.NgayLap.Date, p.NguoiNhan, p.LyDoXuat, p.SoQuyetDinhHuy, p.GhiChu, maNV,
              p.MaNVThuKho, p.MaNVKeToan, p.MaNVLanhDao }, tx);

    protected override Task<int> SuaPhanDau(SqlConnection con, DbTransaction tx, PhieuXuat p) => con.ExecuteAsync(@"
        UPDATE PHIEUXUAT SET LoaiXuat = @LoaiXuat, MaDVN = @MaDVN, MaNCC = @MaNCC, NgayLap = @NgayLap, NguoiNhan = @NguoiNhan,
               LyDoXuat = @LyDoXuat, SoQuyetDinhHuy = @SoQuyetDinhHuy, GhiChu = @GhiChu,
               MaNVThuKho = @MaNVThuKho, MaNVKeToan = @MaNVKeToan, MaNVLanhDao = @MaNVLanhDao
        WHERE MaPX = @MaPX AND TrangThai = 'NHAP'",
        new { p.MaPX, p.LoaiXuat, p.MaDVN, p.MaNCC, NgayLap = p.NgayLap.Date, p.NguoiNhan, p.LyDoXuat, p.SoQuyetDinhHuy, p.GhiChu,
              p.MaNVThuKho, p.MaNVKeToan, p.MaNVLanhDao }, tx);

    protected override Task ThemDong(SqlConnection con, DbTransaction tx, string ma, DongPhieuXuat d) => con.ExecuteAsync(@"
        INSERT INTO CHITIETPHIEUXUAT (MaPX, SoDong, MaLo, MaVX, MaDonVi, MaKho, SoLuongXuat, HeSoQuyDoi, SoLuongCoSo, DonGiaXuat, LyDoChonLo, GhiChu)
        VALUES (@ma, @SoDong, @MaLo, @MaVX, @MaDonVi, @MaKho, @SoLuong, @HeSoQuyDoi, @SoLuongCoSo, @DonGia, @LyDoChonLo, @GhiChu)",
        new { ma, d.SoDong, d.MaLo, d.MaVX, d.MaDonVi, d.MaKho, d.SoLuong, d.HeSoQuyDoi, d.SoLuongCoSo, DonGia = d.DonGia ?? 0m, d.LyDoChonLo, d.GhiChu }, tx);
}
