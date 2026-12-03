using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

public interface IPhanTichAiRepository
{
    Task<List<VacXin>> LayVacXinHoatDong();
    Task<List<DongCapPhatLichSu>> LayLichSuCapPhat();
    Task<List<TonKhoLo>> LayTonKhaDungTheoLo();
    Task<List<LanDoNhietDo>> LayNhatKyNhietDo(string? maKho);
}

public class PhanTichAiRepository : RepositoryBase, IPhanTichAiRepository
{
    public PhanTichAiRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    public Task<List<VacXin>> LayVacXinHoatDong() => DocDanhSach<VacXin>(@"
        SELECT MaVX, TenVX, DonViCoSo, TrangThaiHoatDong
        FROM VACXIN
        WHERE TrangThaiHoatDong = 1
        ORDER BY MaVX");

    public Task<List<DongCapPhatLichSu>> LayLichSuCapPhat() => DocDanhSach<DongCapPhatLichSu>(@"
        SELECT ct.MaVX, CAST(px.ThoiDiemGhiSo AS DATE) AS NgayGhiSo, SUM(CAST(ct.SoLuongCoSo AS BIGINT)) AS SoLuongCoSo
        FROM PHIEUXUAT px
        JOIN CHITIETPHIEUXUAT ct ON ct.MaPX = px.MaPX
        WHERE px.TrangThai = 'DA_GHI_SO' AND px.LoaiXuat = 'CAP_PHAT' AND px.ThoiDiemGhiSo IS NOT NULL
        GROUP BY ct.MaVX, CAST(px.ThoiDiemGhiSo AS DATE)
        ORDER BY NgayGhiSo");

    public Task<List<TonKhoLo>> LayTonKhaDungTheoLo() => DocDanhSach<TonKhoLo>(@"
        SELECT MaKho, TenKho, MaVX, TenVX, DonViCoSo, MaLo, SoLo, HanSuDung,
               TrangThaiSuDung, TonLo, SoNgayConHan
        FROM v_TonKhoLo
        WHERE TonLo > 0 AND TrangThaiSuDung = 'CHO_PHEP' AND SoNgayConHan >= 0
        ORDER BY MaVX, HanSuDung, MaLo");

    public Task<List<LanDoNhietDo>> LayNhatKyNhietDo(string? maKho) => DocDanhSach<LanDoNhietDo>(@"
        SELECT MaNKBQ, MaKho, TenKho, NgayDo, GioDo, BuoiDo, NhietDo, DoAm,
               NhietDoMinApDung, NhietDoMaxApDung, DoAmMaxApDung, VuotNguong, DaXuLy, BienPhapXuLy
        FROM v_NhietDo
        WHERE (@maKho IS NULL OR MaKho = @maKho)
        ORDER BY MaKho, NgayDo ASC, GioDo ASC", new { maKho = Rong(maKho) });
}
