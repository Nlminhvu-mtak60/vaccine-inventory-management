using VaxStock.Models;
using VaxStock.Repositories;

namespace VaxStock.Services;

public interface IBaoQuanService
{
    Task<TongHopBaoQuan> TongHop(string? maKho);
    Task<SoNhietDoThang> LaySoThang(string maKho, int thang, int nam);
    Task<KetQuaLanDo> GhiLanDo(LanDoMoi lanDo, NguoiDungHienTai nguoiDung);
    Task GhiXuLy(string maNKBQ, string bienPhap, NguoiDungHienTai nguoiDung);
}

public class BaoQuanService : IBaoQuanService
{
    private readonly IBaoQuanRepository _baoQuan;

    public BaoQuanService(IBaoQuanRepository baoQuan)
    {
        _baoQuan = baoQuan;
    }

    public Task<TongHopBaoQuan> TongHop(string? maKho) => _baoQuan.TongHop(maKho);

    public async Task<SoNhietDoThang> LaySoThang(string maKho, int thang, int nam)
    {
        if (string.IsNullOrWhiteSpace(maKho)) throw new LoiNghiepVu("Phải chọn kho.");
        if (thang is < 1 or > 12 || nam is < 2000 or > 2100) throw new LoiNghiepVu("Tháng hoặc năm không hợp lệ.");
        return await _baoQuan.LaySoThang(maKho, thang, nam) ?? throw new LoiNghiepVu($"Không tìm thấy kho {maKho}.");
    }

    public async Task<KetQuaLanDo> GhiLanDo(LanDoMoi lanDo, NguoiDungHienTai nguoiDung)
    {
        lanDo.KiemTraHopLe();
        return await _baoQuan.Them(lanDo, nguoiDung.MaNV);
    }

    public async Task GhiXuLy(string maNKBQ, string bienPhap, NguoiDungHienTai nguoiDung)
    {
        if (string.IsNullOrWhiteSpace(bienPhap)) throw new LoiNghiepVu("Phải ghi biện pháp xử lý.");
        if (!await _baoQuan.GhiXuLy(maNKBQ, bienPhap.Trim(), nguoiDung.MaNV))
            throw new LoiNghiepVu("Lần đo không tồn tại hoặc đã được xử lý.");
    }
}

public interface IBaoCaoService
{
    Task<List<DongNhapXuatTon>> NhapXuatTon(DateTime tu, DateTime den, string? maKho);
    Task<ThongKeCapPhat> LayThongKeCapPhat(int thang, int nam);
    Task<BaoCaoGiaTri> GiaTriTon();
    Task<List<NhatKyThaoTac>> NhatKy(string? hanhDong, string? ngay, string? tuKhoa);
}

public class BaoCaoService : IBaoCaoService
{
    private readonly IBaoCaoRepository _baoCao;
    private readonly INhatKyRepository _nhatKy;

    public BaoCaoService(IBaoCaoRepository baoCao, INhatKyRepository nhatKy)
    {
        _baoCao = baoCao;
        _nhatKy = nhatKy;
    }

    public Task<List<DongNhapXuatTon>> NhapXuatTon(DateTime tu, DateTime den, string? maKho)
    {
        if (tu > den) throw new LoiNghiepVu("Từ ngày phải trước đến ngày.");
        return _baoCao.NhapXuatTon(tu, den, maKho);
    }

    public Task<ThongKeCapPhat> LayThongKeCapPhat(int thang, int nam)
    {
        if (thang is < 1 or > 12) throw new LoiNghiepVu("Tháng phải từ 1 đến 12.");
        return _baoCao.LayThongKeCapPhat(thang, nam);
    }

    public Task<BaoCaoGiaTri> GiaTriTon() => _baoCao.GiaTriTon();

    public Task<List<NhatKyThaoTac>> NhatKy(string? hanhDong, string? ngay, string? tuKhoa) =>
        _nhatKy.LayThaoTac(hanhDong, ngay, tuKhoa);
}
