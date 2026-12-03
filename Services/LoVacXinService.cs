using VaxStock.Models;
using VaxStock.Repositories;

namespace VaxStock.Services;

public interface ILoVacXinService
{
    Task<List<LoVacXin>> LayTatCa();
    Task<ChiTietLo> LayChiTiet(string maLo);
    Task<string> Them(LoVacXin lo, NguoiDungHienTai nguoiDung);
    Task KhoaMo(string maLo, KhoaLoYeuCau yc, NguoiDungHienTai nguoiDung);
}

public class LoVacXinService : ILoVacXinService
{
    private readonly ILoVacXinRepository _lo;

    public LoVacXinService(ILoVacXinRepository lo)
    {
        _lo = lo;
    }

    public Task<List<LoVacXin>> LayTatCa() => _lo.LayTatCa();

    public Task<ChiTietLo> LayChiTiet(string maLo) => _lo.LayChiTiet(maLo);

    public async Task<string> Them(LoVacXin lo, NguoiDungHienTai nguoiDung)
    {
        lo.KiemTraKhaiBao();
        return await _lo.Them(lo, nguoiDung.MaNV);
    }

    public async Task KhoaMo(string maLo, KhoaLoYeuCau yc, NguoiDungHienTai nguoiDung)
    {
        if (yc.Khoa && string.IsNullOrWhiteSpace(yc.LyDo)) throw new LoiNghiepVu("Đưa lô vào biệt trữ phải ghi lý do.");
        if (!yc.Khoa) nguoiDung.YeuCauQuyenXacNhan();   // QT.KD.01: chỉ người có thẩm quyền mới cho lô ra khỏi biệt trữ
        await _lo.KhoaMo(maLo, yc.Khoa, yc.LyDo, nguoiDung.MaNV);
    }
}
