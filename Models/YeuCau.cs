namespace VaxStock.Models;

/* Dữ liệu giao diện gửi lên (request). */

public class DangNhapYeuCau
{
    public string TenDangNhap { get; set; } = "";
    public string MatKhau { get; set; } = "";
}

public class DoiMatKhauYeuCau
{
    public string MatKhauCu { get; set; } = "";
    public string MatKhauMoi { get; set; } = "";
}

/// <summary>Thêm danh mục: một form chung, tùy Loai mà dùng các trường khác nhau.</summary>
public class DanhMucYeuCau
{
    public string Loai { get; set; } = "";
    public string Ma { get; set; } = "";
    public string Ten { get; set; } = "";
    public string? QuocGia { get; set; }
    public string? DiaChi { get; set; }
    public string? MaSoThue { get; set; }
    public string? DienThoai { get; set; }
    public string? NguoiLienHe { get; set; }
    public string? LoaiDonVi { get; set; }
    public string? ChucVu { get; set; }
    public bool? DuocXacNhan { get; set; }
    public string? PhongBenh { get; set; }
    public string? DonViCoSo { get; set; }
    public string? MaDonViCoSo { get; set; }
    public decimal? NhietDoMin { get; set; }
    public decimal? NhietDoMax { get; set; }
    public string? MaNSX { get; set; }
    public string? LoaiKho { get; set; }
    public decimal? DoAmMax { get; set; }
}

public class SuaDanhMucYeuCau
{
    public string Ten { get; set; } = "";
    public bool DangSuDung { get; set; }
}

public class KhoaLoYeuCau
{
    public bool Khoa { get; set; }
    public string? LyDo { get; set; }
}

public class PhanCongYeuCau
{
    public string MaKho { get; set; } = "";
    public string MaVX { get; set; } = "";
    public long MucTonToiThieu { get; set; }
    public long? MucTonToiDa { get; set; }
}

public class HuyYeuCau
{
    public string LyDo { get; set; } = "";
}

public class XuLyYeuCau
{
    public string BienPhapXuLy { get; set; } = "";
}

public class TinNhanAi
{
    /// <summary>"user" hoặc "model".</summary>
    public string VaiTro { get; set; } = "user";
    public string NoiDung { get; set; } = "";
    public string? Sql { get; set; }
}

public class HoiAiYeuCau
{
    public string CauHoi { get; set; } = "";
    public string? TrangHienTai { get; set; }
    public List<TinNhanAi>? LichSu { get; set; }
}
