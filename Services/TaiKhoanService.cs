using System.Security.Cryptography;
using VaxStock.Models;
using VaxStock.Repositories;

namespace VaxStock.Services;

/// <summary>Trừu tượng hóa thuật toán băm mật khẩu: đổi thuật toán chỉ cần viết lớp mới.</summary>
public interface IBamMatKhau
{
    string Bam(string matKhau);
    bool KiemTra(string matKhau, string chuoiDaLuu);
}

/// <summary>PBKDF2-SHA256, lưu dạng PBKDF2$vòng$muối$băm (cùng định dạng file 05_phanmem.sql).</summary>
public class BamMatKhauPbkdf2 : IBamMatKhau
{
    private const int SoVong = 100_000;

    public string Bam(string matKhau)
    {
        var muoi = RandomNumberGenerator.GetBytes(16);
        var bam = Rfc2898DeriveBytes.Pbkdf2(matKhau, muoi, SoVong, HashAlgorithmName.SHA256, 32);
        return $"PBKDF2${SoVong}${Convert.ToBase64String(muoi)}${Convert.ToBase64String(bam)}";
    }

    public bool KiemTra(string matKhau, string chuoiDaLuu)
    {
        var p = chuoiDaLuu.Split('$');
        if (p.Length != 4 || p[0] != "PBKDF2") return false;
        var vong = int.Parse(p[1]);
        var muoi = Convert.FromBase64String(p[2]);
        var mong = Convert.FromBase64String(p[3]);
        var bam = Rfc2898DeriveBytes.Pbkdf2(matKhau, muoi, vong, HashAlgorithmName.SHA256, mong.Length);
        return CryptographicOperations.FixedTimeEquals(bam, mong);
    }
}

public interface ITaiKhoanService
{
    Task<NguoiDungHienTai> DangNhap(string tenDangNhap, string matKhau);
    Task DoiMatKhau(NguoiDungHienTai nguoiDung, string matKhauCu, string matKhauMoi);
}

public class TaiKhoanService : ITaiKhoanService
{
    private readonly ITaiKhoanRepository _taiKhoan;
    private readonly IBamMatKhau _bam;

    public TaiKhoanService(ITaiKhoanRepository taiKhoan, IBamMatKhau bam)
    {
        _taiKhoan = taiKhoan;
        _bam = bam;
    }

    public async Task<NguoiDungHienTai> DangNhap(string tenDangNhap, string matKhau)
    {
        var tk = await _taiKhoan.LayTheoTen(tenDangNhap ?? "");
        if (tk is null || !tk.TrangThai || !_bam.KiemTra(matKhau ?? "", tk.MatKhauHash))
            throw new LoiNghiepVu("Sai tên đăng nhập hoặc mật khẩu.");
        await _taiKhoan.CapNhatLanDangNhap(tk.TenDangNhap);
        return NguoiDungHienTai.TuTaiKhoan(tk);
    }

    public async Task DoiMatKhau(NguoiDungHienTai nguoiDung, string matKhauCu, string matKhauMoi)
    {
        if (string.IsNullOrWhiteSpace(matKhauMoi) || matKhauMoi.Length < 6)
            throw new LoiNghiepVu("Mật khẩu mới phải có ít nhất 6 ký tự.");
        var tk = await _taiKhoan.LayTheoTen(nguoiDung.TenDangNhap);
        if (tk is null || !_bam.KiemTra(matKhauCu ?? "", tk.MatKhauHash))
            throw new LoiNghiepVu("Mật khẩu cũ không đúng.");
        await _taiKhoan.DoiMatKhau(tk.TenDangNhap, _bam.Bam(matKhauMoi));
    }
}
