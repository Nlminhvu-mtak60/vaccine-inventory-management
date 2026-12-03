using Microsoft.Extensions.Options;
using VaxStock.Models;
using VaxStock.Repositories;

namespace VaxStock.Services;

public interface ITonKhoService
{
    Task<KetQuaTonKho> LayTonKho(string? maKho, string? maVX);
    Task<KetQuaCanhBao> LayCanhBao();
    Task<TheKho> LayTheKho(string maKho, string maVX, DateTime tu, DateTime den);
}

public class TonKhoService : ITonKhoService
{
    private readonly ITonKhoRepository _tonKho;
    private readonly IBaoQuanRepository _baoQuan;
    private readonly int _soNgayCanhBao;

    public TonKhoService(ITonKhoRepository tonKho, IBaoQuanRepository baoQuan, IOptions<CauHinhCanhBao> cauHinh)
    {
        _tonKho = tonKho;
        _baoQuan = baoQuan;
        _soNgayCanhBao = cauHinh.Value.SoNgayTruocHan;
    }

    public async Task<KetQuaTonKho> LayTonKho(string? maKho, string? maVX)
    {
        var dong = await _tonKho.LayTonTheoLo(maKho, maVX);
        foreach (var d in dong) d.XacDinhTinhTrang(_soNgayCanhBao);     // mỗi lô tự xác định tình trạng
        return new KetQuaTonKho { dong = dong, theoVacXin = await _tonKho.LayTonTheoVacXin(maKho, maVX) };
    }

    public async Task<KetQuaCanhBao> LayCanhBao()
    {
        var lo = await _tonKho.LayTonTheoLo(null, null);
        foreach (var d in lo) d.XacDinhTinhTrang(_soNgayCanhBao);
        return new KetQuaCanhBao
        {
            lo = lo.Where(x => x.CanChuY).OrderBy(x => x.HanSuDung).ToList(),
            tonThap = (await _tonKho.LayTonTheoVacXin(null, null))
                          .Where(x => x.DuoiMucToiThieu).OrderByDescending(x => x.CanBoSung).ToList(),
            nhietDo = await _baoQuan.LayVuotNguongChuaXuLy(),
            soNgay = _soNgayCanhBao
        };
    }

    public Task<TheKho> LayTheKho(string maKho, string maVX, DateTime tu, DateTime den)
    {
        if (string.IsNullOrWhiteSpace(maKho) || string.IsNullOrWhiteSpace(maVX))
            throw new LoiNghiepVu("Phải chọn kho và vắc xin.");
        if (tu > den) throw new LoiNghiepVu("Từ ngày phải trước đến ngày.");
        return _tonKho.LayTheKho(maKho, maVX, tu, den);
    }
}

public interface ITongQuanService
{
    Task<BangDieuKhien> LayBangDieuKhien();
    Task<List<ChungTuTomTat>> LayDanhSachChungTu(string? huong, string? trangThai, string? loai);
}

public class TongQuanService : ITongQuanService
{
    private readonly ITongQuanRepository _tongQuan;
    private readonly int _soNgayCanhBao;

    public TongQuanService(ITongQuanRepository tongQuan, IOptions<CauHinhCanhBao> cauHinh)
    {
        _tongQuan = tongQuan;
        _soNgayCanhBao = cauHinh.Value.SoNgayTruocHan;
    }

    public async Task<BangDieuKhien> LayBangDieuKhien()
    {
        var bdk = await _tongQuan.LayBangDieuKhien(_soNgayCanhBao);
        foreach (var d in bdk.sapHetHan) d.XacDinhTinhTrang(_soNgayCanhBao);
        return bdk;
    }

    public Task<List<ChungTuTomTat>> LayDanhSachChungTu(string? huong, string? trangThai, string? loai) =>
        _tongQuan.LayDanhSachChungTu(huong, trangThai, loai);
}
