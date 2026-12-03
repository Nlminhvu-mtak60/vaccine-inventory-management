using Microsoft.AspNetCore.Mvc;
using VaxStock.Models;
using VaxStock.Services;

namespace VaxStock.Controllers;

[Route("api/lo")]
public class LoVacXinController : ApiControllerBase
{
    private readonly ILoVacXinService _lo;

    public LoVacXinController(ILoVacXinService lo)
    {
        _lo = lo;
    }

    [HttpGet]
    public Task<List<LoVacXin>> DanhSach() => _lo.LayTatCa();

    [HttpGet("{ma}")]
    public Task<ChiTietLo> ChiTiet(string ma) => _lo.LayChiTiet(ma);

    [HttpPost]
    public async Task<IActionResult> Them(LoVacXin lo) => Ok(new { MaLo = await _lo.Them(lo, NguoiDung) });

    [HttpPost("{ma}/khoa")]
    public async Task<IActionResult> KhoaMo(string ma, KhoaLoYeuCau yc)
    {
        await _lo.KhoaMo(ma, yc, NguoiDung);
        return Ok();
    }
}
