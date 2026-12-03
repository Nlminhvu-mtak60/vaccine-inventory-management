namespace VaxStock.Models;

/// <summary>Kết quả dự báo nhu cầu theo tuần (làm mịn hàm mũ) và đề xuất nhập hàng cho một vắc xin.</summary>
public class DuBaoVacXin
{
    public string MaVX { get; set; } = "";
    public string TenVX { get; set; } = "";
    public string DonViCoSo { get; set; } = "";
    public int SoTuanLichSu { get; set; }
    public long TongXuatLichSu { get; set; }
    public decimal DuBaoTuan { get; set; }
    public decimal CanDuoi { get; set; }
    public decimal CanTren { get; set; }
    public decimal? SaiSoPhanTram { get; set; }
    public long TonKhaDung { get; set; }
    public int SoTuanCho { get; set; }
    public long LuongDeXuatNhap { get; set; }
    public bool CanhBaoThieuHang { get; set; }
}

/// <summary>Lô vắc xin có nguy cơ không kịp cấp phát hết trước hạn dùng theo thứ tự FEFO.</summary>
public class NguyCoHetHanLo
{
    public string MaKho { get; set; } = "";
    public string TenKho { get; set; } = "";
    public string MaLo { get; set; } = "";
    public string SoLo { get; set; } = "";
    public string MaVX { get; set; } = "";
    public string TenVX { get; set; } = "";
    public string DonViCoSo { get; set; } = "";
    public DateTime HanSuDung { get; set; }
    public int SoNgayConLai { get; set; }
    public long TonLo { get; set; }
    public long TonCongDonFefo { get; set; }
    public decimal NhuCauDuBaoDenHan { get; set; }
    public long LuongNguyCo { get; set; }
    public string MucDo { get; set; } = "TRUNG_BINH";
}

/// <summary>Cảnh báo sớm bất thường nhiệt độ bảo quản (lệch > 2σ trong 14 lần đo hoặc tăng liên tiếp 3 lần).</summary>
public class BatThuongBaoQuan
{
    public string MaNKBQ { get; set; } = "";
    public string MaKho { get; set; } = "";
    public string TenKho { get; set; } = "";
    public DateTime NgayDo { get; set; }
    public TimeSpan GioDo { get; set; }
    public string BuoiDo { get; set; } = "";
    public decimal NhietDo { get; set; }
    public decimal? NhietDoMinApDung { get; set; }
    public decimal? NhietDoMaxApDung { get; set; }
    public decimal? TrungBinh14 { get; set; }
    public decimal? DoLechChuan14 { get; set; }
    public decimal? ZScore { get; set; }
    public string LoaiBatThuong { get; set; } = "";
    public string MucDo { get; set; } = "TRUNG_BINH";
    public string NoiDung { get; set; } = "";
    public bool VuotNguong { get; set; }
    public bool DaXuLy { get; set; }
}

/// <summary>Tổng hợp kết quả phân tích thông minh (dự báo nhu cầu, nguy cơ hết hạn FEFO, bất thường bảo quản).</summary>
public class KetQuaPhanTichAi
{
    public string PhuongPhap { get; set; } = "LAM_MIN_MU";
    public decimal Alpha { get; set; }
    public int SoTuanCho { get; set; }
    public DateTime NgayPhanTich { get; set; }
    public List<DuBaoVacXin> DuBao { get; set; } = new();
    public List<NguyCoHetHanLo> NguyCoHetHan { get; set; } = new();
    public List<BatThuongBaoQuan> BatThuongBaoQuan { get; set; } = new();
}

/// <summary>Dòng lịch sử cấp phát theo ngày phục vụ tổng hợp chuỗi thời gian theo tuần.</summary>
public class DongCapPhatLichSu
{
    public string MaVX { get; set; } = "";
    public DateTime NgayGhiSo { get; set; }
    public long SoLuongCoSo { get; set; }
}

