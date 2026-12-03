using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using VaxStock.Models;

namespace VaxStock.Controllers;

/// <summary>
/// Lớp cơ sở cho mọi controller: bắt buộc đăng nhập và cung cấp người dùng hiện tại.
/// Controller con kế thừa nên không phải lặp lại [ApiController], [Authorize] và việc đọc cookie.
/// </summary>
[ApiController]
[Authorize]
public abstract class ApiControllerBase : ControllerBase
{
    protected NguoiDungHienTai NguoiDung => NguoiDungHienTai.TuClaims(User);
}
