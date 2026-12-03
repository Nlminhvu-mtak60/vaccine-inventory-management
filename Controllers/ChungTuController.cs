using Microsoft.AspNetCore.Mvc;
using VaxStock.Models;
using VaxStock.Services;

namespace VaxStock.Controllers;

/// <summary>
/// Controller generic dùng chung cho phiếu nhập và phiếu xuất: 5 thao tác xem, lập, sửa nháp, ghi sổ, hủy
/// viết một lần; lớp con chỉ khai báo đường dẫn và tên mã phiếu trả về.
/// </summary>
public abstract class ChungTuControllerBase<TPhieu, TDong> : ApiControllerBase
    where TPhieu : ChungTu<TDong>
    where TDong : DongChungTu
{
    protected readonly IChungTuService<TPhieu, TDong> Service;

    protected ChungTuControllerBase(IChungTuService<TPhieu, TDong> service)
    {
        Service = service;
    }

    /// <summary>Tên trường mã khi trả về giao diện: MaPN hoặc MaPX.</summary>
    protected abstract string TenMa { get; }

    [HttpGet("{ma}")]
    public Task<ChiTietPhieu<TPhieu, TDong>> ChiTiet(string ma) => Service.LayChiTiet(ma);

    [HttpPost]
    public async Task<IActionResult> LapMoi(TPhieu phieu) =>
        Ok(new Dictionary<string, string> { [TenMa] = await Service.Luu(null, phieu, NguoiDung) });

    [HttpPut("{ma}")]
    public async Task<IActionResult> SuaNhap(string ma, TPhieu phieu) =>
        Ok(new Dictionary<string, string> { [TenMa] = await Service.Luu(ma, phieu, NguoiDung) });

    [HttpPost("{ma}/ghiso")]
    public async Task<IActionResult> GhiSo(string ma)
    {
        await Service.GhiSo(ma, NguoiDung);
        return Ok();
    }

    [HttpPost("{ma}/huy")]
    public async Task<IActionResult> Huy(string ma, HuyYeuCau yc)
    {
        await Service.Huy(ma, yc.LyDo, NguoiDung);
        return Ok();
    }
}

[Route("api/phieunhap")]
public class PhieuNhapController : ChungTuControllerBase<PhieuNhap, DongPhieuNhap>
{
    public PhieuNhapController(IChungTuService<PhieuNhap, DongPhieuNhap> service) : base(service)
    {
    }

    protected override string TenMa => "MaPN";
}

[Route("api/phieuxuat")]
public class PhieuXuatController : ChungTuControllerBase<PhieuXuat, DongPhieuXuat>
{
    private readonly IPhieuXuatService _phieuXuat;

    public PhieuXuatController(IPhieuXuatService service) : base(service)
    {
        _phieuXuat = service;
    }

    protected override string TenMa => "MaPX";

    /// <summary>Đề xuất lô theo FEFO (đường dẫn tuyệt đối /api/fefo).</summary>
    [HttpGet("/api/fefo")]
    public Task<List<DeXuatLo>> DeXuatFefo(string kho, string vx, long soLuong) =>
        _phieuXuat.DeXuatFefo(kho, vx, soLuong);
}

/// <summary>Danh sách chứng từ (cả nhập và xuất) và bảng điều khiển.</summary>
[Route("api")]
public class TongQuanController : ApiControllerBase
{
    private readonly ITongQuanService _tongQuan;

    public TongQuanController(ITongQuanService tongQuan)
    {
        _tongQuan = tongQuan;
    }

    [HttpGet("dashboard")]
    public Task<BangDieuKhien> LayBangDieuKhien() => _tongQuan.LayBangDieuKhien();

    [HttpGet("chungtu")]
    public Task<List<ChungTuTomTat>> DanhSachChungTu(string? huong, string? trangThai, string? loai) =>
        _tongQuan.LayDanhSachChungTu(huong, trangThai, loai);
}
