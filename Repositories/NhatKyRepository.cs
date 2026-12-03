using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

public class NhatKyRepository : RepositoryBase, INhatKyRepository
{
    public NhatKyRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    public Task<List<NhatKyThaoTac>> LayThaoTac(string? hanhDong, string? ngay, string? tuKhoa) =>
        DocDanhSach<NhatKyThaoTac>(@"
            SELECT TOP 300 nk.MaNKTT, nk.ThoiDiem, nv.HoTen, nk.HanhDong, nk.LoaiDoiTuong, nk.MaDoiTuong,
                   nk.NoiDungTruoc, nk.NoiDungSau, nk.LyDo
            FROM NHATKYTHAOTAC nk JOIN NHANVIEN nv ON nk.MaNV = nv.MaNV
            WHERE (@hanhDong IS NULL OR nk.HanhDong = @hanhDong)
              AND (@ngay IS NULL OR CAST(nk.ThoiDiem AS DATE) = @ngay)
              AND (@tuKhoa IS NULL OR nv.HoTen LIKE N'%' + @tuKhoa + N'%' OR nk.MaDoiTuong LIKE '%' + @tuKhoa + '%')
            ORDER BY nk.ThoiDiem DESC, nk.MaNKTT DESC",
            new { hanhDong = Rong(hanhDong), ngay = Rong(ngay), tuKhoa = Rong(tuKhoa) });
}
