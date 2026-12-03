using System.Security.Claims;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using VaxStock.Models;
using VaxStock.Services;

namespace VaxStock.Controllers;

[Route("api/auth")]
public class AuthController : ApiControllerBase
{
    private readonly ITaiKhoanService _taiKhoan;

    public AuthController(ITaiKhoanService taiKhoan)
    {
        _taiKhoan = taiKhoan;
    }

    [AllowAnonymous]
    [HttpPost("login")]
    public async Task<ActionResult<NguoiDungHienTai>> DangNhap(DangNhapYeuCau yc)
    {
        var nd = await _taiKhoan.DangNhap(yc.TenDangNhap, yc.MatKhau);
        var danhTinh = new ClaimsIdentity(nd.TaoClaims(), CookieAuthenticationDefaults.AuthenticationScheme);
        await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, new ClaimsPrincipal(danhTinh));
        return nd;
    }

    [AllowAnonymous]
    [HttpPost("logout")]
    public async Task<IActionResult> DangXuat()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        return Ok();
    }

    [HttpGet("me")]
    public NguoiDungHienTai ThongTin() => NguoiDung;

    [HttpPost("doimatkhau")]
    public async Task<IActionResult> DoiMatKhau(DoiMatKhauYeuCau yc)
    {
        await _taiKhoan.DoiMatKhau(NguoiDung, yc.MatKhauCu, yc.MatKhauMoi);
        return Ok();
    }
}
