namespace VaxStock.Models;

/// <summary>Một dòng báo cáo nhập – xuất – tồn (thủ tục sp_BaoCaoNhapXuatTon).</summary>
public class DongNhapXuatTon
{
    public string TenKho { get; set; } = "";
    public string TenVX { get; set; } = "";
    public string DonViCoSo { get; set; } = "";
    public long TonDau { get; set; }
    public long Nhap { get; set; }
    public long Xuat { get; set; }
    public long TonCuoi { get; set; }
    public string KiemTra { get; set; } = "";
}

/// <summary>Một dòng thống kê cấp phát (thủ tục sp_ThongKeCapPhat).</summary>
public class DongCapPhat
{
    public string TenDVN { get; set; } = "";
    public string TenVX { get; set; } = "";
    public long SoLuong { get; set; }
    public decimal GiaTri { get; set; }
}

public class ThongKeCapPhat
{
    public List<DongCapPhat> dong { get; set; } = new();
    public long TongLieu { get; set; }
    public decimal TongGiaTri { get; set; }
}

public class GiaTriKho
{
    public string MaKho { get; set; } = "";
    public string TenKho { get; set; } = "";
    public decimal GiaTriTon { get; set; }
}

public class GiaTriLo
{
    public string SoLo { get; set; } = "";
    public string TenVX { get; set; } = "";
    public long LuongTon { get; set; }
    public string DonViCoSo { get; set; } = "";
    public decimal? DonGiaBinhQuan { get; set; }
    public decimal GiaTriTon { get; set; }
}

public class BaoCaoGiaTri
{
    public List<GiaTriKho> theoKho { get; set; } = new();
    public List<GiaTriLo> theoLo { get; set; } = new();
}
