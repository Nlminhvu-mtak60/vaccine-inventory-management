using Dapper;
using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

public class BaoQuanRepository : RepositoryBase, IBaoQuanRepository
{
    public BaoQuanRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    public async Task<TongHopBaoQuan> TongHop(string? maKho)
    {
        var p = new { maKho = Rong(maKho) };
        return new TongHopBaoQuan
        {
            moiNhat = await DocDanhSach<KhoMoiNhat>(@"
                SELECT k.MaKho, k.TenKho, k.NhietDoMin, k.NhietDoMax, k.DoAmMax, n.NgayDo, n.GioDo, n.NhietDo, n.DoAm, n.VuotNguong
                FROM KHO k
                OUTER APPLY (SELECT TOP 1 * FROM v_NhietDo v WHERE v.MaKho = k.MaKho ORDER BY v.NgayDo DESC, v.GioDo DESC) n
                WHERE k.TrangThaiKho = 'HOAT_DONG' ORDER BY k.MaKho"),
            nhatKy = await DocDanhSach<LanDoNhietDo>(@"
                SELECT TOP 100 * FROM v_NhietDo WHERE (@maKho IS NULL OR MaKho = @maKho)
                ORDER BY NgayDo DESC, GioDo DESC", p),
            theoNgay = await DocDanhSach<NhietDoTheoNgay>(@"
                SELECT TOP 14 NgayDo, CAST(AVG(NhietDo) AS DECIMAL(4,1)) AS NhietDoTB, MAX(NhietDo) AS CaoNhat,
                       MAX(CAST(VuotNguong AS INT)) AS CoVuot
                FROM v_NhietDo WHERE MaKho = ISNULL(@maKho, 'K01')
                GROUP BY NgayDo ORDER BY NgayDo DESC", p)
        };
    }

    /// <summary>Tất cả lần đo của một kho trong tháng (kèm ngưỡng áp dụng tại từng lần đo) để lập sổ tháng.</summary>
    public async Task<SoNhietDoThang?> LaySoThang(string maKho, int thang, int nam)
    {
        var so = await DocMot<SoNhietDoThang>(
            "SELECT MaKho, TenKho, ViTri, LoaiKho FROM KHO WHERE MaKho = @maKho", new { maKho });
        if (so is null) return null;
        so.Thang = thang;
        so.Nam = nam;
        var tu = new DateTime(nam, thang, 1);
        so.lanDo = await DocDanhSach<LanDoNhietDo>(@"
            SELECT * FROM v_NhietDo
            WHERE MaKho = @maKho AND NgayDo >= @tu AND NgayDo < @den
            ORDER BY NgayDo, GioDo", new { maKho, tu, den = tu.AddMonths(1) });
        return so;
    }

    public Task<List<LanDoNhietDo>> LayVuotNguongChuaXuLy() => DocDanhSach<LanDoNhietDo>(@"
        SELECT * FROM v_NhietDo WHERE VuotNguong = 1 AND DaXuLy = 0 ORDER BY NgayDo DESC, GioDo DESC");

    /// <summary>
    /// Ghi lần đo. Ngưỡng áp dụng để trống: trigger trg_NKBQ_CanhBao tự điền theo cấu hình kho,
    /// sau đó đọc lại cờ VuotNguong từ view.
    /// </summary>
    public Task<KetQuaLanDo> Them(LanDoMoi d, string maNV) => TrongGiaoDich(async (con, tx) =>
    {
        var ma = await SinhMaMoi(con, tx, "NHATKYBAOQUAN", "MaNKBQ", "NK", 4);
        await con.ExecuteAsync(@"
            INSERT INTO NHATKYBAOQUAN (MaNKBQ, MaKho, NgayDo, GioDo, BuoiDo, NhietDo, DoAm, MaNVGhi, GhiChu)
            VALUES (@ma, @MaKho, @NgayDo, @gio, @BuoiDo, @NhietDo, @DoAm, @maNV, @GhiChu)",
            new { ma, d.MaKho, NgayDo = d.NgayDo.Date, gio = d.LayGioDo(), d.BuoiDo, d.NhietDo, d.DoAm, maNV, d.GhiChu }, tx);
        var vuot = await con.ExecuteScalarAsync<bool>("SELECT VuotNguong FROM v_NhietDo WHERE MaNKBQ = @ma", new { ma }, tx);
        return new KetQuaLanDo { MaNKBQ = ma, VuotNguong = vuot };
    });

    public async Task<bool> GhiXuLy(string maNKBQ, string bienPhap, string maNV) => await ThucThi(@"
        UPDATE NHATKYBAOQUAN SET BienPhapXuLy = @bienPhap, ThoiDiemXuLy = SYSDATETIME(), MaNVXuLy = @maNV
        WHERE MaNKBQ = @maNKBQ AND BienPhapXuLy IS NULL", new { maNKBQ, bienPhap, maNV }) > 0;
}
