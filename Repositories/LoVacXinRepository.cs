using Dapper;
using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

public class LoVacXinRepository : RepositoryBase, ILoVacXinRepository
{
    private const string SqlChon = @"
        SELECT l.MaLo, l.SoLo, l.MaVX, v.TenVX, l.NgaySanXuat, l.HanSuDung, l.TrangThaiSuDung, l.LyDoTrangThai,
               l.ThoiDiemCapNhatTrangThai, l.MaNVCapNhat, nv.HoTen AS NguoiCapNhat,
               dbo.fn_MucCanhBaoHan(l.MaLo, CAST(GETDATE() AS DATE)) AS MucCanhBao,
               ISNULL((SELECT SUM(TonLo) FROM v_TonKhoLo t WHERE t.MaLo = l.MaLo), 0) AS TongTon,
               g.DonGiaBinhQuan
        FROM LOVACXIN l
        JOIN VACXIN v    ON l.MaVX = v.MaVX
        JOIN NHANVIEN nv ON l.MaNVCapNhat = nv.MaNV
        LEFT JOIN v_DonGiaLo g ON g.MaLo = l.MaLo";

    public LoVacXinRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    public Task<List<LoVacXin>> LayTatCa() => DocDanhSach<LoVacXin>(SqlChon + " ORDER BY l.HanSuDung");

    public Task<LoVacXin?> LayTheoMa(string maLo) => DocMot<LoVacXin>(SqlChon + " WHERE l.MaLo = @maLo", new { maLo });

    public async Task<ChiTietLo> LayChiTiet(string maLo) => new()
    {
        ton = await DocDanhSach<TonCuaLo>("SELECT TenKho, TonLo FROM v_TonKhoLo WHERE MaLo = @maLo AND TonLo <> 0", new { maLo }),
        lichSu = await DocDanhSach<LichSuLo>(@"
            SELECT N'Nhập' AS Huong, c.MaPN AS MaPhieu, c.ThoiDiemGhiSo, c.TenKho, c.SoLuongCoSo, t.DoiTac
            FROM v_ChiTietNhap c JOIN v_ChungTu t ON t.Huong = 'NHAP' AND t.MaPhieu = c.MaPN
            WHERE c.MaLo = @maLo
            UNION ALL
            SELECT N'Xuất', c.MaPX, c.ThoiDiemGhiSo, c.TenKho, -c.SoLuongCoSo, t.DoiTac
            FROM v_ChiTietXuat c JOIN v_ChungTu t ON t.Huong = 'XUAT' AND t.MaPhieu = c.MaPX
            WHERE c.MaLo = @maLo
            ORDER BY ThoiDiemGhiSo", new { maLo })
    };

    public Task<decimal?> DonGiaBinhQuan(string maLo) =>
        DocGiaTri<decimal?>("SELECT DonGiaBinhQuan FROM v_DonGiaLo WHERE MaLo = @maLo", new { maLo });

    public Task<string> Them(LoVacXin lo, string maNV) => TrongGiaoDich(async (con, tx) =>
    {
        var maLo = await SinhMaMoi(con, tx, "LOVACXIN", "MaLo", "LO", 2);
        await con.ExecuteAsync(@"
            INSERT INTO LOVACXIN (MaLo, MaVX, SoLo, NgaySanXuat, HanSuDung, ThoiDiemCapNhatTrangThai, MaNVCapNhat)
            VALUES (@maLo, @MaVX, @SoLo, @NgaySanXuat, @HanSuDung, SYSDATETIME(), @maNV)",
            new { maLo, lo.MaVX, lo.SoLo, NgaySanXuat = lo.NgaySanXuat.Date, HanSuDung = lo.HanSuDung.Date, maNV }, tx);
        await GhiNhatKy(con, tx, maNV, "THEM", "LOVACXIN", maLo, null, $"{lo.MaVX} – {lo.SoLo}");
        return maLo;
    });

    /// <summary>Gọi thủ tục sp_KhoaMoLo (Chương 3): cập nhật trạng thái và ghi nhật ký trong một giao dịch.</summary>
    public Task KhoaMo(string maLo, bool khoa, string? lyDo, string maNV) =>
        GoiThuTuc("dbo.sp_KhoaMoLo", new { MaLo = maLo, MaNV = maNV, Khoa = khoa, LyDo = lyDo });
}
