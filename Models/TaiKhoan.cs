using System.Security.Claims;

namespace VaxStock.Models;

/// <summary>Tài khoản đăng nhập (bảng TAIKHOAN) kèm thông tin nhân viên.</summary>
public class TaiKhoan
{
    public string TenDangNhap { get; set; } = "";
    public string MaNV { get; set; } = "";
    public string MatKhauHash { get; set; } = "";
    public string VaiTro { get; set; } = "NHAN_VIEN";
    public bool TrangThai { get; set; } = true;
    public string HoTen { get; set; } = "";
    public string? ChucVu { get; set; }
    public bool DuocXacNhan { get; set; }
}

/// <summary>
/// Người dùng đang đăng nhập. Đóng gói việc chuyển đổi qua lại với cookie (claims)
/// và các câu hỏi về quyền (LaQuanLy, DuocXacNhan).
/// </summary>
public class NguoiDungHienTai
{
    public string TenDangNhap { get; set; } = "";
    public string MaNV { get; set; } = "";
    public string HoTen { get; set; } = "";
    public string ChucVu { get; set; } = "";
    public string VaiTro { get; set; } = "";
    public bool DuocXacNhan { get; set; }

    public bool LaQuanLy => VaiTro is "QUAN_TRI" or "QUAN_LY";

    public static NguoiDungHienTai TuTaiKhoan(TaiKhoan tk) => new()
    {
        TenDangNhap = tk.TenDangNhap, MaNV = tk.MaNV, HoTen = tk.HoTen,
        ChucVu = tk.ChucVu ?? "", VaiTro = tk.VaiTro, DuocXacNhan = tk.DuocXacNhan
    };

    public List<Claim> TaoClaims() => new()
    {
        new Claim(ClaimTypes.Name, TenDangNhap),
        new Claim(ClaimTypes.Role, VaiTro),
        new Claim("MaNV", MaNV),
        new Claim("HoTen", HoTen),
        new Claim("ChucVu", ChucVu),
        new Claim("DuocXacNhan", DuocXacNhan ? "1" : "0")
    };

    public static NguoiDungHienTai TuClaims(ClaimsPrincipal u) => new()
    {
        TenDangNhap = u.Identity?.Name ?? "",
        MaNV = u.FindFirst("MaNV")?.Value ?? "",
        HoTen = u.FindFirst("HoTen")?.Value ?? "",
        ChucVu = u.FindFirst("ChucVu")?.Value ?? "",
        VaiTro = u.FindFirst(ClaimTypes.Role)?.Value ?? "",
        DuocXacNhan = u.FindFirst("DuocXacNhan")?.Value == "1"
    };

    public void YeuCauQuyenQuanLy()
    {
        if (!LaQuanLy) throw new LoiKhongDuQuyen("Chỉ quản trị viên hoặc quản lý được thực hiện thao tác này.");
    }

    public void YeuCauQuyenXacNhan()
    {
        if (!DuocXacNhan) throw new LoiKhongDuQuyen("Tài khoản của bạn không có quyền xác nhận chứng từ.");
    }
}
