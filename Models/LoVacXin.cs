namespace VaxStock.Models;

/// <summary>Lô vắc xin: đóng gói quy tắc về hạn dùng và trạng thái khóa.</summary>
public class LoVacXin
{
    public string MaLo { get; set; } = "";
    public string MaVX { get; set; } = "";
    public string SoLo { get; set; } = "";
    public DateTime NgaySanXuat { get; set; }
    public DateTime HanSuDung { get; set; }
    public string TrangThaiSuDung { get; set; } = "CHO_PHEP";
    public string? LyDoTrangThai { get; set; }
    public DateTime ThoiDiemCapNhatTrangThai { get; set; }
    public string MaNVCapNhat { get; set; } = "";

    // Thông tin hiển thị (lấy kèm khi truy vấn)
    public string? TenVX { get; set; }
    public string? NguoiCapNhat { get; set; }
    public string? MucCanhBao { get; set; }
    public long TongTon { get; set; }
    public decimal? DonGiaBinhQuan { get; set; }

    public bool BiKhoa => TrangThaiSuDung == "KHOA";
    public bool HetHan(DateTime ngay) => HanSuDung.Date < ngay.Date;

    /// <summary>Được phép cấp phát: không bị khóa và còn hạn tại ngày xét.</summary>
    public bool DuocCapPhat(DateTime ngay) => !BiKhoa && !HetHan(ngay);

    public void KiemTraKhaiBao()
    {
        if (string.IsNullOrWhiteSpace(MaVX)) throw new LoiNghiepVu("Phải chọn vắc xin.");
        if (string.IsNullOrWhiteSpace(SoLo)) throw new LoiNghiepVu("Phải nhập số lô.");
        if (NgaySanXuat == default || HanSuDung == default) throw new LoiNghiepVu("Phải nhập ngày sản xuất và hạn dùng.");
        if (HanSuDung < NgaySanXuat) throw new LoiNghiepVu("Hạn dùng phải sau ngày sản xuất.");
    }
}

/// <summary>Tồn của lô tại một kho (dùng trong chi tiết lô).</summary>
public class TonCuaLo
{
    public string TenKho { get; set; } = "";
    public long TonLo { get; set; }
}

/// <summary>Một lần nhập hoặc xuất của lô (truy xuất).</summary>
public class LichSuLo
{
    public string Huong { get; set; } = "";
    public string MaPhieu { get; set; } = "";
    public DateTime? ThoiDiemGhiSo { get; set; }
    public string TenKho { get; set; } = "";
    public long SoLuongCoSo { get; set; }
    public string DoiTac { get; set; } = "";
}

public class ChiTietLo
{
    public List<TonCuaLo> ton { get; set; } = new();
    public List<LichSuLo> lichSu { get; set; } = new();
}
