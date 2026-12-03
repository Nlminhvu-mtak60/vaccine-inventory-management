using Dapper;
using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

public class TongQuanRepository : RepositoryBase, ITongQuanRepository
{
    public TongQuanRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    public async Task<BangDieuKhien> LayBangDieuKhien(int soNgayCanhBao)
    {
        await using var con = KetNoi.TaoKetNoi();
        using var m = await con.QueryMultipleAsync(@"
            -- 0. số liệu tổng
            SELECT
              (SELECT ISNULL(SUM(SoLuongTon), 0) FROM KHO_VACXIN) AS TongTon,
              (SELECT COUNT(DISTINCT MaKho) FROM KHO_VACXIN WHERE SoLuongTon > 0) AS SoKhoCoHang,
              (SELECT COUNT(*) FROM v_TonKhoLo WHERE TonLo > 0) AS SoLoConTon,
              (SELECT COUNT(DISTINCT MaVX) FROM v_TonKhoLo WHERE TonLo > 0) AS SoLoaiVacXin,
              (SELECT COUNT(*) FROM v_TonKhoLo WHERE TonLo > 0 AND SoNgayConHan BETWEEN 0 AND @soNgay) AS LoSapHetHan,
              (SELECT COUNT(*) FROM v_TonKhoLo WHERE TonLo > 0 AND (SoNgayConHan < 0 OR TrangThaiSuDung = 'KHOA')) AS LoKhongDuDieuKien,
              (SELECT COUNT(*) FROM KHO_VACXIN WHERE SoLuongTon < MucTonToiThieu) AS DuoiToiThieu,
              (SELECT COUNT(*) FROM v_NhietDo WHERE VuotNguong = 1 AND DaXuLy = 0) AS NhietDoChuaXuLy,
              (SELECT COUNT(*) FROM v_ChungTu WHERE TrangThai = 'NHAP') AS ChoGhiSo;
            -- 1. nhập / xuất 7 ngày gần nhất (theo thẻ kho)
            WITH d AS (SELECT CAST(DATEADD(DAY, -n, CAST(GETDATE() AS DATE)) AS DATE) AS Ngay
                       FROM (VALUES (0),(1),(2),(3),(4),(5),(6)) x(n))
            SELECT d.Ngay,
                   ISNULL(SUM(CASE WHEN t.BienDong > 0 THEN t.BienDong END), 0) AS Nhap,
                   ISNULL(SUM(CASE WHEN t.BienDong < 0 THEN -t.BienDong END), 0) AS Xuat
            FROM d LEFT JOIN THEKHO t ON CAST(t.ThoiDiem AS DATE) = d.Ngay
            GROUP BY d.Ngay ORDER BY d.Ngay;
            -- 2. cơ cấu tồn theo kho
            SELECT k.TenKho, SUM(kv.SoLuongTon) AS Ton
            FROM KHO_VACXIN kv JOIN KHO k ON kv.MaKho = k.MaKho
            GROUP BY k.TenKho HAVING SUM(kv.SoLuongTon) > 0 ORDER BY Ton DESC;
            -- 3. lô sắp hết hạn còn tồn
            SELECT TOP 3 MaKho, TenKho, MaVX, TenVX, DonViCoSo, MaLo, SoLo, HanSuDung, SoNgayConHan,
                   TrangThaiSuDung, TonLo, TonDuDieuKien
            FROM v_TonKhoLo WHERE TonLo > 0 AND SoNgayConHan <= @soNgay ORDER BY HanSuDung;
            -- 4. chứng từ gần đây
            SELECT TOP 6 * FROM v_ChungTu ORDER BY NgayLap DESC, MaPhieu DESC;", new { soNgay = soNgayCanhBao });

        return new BangDieuKhien
        {
            tong = await m.ReadSingleAsync<SoLieuTongQuan>(),
            bayNgay = (await m.ReadAsync<NhapXuatNgay>()).ToList(),
            theoKho = (await m.ReadAsync<TonTheoKho>()).ToList(),
            sapHetHan = (await m.ReadAsync<TonKhoLo>()).ToList(),
            chungTu = (await m.ReadAsync<ChungTuTomTat>()).ToList(),
            soNgayCanhBao = soNgayCanhBao
        };
    }

    public Task<List<ChungTuTomTat>> LayDanhSachChungTu(string? huong, string? trangThai, string? loai) =>
        DocDanhSach<ChungTuTomTat>(@"
            SELECT * FROM v_ChungTu
            WHERE (@huong IS NULL OR Huong = @huong)
              AND (@trangThai IS NULL OR TrangThai = @trangThai)
              AND (@loai IS NULL OR Loai = @loai)
            ORDER BY NgayLap DESC, MaPhieu DESC",
            new { huong = Rong(huong), trangThai = Rong(trangThai), loai = Rong(loai) });
}
