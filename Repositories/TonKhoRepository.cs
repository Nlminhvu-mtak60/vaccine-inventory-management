using System.Data;
using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

public class TonKhoRepository : RepositoryBase, ITonKhoRepository
{
    public TonKhoRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    public Task<List<TonKhoLo>> LayTonTheoLo(string? maKho, string? maVX) => DocDanhSach<TonKhoLo>(@"
        SELECT t.MaKho, t.TenKho, t.MaVX, t.TenVX, t.DonViCoSo, t.MaLo, t.SoLo, t.HanSuDung, t.SoNgayConHan,
               t.TrangThaiSuDung, t.TonLo, t.TonDuDieuKien, g.DonGiaBinhQuan
        FROM v_TonKhoLo t LEFT JOIN v_DonGiaLo g ON g.MaLo = t.MaLo
        WHERE t.TonLo > 0 AND (@maKho IS NULL OR t.MaKho = @maKho) AND (@maVX IS NULL OR t.MaVX = @maVX)
        ORDER BY t.MaKho, t.TenVX, t.HanSuDung", new { maKho = Rong(maKho), maVX = Rong(maVX) });

    public Task<List<KhoVacXin>> LayTonTheoVacXin(string? maKho, string? maVX) => DocDanhSach<KhoVacXin>(@"
        SELECT MaKho, TenKho, MaVX, TenVX, DonViCoSo, SoLuongTon, MucTonToiThieu, MucTonToiDa
        FROM v_TonKhoVacXin
        WHERE (@maKho IS NULL OR MaKho = @maKho) AND (@maVX IS NULL OR MaVX = @maVX)
        ORDER BY MaKho, TenVX", new { maKho = Rong(maKho), maVX = Rong(maVX) });

    public Task<List<KhoVacXin>> LayKhoVacXin() =>
        DocDanhSach<KhoVacXin>("SELECT MaKho, MaVX, SoLuongTon, MucTonToiThieu, MucTonToiDa FROM KHO_VACXIN");

    public async Task<bool> DaPhanCong(string maKho, string maVX) =>
        await DocGiaTri<int>("SELECT COUNT(*) FROM KHO_VACXIN WHERE MaKho = @maKho AND MaVX = @maVX", new { maKho, maVX }) > 0;

    /// <summary>Gọi thủ tục sp_DeXuatFEFO (Chương 3): lô hạn gần nhất được đề xuất trước.</summary>
    public Task<List<DeXuatLo>> DeXuatFefo(string maKho, string maVX, long soLuong) =>
        DocDanhSach<DeXuatLo>("dbo.sp_DeXuatFEFO", new { MaKho = maKho, MaVX = maVX, SoLuongCan = soLuong },
            CommandType.StoredProcedure);

    /// <summary>Thẻ kho dùng hàm fn_TheKho (Chương 3); tồn đầu là tồn sau của bút toán cuối cùng trước kỳ.</summary>
    public async Task<TheKho> LayTheKho(string maKho, string maVX, DateTime tu, DateTime den)
    {
        var p = new { maKho, maVX, tu = tu.Date, den = den.Date };
        return new TheKho
        {
            tonDau = await DocGiaTri<long?>(@"
                SELECT TOP 1 TonSau FROM THEKHO WHERE MaKho = @maKho AND MaVX = @maVX AND ThoiDiem < @tu
                ORDER BY ThoiDiem DESC, MaTK DESC", p) ?? 0,
            dong = await DocDanhSach<DongTheKho>(
                "SELECT * FROM dbo.fn_TheKho(@maKho, @maVX, @tu, @den) ORDER BY ThoiDiem, MaChungTu, SoDong", p)
        };
    }
}
