using System.Data;
using Dapper;
using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

/// <summary>Báo cáo dùng các thủ tục, hàm của Chương 3.</summary>
public class BaoCaoRepository : RepositoryBase, IBaoCaoRepository
{
    public BaoCaoRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    public Task<List<DongNhapXuatTon>> NhapXuatTon(DateTime tu, DateTime den, string? maKho) =>
        DocDanhSach<DongNhapXuatTon>("dbo.sp_BaoCaoNhapXuatTon",
            new { TuNgay = tu.Date, DenNgay = den.Date, MaKho = Rong(maKho) }, CommandType.StoredProcedure);

    /// <summary>sp_ThongKeCapPhat có hai tham số OUTPUT nên dùng DynamicParameters.</summary>
    public async Task<ThongKeCapPhat> LayThongKeCapPhat(int thang, int nam)
    {
        var p = new DynamicParameters();
        p.Add("Thang", thang);
        p.Add("Nam", nam);
        p.Add("TongLieu", dbType: DbType.Int64, direction: ParameterDirection.Output);
        p.Add("TongGiaTri", dbType: DbType.Decimal, direction: ParameterDirection.Output, precision: 18, scale: 2);
        var dong = await DocDanhSach<DongCapPhat>("dbo.sp_ThongKeCapPhat", p, CommandType.StoredProcedure);
        return new ThongKeCapPhat
        {
            dong = dong,
            TongLieu = p.Get<long?>("TongLieu") ?? 0,
            TongGiaTri = p.Get<decimal?>("TongGiaTri") ?? 0
        };
    }

    public async Task<BaoCaoGiaTri> GiaTriTon() => new()
    {
        theoKho = await DocDanhSach<GiaTriKho>(
            "SELECT MaKho, TenKho, ISNULL(dbo.fn_GiaTriTonKho(MaKho), 0) AS GiaTriTon FROM KHO ORDER BY MaKho"),
        theoLo = await DocDanhSach<GiaTriLo>(@"
            SELECT l.SoLo, v.TenVX, g.LuongTon, v.DonViCoSo, g.DonGiaBinhQuan, g.GiaTriTon
            FROM v_DonGiaLo g JOIN LOVACXIN l ON g.MaLo = l.MaLo JOIN VACXIN v ON l.MaVX = v.MaVX
            WHERE g.LuongTon > 0 ORDER BY g.GiaTriTon DESC")
    };
}
