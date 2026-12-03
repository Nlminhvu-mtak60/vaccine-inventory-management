using Microsoft.AspNetCore.Mvc;
using VaxStock.Models;
using VaxStock.Services;

namespace VaxStock.Controllers;

/// <summary>Danh mục chung, đơn vị quy đổi, phân công vắc xin cho kho, dữ liệu ô chọn.</summary>
[Route("api")]
public class DanhMucController : ApiControllerBase
{
    private readonly IDanhMucService _danhMuc;

    public DanhMucController(IDanhMucService danhMuc)
    {
        _danhMuc = danhMuc;
    }

    [HttpGet("lookups")]
    public Task<DuLieuChon> LayDuLieuChon() => _danhMuc.LayDuLieuChon();

    [HttpGet("danhmuc")]
    public Task<List<DanhMucMuc>> DanhSach() => _danhMuc.LayDanhMuc();

    [HttpPost("danhmuc")]
    public async Task<IActionResult> Them(DanhMucYeuCau yc)
    {
        await _danhMuc.Them(yc, NguoiDung);
        return Ok();
    }

    [HttpPut("danhmuc/{loai}/{ma}")]
    public async Task<IActionResult> CapNhat(string loai, string ma, SuaDanhMucYeuCau yc)
    {
        await _danhMuc.CapNhat(loai, ma, yc, NguoiDung);
        return Ok();
    }

    [HttpGet("donvi")]
    public Task<List<DonViQuyDoiChiTiet>> LayDonVi() => _danhMuc.LayDonViQuyDoi();

    [HttpPost("donvi")]
    public async Task<IActionResult> ThemDonVi(DonViQuyDoi donVi)
    {
        await _danhMuc.ThemDonVi(donVi, NguoiDung);
        return Ok();
    }

    [HttpPut("donvi/{maVX}/{maDonVi}/trangthai")]
    public async Task<IActionResult> DoiTrangThaiDonVi(string maVX, string maDonVi)
    {
        await _danhMuc.DoiTrangThaiDonVi(maVX, maDonVi, NguoiDung);
        return Ok();
    }

    [HttpPost("phancong")]
    public async Task<IActionResult> PhanCong(PhanCongYeuCau yc)
    {
        await _danhMuc.PhanCong(yc, NguoiDung);
        return Ok();
    }

    /// <summary>Sửa mức tồn tối thiểu / tối đa của một cặp kho – vắc xin đã phân công.</summary>
    [HttpPut("phancong/{maKho}/{maVX}")]
    public async Task<IActionResult> CapNhatMucTon(string maKho, string maVX, PhanCongYeuCau yc)
    {
        yc.MaKho = maKho; yc.MaVX = maVX;
        await _danhMuc.CapNhatMucTon(yc, NguoiDung);
        return Ok();
    }
}
