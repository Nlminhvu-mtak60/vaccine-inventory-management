using VaxStock.Data;
using VaxStock.Models;

namespace VaxStock.Repositories;

public class TaiKhoanRepository : RepositoryBase, ITaiKhoanRepository
{
    public TaiKhoanRepository(IKetNoiCsdl ketNoi) : base(ketNoi)
    {
    }

    public Task<TaiKhoan?> LayTheoTen(string tenDangNhap) => DocMot<TaiKhoan>(@"
        SELECT tk.TenDangNhap, tk.MaNV, tk.MatKhauHash, tk.VaiTro, tk.TrangThai,
               nv.HoTen, nv.ChucVu, nv.DuocXacNhan
        FROM TAIKHOAN tk JOIN NHANVIEN nv ON tk.MaNV = nv.MaNV
        WHERE tk.TenDangNhap = @tenDangNhap AND nv.TrangThaiHoatDong = 1", new { tenDangNhap });

    public Task CapNhatLanDangNhap(string tenDangNhap) =>
        ThucThi("UPDATE TAIKHOAN SET LanDangNhapCuoi = SYSDATETIME() WHERE TenDangNhap = @tenDangNhap", new { tenDangNhap });

    public Task DoiMatKhau(string tenDangNhap, string matKhauHash) =>
        ThucThi("UPDATE TAIKHOAN SET MatKhauHash = @matKhauHash WHERE TenDangNhap = @tenDangNhap", new { tenDangNhap, matKhauHash });
}
