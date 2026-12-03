using System.Text.Json.Serialization;

namespace VaxStock.Models;

/// <summary>Một dòng trong màn hình Danh mục (dùng chung cho mọi loại danh mục).</summary>
public class DanhMucMuc
{
    public string Loai { get; set; } = "";
    public string Ma { get; set; } = "";
    public string Ten { get; set; } = "";
    public int DangSuDung { get; set; }
    public string MoTa { get; set; } = "";
}

/// <summary>
/// Lớp trừu tượng cho mọi đối tượng danh mục: vắc xin, nhà sản xuất, nhà cung cấp, kho, đơn vị nhận, nhân viên.
/// Mỗi lớp con tự cho biết mã, tên, trạng thái và mô tả của mình (đa hình),
/// nhờ đó màn hình Danh mục hiển thị chung mà không cần biết loại cụ thể.
/// </summary>
public abstract class DoiTuongDanhMuc
{
    [JsonIgnore] public abstract string LoaiDanhMuc { get; }
    [JsonIgnore] public abstract string Ma { get; }
    [JsonIgnore] public abstract string Ten { get; }
    [JsonIgnore] public abstract bool DangSuDung { get; }
    [JsonIgnore] public virtual string MoTa => "";

    /// <summary>Kiểm tra dữ liệu trước khi thêm mới; lớp con bổ sung quy tắc riêng.</summary>
    public virtual void KiemTraHopLe()
    {
        if (string.IsNullOrWhiteSpace(Ma)) throw new LoiNghiepVu("Phải nhập mã.");
        if (string.IsNullOrWhiteSpace(Ten)) throw new LoiNghiepVu("Phải nhập tên.");
    }

    public DanhMucMuc ChuyenThanhMuc() => new()
    {
        Loai = LoaiDanhMuc, Ma = Ma, Ten = Ten, DangSuDung = DangSuDung ? 1 : 0, MoTa = MoTa
    };
}

public class VacXin : DoiTuongDanhMuc
{
    public string MaVX { get; set; } = "";
    public string TenVX { get; set; } = "";
    public string? SoDangKy { get; set; }
    public string? PhongBenh { get; set; }
    public string DonViCoSo { get; set; } = "";
    public decimal? NhietDoBaoQuanMin { get; set; }
    public decimal? NhietDoBaoQuanMax { get; set; }
    public string MaNSX { get; set; } = "";
    public bool TrangThaiHoatDong { get; set; } = true;

    /// <summary>Mã đơn vị cơ sở dùng khi khai báo vắc xin mới (không lưu trong bảng VACXIN).</summary>
    [JsonIgnore] public string? MaDonViCoSo { get; set; }

    /// <summary>Tên gọn cho giao diện.</summary>
    public bool TrangThai => TrangThaiHoatDong;

    [JsonIgnore] public override string LoaiDanhMuc => "VX";
    [JsonIgnore] public override string Ma => MaVX;
    [JsonIgnore] public override string Ten => TenVX;
    [JsonIgnore] public override bool DangSuDung => TrangThaiHoatDong;
    [JsonIgnore] public override string MoTa => PhongBenh ?? "";

    public override void KiemTraHopLe()
    {
        base.KiemTraHopLe();
        if (string.IsNullOrWhiteSpace(DonViCoSo)) throw new LoiNghiepVu("Vắc xin phải có đơn vị cơ sở.");
        if (string.IsNullOrWhiteSpace(MaNSX)) throw new LoiNghiepVu("Vắc xin phải có nhà sản xuất.");
        if (NhietDoBaoQuanMin > NhietDoBaoQuanMax) throw new LoiNghiepVu("Nhiệt độ bảo quản tối thiểu phải nhỏ hơn tối đa.");
    }
}

public class NhaSanXuat : DoiTuongDanhMuc
{
    public string MaNSX { get; set; } = "";
    public string TenNSX { get; set; } = "";
    public string QuocGia { get; set; } = "Việt Nam";
    public string? DiaChi { get; set; }
    public string? DienThoai { get; set; }
    public bool TrangThaiHoatDong { get; set; } = true;

    [JsonIgnore] public override string LoaiDanhMuc => "NSX";
    [JsonIgnore] public override string Ma => MaNSX;
    [JsonIgnore] public override string Ten => TenNSX;
    [JsonIgnore] public override bool DangSuDung => TrangThaiHoatDong;
    [JsonIgnore] public override string MoTa => QuocGia;
}

public class NhaCungCap : DoiTuongDanhMuc
{
    public string MaNCC { get; set; } = "";
    public string TenNCC { get; set; } = "";
    public string? MaSoThue { get; set; }
    public string DiaChi { get; set; } = "";
    public string? DienThoai { get; set; }
    public string? NguoiLienHe { get; set; }
    public bool TrangThaiHoatDong { get; set; } = true;

    [JsonIgnore] public override string LoaiDanhMuc => "NCC";
    [JsonIgnore] public override string Ma => MaNCC;
    [JsonIgnore] public override string Ten => TenNCC;
    [JsonIgnore] public override bool DangSuDung => TrangThaiHoatDong;
    [JsonIgnore] public override string MoTa => NguoiLienHe ?? "";
}

public class Kho : DoiTuongDanhMuc
{
    public string MaKho { get; set; } = "";
    public string TenKho { get; set; } = "";
    public string? ViTri { get; set; }
    public string LoaiKho { get; set; } = "KHO_LANH";
    public decimal? NhietDoMin { get; set; }
    public decimal? NhietDoMax { get; set; }
    public decimal? DoAmMax { get; set; }
    public string TrangThaiKho { get; set; } = "HOAT_DONG";

    [JsonIgnore] public override string LoaiDanhMuc => "KHO";
    [JsonIgnore] public override string Ma => MaKho;
    [JsonIgnore] public override string Ten => TenKho;
    [JsonIgnore] public override bool DangSuDung => TrangThaiKho == "HOAT_DONG";
    [JsonIgnore] public override string MoTa => NhietDoMin is null ? LoaiKho : $"{LoaiKho} {NhietDoMin:0.#}–{NhietDoMax:0.#}°C";

    public override void KiemTraHopLe()
    {
        base.KiemTraHopLe();
        if (LoaiKho is not ("KHO_LANH" or "KHO_MAT" or "KHO_THUONG")) throw new LoiNghiepVu("Loại kho không hợp lệ.");
        if (NhietDoMin > NhietDoMax) throw new LoiNghiepVu("Nhiệt độ tối thiểu phải nhỏ hơn tối đa.");
    }
}

public class DonViNhan : DoiTuongDanhMuc
{
    public string MaDVN { get; set; } = "";
    public string TenDVN { get; set; } = "";
    public string? LoaiDonVi { get; set; }
    public string? DiaChi { get; set; }
    public string? NguoiLienHe { get; set; }
    public string? DienThoai { get; set; }
    public bool TrangThaiHoatDong { get; set; } = true;

    [JsonIgnore] public override string LoaiDanhMuc => "DVN";
    [JsonIgnore] public override string Ma => MaDVN;
    [JsonIgnore] public override string Ten => TenDVN;
    [JsonIgnore] public override bool DangSuDung => TrangThaiHoatDong;
    [JsonIgnore] public override string MoTa => LoaiDonVi ?? "";
}

public class NhanVien : DoiTuongDanhMuc
{
    public string MaNV { get; set; } = "";
    public string HoTen { get; set; } = "";
    public string? ChucVu { get; set; }
    public string? DienThoai { get; set; }
    public bool DuocXacNhan { get; set; }
    public bool TrangThaiHoatDong { get; set; } = true;

    [JsonIgnore] public override string LoaiDanhMuc => "NV";
    [JsonIgnore] public override string Ma => MaNV;
    [JsonIgnore] public override string Ten => HoTen;
    [JsonIgnore] public override bool DangSuDung => TrangThaiHoatDong;
    [JsonIgnore] public override string MoTa => ChucVu ?? "";
}

/// <summary>Đơn vị giao dịch của một vắc xin và hệ số quy đổi ra đơn vị cơ sở.</summary>
public class DonViQuyDoi
{
    public string MaVX { get; set; } = "";
    public string MaDonVi { get; set; } = "";
    public string TenDonVi { get; set; } = "";
    public decimal HeSoQuyDoi { get; set; }
    public bool TrangThaiHoatDong { get; set; } = true;

    public int DangSuDung => TrangThaiHoatDong ? 1 : 0;

    public void KiemTraHopLe()
    {
        if (string.IsNullOrWhiteSpace(MaDonVi) || string.IsNullOrWhiteSpace(TenDonVi))
            throw new LoiNghiepVu("Phải nhập mã và tên đơn vị.");
        if (HeSoQuyDoi <= 0) throw new LoiNghiepVu("Hệ số quy đổi phải lớn hơn 0.");
    }

    /// <summary>Quy đổi số lượng giao dịch ra đơn vị cơ sở; kết quả phải là số nguyên.</summary>
    public long QuyDoiRaCoSo(decimal soLuong)
    {
        var coSo = soLuong * HeSoQuyDoi;
        if (coSo != decimal.Truncate(coSo))
            throw new LoiNghiepVu($"{soLuong:0.##} {TenDonVi} quy đổi ra {coSo:0.###} đơn vị cơ sở, không phải số nguyên.");
        return (long)coSo;
    }
}

/// <summary>Đơn vị quy đổi kèm thông tin hiển thị ở màn hình Đơn vị quy đổi (kế thừa DonViQuyDoi).</summary>
public class DonViQuyDoiChiTiet : DonViQuyDoi
{
    public string TenVX { get; set; } = "";
    public string DonViCoSo { get; set; } = "";
    public int DaDung { get; set; }
}

/// <summary>Cặp kho – vắc xin (bảng KHO_VACXIN): số tồn và mức tồn.</summary>
public class KhoVacXin
{
    public string MaKho { get; set; } = "";
    public string MaVX { get; set; } = "";
    public string? TenKho { get; set; }
    public string? TenVX { get; set; }
    public string? DonViCoSo { get; set; }
    public long SoLuongTon { get; set; }
    public long MucTonToiThieu { get; set; }
    public long? MucTonToiDa { get; set; }

    public bool DuoiMucToiThieu => SoLuongTon < MucTonToiThieu;
    public long CanBoSung => DuoiMucToiThieu ? MucTonToiThieu - SoLuongTon : 0;
}
